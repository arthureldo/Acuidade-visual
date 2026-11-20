import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../acuity.dart';
import '../distance/face_distance_estimator.dart';
import '../settings.dart';
import '../widgets.dart';

/// Calibração da câmera (feita uma vez por aparelho).
///
/// Uma pessoa com DP conhecida fica a uma distância medida com trena.
/// Com isso descobrimos a distância focal da câmera em pixels:
///   focal_px = DP_px × distância / DP_mm
class CameraCalibrationScreen extends StatefulWidget {
  const CameraCalibrationScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<CameraCalibrationScreen> createState() =>
      _CameraCalibrationScreenState();
}

class _CameraCalibrationScreenState extends State<CameraCalibrationScreen> {
  static const _needed = 40;

  late final FaceDistanceEstimator _est;
  double _distanceM = 1.0;
  late double _dpMm;
  final List<double> _samples = [];
  bool _collecting = false;
  int _lastCount = 0;
  String? _result;

  @override
  void initState() {
    super.initState();
    _dpMm = widget.settings.patientDpMm;
    _est = FaceDistanceEstimator(widget.settings)..addListener(_onFrame);
    _est.start();
  }

  @override
  void dispose() {
    _est.removeListener(_onFrame);
    _est.dispose();
    super.dispose();
  }

  void _onFrame() {
    if (_collecting &&
        _est.sampleCount != _lastCount &&
        _est.lastRawDpPx != null) {
      _lastCount = _est.sampleCount;
      _samples.add(_est.lastRawDpPx!);
      if (_samples.length >= _needed) _finish();
    }
    setState(() {});
  }

  Future<void> _finish() async {
    _collecting = false;
    final dpPx = median(_samples);
    final side = _est.imageLongSidePx!;
    final focalNorm = dpPx * _distanceM * 1000 / (_dpMm * side);
    if (focalNorm < 0.35 || focalNorm > 2.0) {
      _result = 'Valor improvável (${formatNumber(focalNorm, 3)}). '
          'Confira a distância e a DP e tente de novo.';
      return;
    }
    await widget.settings.setFocalNorm(focalNorm);
    _result = 'Calibrado! Focal normalizada = ${formatNumber(focalNorm, 3)} '
        '(DP medida: ${formatNumber(dpPx, 1)} px).';
  }

  @override
  Widget build(BuildContext context) {
    final c = _est.controller;
    final s = widget.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Calibrar câmera')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Faça isso uma vez por aparelho. Meça com uma trena a distância '
            'entre a tela e os olhos de uma pessoa cuja distância pupilar (DP) '
            'você conhece. Ela deve olhar de frente para a tela.',
          ),
          const SizedBox(height: 12),
          if (_est.error != null)
            Text(_est.error!, style: const TextStyle(color: Colors.red)),
          if (c != null && c.value.isInitialized)
            Center(
              child: Container(
                width: 160,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: _est.faceVisible ? Colors.green : Colors.red,
                      width: 3),
                ),
                child: CameraPreview(c),
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: Text(_est.faceVisible
                ? 'Rosto detectado · DP na imagem: '
                    '${formatNumber(_est.smoothedDpPx ?? 0, 1)} px'
                : 'Nenhum rosto detectado'),
          ),
          const SizedBox(height: 16),
          ValueStepper(
            label: 'Distância medida',
            value: _distanceM,
            step: 0.05,
            min: 0.3,
            max: 6,
            unit: 'm',
            digits: 2,
            onChanged: (v) => setState(() => _distanceM = v),
          ),
          ValueStepper(
            label: 'DP da pessoa',
            value: _dpMm,
            step: 0.5,
            min: 40,
            max: 80,
            unit: 'mm',
            digits: 1,
            onChanged: (v) => setState(() => _dpMm = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _collecting || !_est.faceVisible
                ? null
                : () => setState(() {
                      _samples.clear();
                      _lastCount = _est.sampleCount;
                      _result = null;
                      _collecting = true;
                    }),
            child: Text(_collecting
                ? 'Medindo… ${_samples.length}/$_needed'
                : 'Medir'),
          ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_result!),
            ),
          if (s.cameraCalibrated)
            TextButton(
              onPressed: () async {
                await s.setFocalNorm(null);
                setState(() => _result = 'Calibração apagada.');
              },
              child: const Text('Apagar calibração da câmera'),
            ),
        ],
      ),
    );
  }
}
