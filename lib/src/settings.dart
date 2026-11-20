import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screen_density.dart';

enum DistanceMode { camera, fixed }

enum OptotypeKind { letters, tumblingE }

/// Distância focal ÷ lado maior da imagem, estimada para uma câmera frontal
/// com campo de visão horizontal de ~70°. Usada até a câmera ser calibrada.
final double defaultFocalNorm = 0.5 / math.tan(35 * math.pi / 180);

class AppSettings extends ChangeNotifier {
  AppSettings._(this._prefs);

  final SharedPreferences _prefs;
  double? _deviceDefaultPxPerMm;

  static Future<AppSettings> load() async {
    final s = AppSettings._(await SharedPreferences.getInstance());
    s._deviceDefaultPxPerMm = await knownLogicalPxPerMm();
    return s;
  }

  // --- Tela ---------------------------------------------------------------
  double? get deviceDefaultPxPerMm => _deviceDefaultPxPerMm;
  double? get calibratedPxPerMm => _prefs.getDouble('pxPerMm');

  /// Pixels lógicos por mm da tela (null = precisa calibrar).
  double? get pxPerMm => calibratedPxPerMm ?? _deviceDefaultPxPerMm;

  Future<void> setPxPerMm(double? v) => _set('pxPerMm', v);

  // --- Câmera -------------------------------------------------------------
  bool get cameraCalibrated => _prefs.getDouble('focalNorm') != null;
  double get focalNorm => _prefs.getDouble('focalNorm') ?? defaultFocalNorm;
  Future<void> setFocalNorm(double? v) => _set('focalNorm', v);

  // --- Exame --------------------------------------------------------------
  DistanceMode get distanceMode =>
      DistanceMode.values[_prefs.getInt('distanceMode') ?? 0];
  Future<void> setDistanceMode(DistanceMode m) => _setInt('distanceMode', m.index);

  double get fixedDistanceM => _prefs.getDouble('fixedDistanceM') ?? 3.0;
  Future<void> setFixedDistanceM(double v) => _set('fixedDistanceM', v);

  /// Distância pupilar do paciente. Média de adultos ≈ 63 mm.
  double get patientDpMm => _prefs.getDouble('patientDpMm') ?? 63.0;
  Future<void> setPatientDpMm(double v) => _set('patientDpMm', v);

  OptotypeKind get optotype =>
      OptotypeKind.values[_prefs.getInt('optotype') ?? 0];
  Future<void> setOptotype(OptotypeKind k) => _setInt('optotype', k.index);

  bool get mirror => _prefs.getBool('mirror') ?? false;
  Future<void> setMirror(bool v) => _setBool('mirror', v);

  bool get showPreview => _prefs.getBool('showPreview') ?? true;
  Future<void> setShowPreview(bool v) => _setBool('showPreview', v);

  // --- util ---------------------------------------------------------------
  Future<void> _set(String k, double? v) async {
    v == null ? await _prefs.remove(k) : await _prefs.setDouble(k, v);
    notifyListeners();
  }

  Future<void> _setInt(String k, int v) async {
    await _prefs.setInt(k, v);
    notifyListeners();
  }

  Future<void> _setBool(String k, bool v) async {
    await _prefs.setBool(k, v);
    notifyListeners();
  }
}
