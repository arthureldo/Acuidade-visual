import 'package:flutter/material.dart';

import '../acuity.dart';
import '../settings.dart';
import '../widgets.dart';
import 'camera_calibration_screen.dart';
import 'chart_screen.dart';
import 'screen_calibration_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.settings});

  final AppSettings settings;

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final s = settings;
        final screenOk = s.pxPerMm != null;
        return Scaffold(
          appBar: AppBar(title: const Text('Acuidade Visual')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.visibility),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text('Iniciar tabela', style: TextStyle(fontSize: 18)),
                ),
                onPressed: screenOk
                    ? () => _push(context, ChartScreen(settings: s))
                    : null,
              ),
              if (!screenOk)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Calibre a tela antes de começar.',
                      style: TextStyle(color: Colors.red)),
                ),
              const _Header('Distância'),
              SegmentedButton<DistanceMode>(
                segments: const [
                  ButtonSegment(
                      value: DistanceMode.camera,
                      icon: Icon(Icons.camera_front),
                      label: Text('Pela câmera')),
                  ButtonSegment(
                      value: DistanceMode.fixed,
                      icon: Icon(Icons.straighten),
                      label: Text('Fixa')),
                ],
                selected: {s.distanceMode},
                onSelectionChanged: (v) => s.setDistanceMode(v.first),
              ),
              const SizedBox(height: 8),
              if (s.distanceMode == DistanceMode.fixed)
                ValueStepper(
                  label: 'Distância do paciente',
                  value: s.fixedDistanceM,
                  step: 0.1,
                  min: 0.3,
                  max: 6,
                  unit: 'm',
                  digits: 2,
                  onChanged: s.setFixedDistanceM,
                )
              else ...[
                ValueStepper(
                  label: 'DP do paciente',
                  value: s.patientDpMm,
                  step: 0.5,
                  min: 40,
                  max: 80,
                  unit: 'mm',
                  digits: 1,
                  onChanged: s.setPatientDpMm,
                ),
                const Text(
                  'Média: adultos ≈ 63 mm, crianças ≈ 50–55 mm. Cada 1 mm de '
                  'erro na DP gera ~1,6 % de erro na distância.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mostrar miniatura da câmera'),
                  value: s.showPreview,
                  onChanged: s.setShowPreview,
                ),
              ],
              const _Header('Optótipos'),
              SegmentedButton<OptotypeKind>(
                segments: const [
                  ButtonSegment(
                      value: OptotypeKind.letters, label: Text('Letras Sloan')),
                  ButtonSegment(
                      value: OptotypeKind.tumblingE, label: Text('E direcional')),
                ],
                selected: {s.optotype},
                onSelectionChanged: (v) => s.setOptotype(v.first),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Modo espelho'),
                subtitle: const Text('Para teste com espelho (dobra a distância)'),
                value: s.mirror,
                onChanged: s.setMirror,
              ),
              const _Header('Calibração'),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.aspect_ratio,
                    color: screenOk ? Colors.green : Colors.red),
                title: const Text('Tela'),
                subtitle: Text(s.calibratedPxPerMm != null
                    ? 'Calibrada com cartão (${formatNumber(s.calibratedPxPerMm!, 3)} px/mm)'
                    : s.deviceDefaultPxPerMm != null
                        ? 'Pelo modelo do aparelho (${formatNumber(s.deviceDefaultPxPerMm!, 3)} px/mm)'
                        : 'Não calibrada'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    _push(context, ScreenCalibrationScreen(settings: s)),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.camera_alt,
                    color: s.cameraCalibrated ? Colors.green : Colors.orange),
                title: const Text('Câmera'),
                subtitle: Text(s.cameraCalibrated
                    ? 'Calibrada'
                    : 'Usando estimativa genérica (menos precisa)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    _push(context, CameraCalibrationScreen(settings: s)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Ferramenta de triagem. Não substitui o exame oftalmológico '
                'completo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}
