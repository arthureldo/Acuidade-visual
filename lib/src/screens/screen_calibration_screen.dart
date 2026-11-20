import 'package:flutter/material.dart';

import '../acuity.dart';
import '../settings.dart';

/// Calibração do tamanho físico da tela com um cartão padrão ISO/IEC 7810
/// ID-1 (cartão de crédito, débito ou CNH nova): 85,60 × 53,98 mm.
class ScreenCalibrationScreen extends StatefulWidget {
  const ScreenCalibrationScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<ScreenCalibrationScreen> createState() =>
      _ScreenCalibrationScreenState();
}

class _ScreenCalibrationScreenState extends State<ScreenCalibrationScreen> {
  static const cardLongMm = 85.60;
  static const cardShortMm = 53.98;

  late double _pxPerMm;

  @override
  void initState() {
    super.initState();
    _pxPerMm = widget.settings.pxPerMm ?? 6.3;
  }

  void _nudge(double delta) =>
      setState(() => _pxPerMm = (_pxPerMm + delta).clamp(3.0, 10.0));

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final model = s.deviceDefaultPxPerMm;
    return Scaffold(
      appBar: AppBar(title: const Text('Calibrar tela')),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Encoste um cartão (crédito, débito) na tela, alinhado ao canto '
                'superior esquerdo do retângulo azul, e ajuste até o retângulo '
                'ter exatamente o tamanho do cartão.',
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Container(
                      width: cardShortMm * _pxPerMm,
                      height: cardLongMm * _pxPerMm,
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.25),
                        border: Border.all(color: Colors.blue, width: 1),
                        borderRadius: BorderRadius.circular(3 * _pxPerMm),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                      onPressed: () => _nudge(-0.01),
                      icon: const Icon(Icons.remove)),
                  Expanded(
                    child: Slider(
                      min: 3,
                      max: 10,
                      value: _pxPerMm,
                      onChanged: (v) => setState(() => _pxPerMm = v),
                    ),
                  ),
                  IconButton(
                      onPressed: () => _nudge(0.01), icon: const Icon(Icons.add)),
                ],
              ),
            ),
            Text('${formatNumber(_pxPerMm, 3)} px/mm'
                '${model != null ? '   (tabela do modelo: ${formatNumber(model, 3)})' : ''}'),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (model != null)
                    TextButton(
                      onPressed: () async {
                        await s.setPxPerMm(null);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Usar valor do modelo'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      await s.setPxPerMm(_pxPerMm);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Salvar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
