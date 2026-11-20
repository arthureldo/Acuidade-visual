import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../acuity.dart';
import '../distance/face_distance_estimator.dart';
import '../optotypes.dart';
import '../settings.dart';

/// Tela do exame: uma linha de optótipos por vez, em tela cheia.
///
/// Toque na metade de cima: linha maior. Metade de baixo: linha menor.
/// Arrastar para o lado: sorteia outras letras. Toque longo: mostra/oculta
/// as informações.
class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  static const _maxPerLine = 5;
  final _rng = math.Random();

  FaceDistanceEstimator? _estimator;
  int _line = 0;
  late List<String> _symbols;
  bool _hud = true;

  /// Distância usada para dimensionar as letras. Só muda quando a medida
  /// varia mais de 2 %, para as letras não ficarem "tremendo".
  double? _sizingDistanceMm;

  AppSettings get s => widget.settings;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable();
    _shuffle();
    if (s.distanceMode == DistanceMode.camera) {
      _estimator = FaceDistanceEstimator(s)..addListener(_onEstimate);
      _estimator!.start();
    } else {
      _sizingDistanceMm = s.fixedDistanceM * 1000;
    }
  }

  @override
  void dispose() {
    _estimator?.removeListener(_onEstimate);
    _estimator?.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _onEstimate() {
    final d = _estimator?.distanceMm;
    setState(() {
      final cur = _sizingDistanceMm;
      if (d != null && (cur == null || (d - cur).abs() / cur > 0.02)) {
        _sizingDistanceMm = d;
      }
    });
  }

  void _shuffle() {
    final pool = s.optotype == OptotypeKind.letters
        ? sloanLetters.split('')
        : tumblingE;
    _symbols = randomSymbols(pool, _maxPerLine, _rng);
  }

  void _changeLine(int delta) {
    final next = (_line + delta).clamp(0, snellenDenominators.length - 1);
    if (next == _line) return;
    setState(() {
      _line = next;
      _shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pxPerMm = s.pxPerMm!;
    final line = AcuityLine(snellenDenominators[_line]);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(builder: (context, box) {
        final dist = _sizingDistanceMm;
        Widget content;
        String? warning;

        if (dist == null) {
          content = _message(_estimator?.error ??
              'Procurando o rosto do paciente…\n'
                  'O paciente deve olhar para a tela.');
        } else {
          final hMm = optotypeHeightMm(
              distanceMm: dist, snellenDenominator: line.denominator);
          final hPx = hMm * pxPerMm;
          final count = math.min(
              _maxPerLine, ((box.maxWidth * 0.94 + hPx) / (2 * hPx)).floor());
          if (hPx > box.maxHeight * 0.85 || count < 1) {
            content = _message(
                'A linha ${line.snellenFeet} não cabe nesta tela a '
                '${formatNumber(dist / 1000, 2)} m.\n'
                'Use uma linha menor, um tablet ou uma distância menor.');
          } else {
            if (hPx * dpr < 10) {
              warning = 'Letra com menos de 10 pixels físicos: '
                  'abaixo da resolução confiável da tela.';
            }
            content = Transform.flip(
              flipX: s.mirror,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) SizedBox(width: hPx),
                    Optotype(_symbols[i], size: hPx),
                  ],
                ],
              ),
            );
          }
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) =>
              _changeLine(d.localPosition.dy < box.maxHeight / 2 ? -1 : 1),
          onHorizontalDragEnd: (_) => setState(_shuffle),
          onLongPress: () => setState(() => _hud = !_hud),
          child: Stack(
            children: [
              Center(child: content),
              if (_hud) _buildHud(line, warning),
              if (_hud) _buildPreview(),
            ],
          ),
        );
      }),
    );
  }

  Widget _message(String text) => Padding(
        padding: const EdgeInsets.all(32),
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.black54)),
      );

  Widget _buildHud(AcuityLine line, String? warning) {
    final est = _estimator;
    String distText;
    if (est == null) {
      distText = 'Distância fixa ${formatNumber(s.fixedDistanceM, 2)} m';
    } else {
      final d = est.distanceMm;
      distText = d == null
          ? 'Câmera: sem medida'
          : 'Câmera: ${formatNumber(d / 1000, 2)} m'
              '${est.faceVisible ? '' : ' (rosto perdido — última medida)'}';
      if (!s.cameraCalibrated) distText += ' · câmera não calibrada';
    }
    const style = TextStyle(fontSize: 12, color: Colors.black45);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (warning != null)
                Text(warning, style: style.copyWith(color: Colors.orange)),
              Text(line.description, style: style),
              Text(distText, style: style),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Sair',
                    icon: const Icon(Icons.close, color: Colors.black38),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  IconButton(
                    tooltip: 'Linha maior',
                    icon: const Icon(Icons.zoom_in, color: Colors.black38),
                    onPressed: () => _changeLine(-1),
                  ),
                  IconButton(
                    tooltip: 'Linha menor',
                    icon: const Icon(Icons.zoom_out, color: Colors.black38),
                    onPressed: () => _changeLine(1),
                  ),
                  IconButton(
                    tooltip: 'Sortear',
                    icon: const Icon(Icons.shuffle, color: Colors.black38),
                    onPressed: () => setState(_shuffle),
                  ),
                  IconButton(
                    tooltip: 'Espelhar',
                    icon: Icon(Icons.flip,
                        color: s.mirror ? Colors.blue : Colors.black38),
                    onPressed: () async {
                      await s.setMirror(!s.mirror);
                      setState(() {});
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final c = _estimator?.controller;
    if (!s.showPreview || c == null || !c.value.isInitialized) {
      return const SizedBox.shrink();
    }
    final face = _estimator!.faceVisible;
    return Positioned(
      top: 8,
      right: 8,
      child: SafeArea(
        child: Container(
          width: 72,
          decoration: BoxDecoration(
            border: Border.all(color: face ? Colors.green : Colors.red, width: 2),
          ),
          child: CameraPreview(c),
        ),
      ),
    );
  }
}
