import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../acuity.dart';
import '../settings.dart';
import 'camera_image_conversion.dart';

/// Mede continuamente a distância do paciente até a tela usando a câmera
/// frontal: detecta o rosto, mede a distância entre os olhos em pixels e
/// converte para milímetros com a distância pupilar (DP) do paciente.
class FaceDistanceEstimator extends ChangeNotifier {
  FaceDistanceEstimator(this.settings);

  final AppSettings settings;

  CameraController? _controller;
  CameraController? get controller => _controller;

  final FaceDetector _detector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableLandmarks: true,
      enableContours: true,
      // O rosto fica pequeno na imagem a 3–4 m.
      minFaceSize: 0.02,
    ),
  );

  bool _busy = false;
  bool _disposed = false;
  final List<double> _window = [];
  static const _windowSize = 9;

  /// Distância entre os olhos (px) no último quadro com rosto, já corrigida
  /// pela rotação da cabeça.
  double? lastRawDpPx;

  /// Mediana dos últimos quadros.
  double? smoothedDpPx;

  /// Lado maior da imagem da câmera, em px.
  double? imageLongSidePx;

  /// Incrementa a cada quadro em que um rosto foi medido.
  int sampleCount = 0;

  DateTime? _lastFaceAt;
  String? error;

  bool get running => _controller?.value.isStreamingImages ?? false;

  bool get faceVisible =>
      _lastFaceAt != null &&
      DateTime.now().difference(_lastFaceAt!) < const Duration(milliseconds: 800);

  /// Distância estimada em mm (null enquanto nenhum rosto foi visto).
  double? get distanceMm {
    final dp = smoothedDpPx, side = imageLongSidePx;
    if (dp == null || side == null || dp <= 0) return null;
    return distanceFromInterPupilMm(
      focalPx: settings.focalNorm * side,
      interPupilMm: settings.patientDpMm,
      interPupilPx: dp,
    );
  }

  Future<void> start() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) throw StateError('Nenhuma câmera encontrada');
      final front = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cams.first,
      );
      final c = CameraController(
        front,
        ResolutionPreset.veryHigh, // 1080p: mais pixels entre os olhos a 3 m
        enableAudio: false,
        imageFormatGroup:
            Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );
      _controller = c;
      await c.initialize();
      if (_disposed) return; // dispose() já libera o controller
      await c.startImageStream(_onImage);
      _notify();
    } catch (e) {
      error = 'Não foi possível abrir a câmera: $e';
      _notify();
    }
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy || _disposed) return;
    _busy = true;
    try {
      final c = _controller;
      if (c == null) return;
      final input =
          inputImageFromCameraImage(image, c.description, c.value.deviceOrientation);
      if (input == null) return;
      final faces = await _detector.processImage(input);
      if (_disposed) return;
      if (faces.isEmpty) {
        lastRawDpPx = null;
        _notify();
        return;
      }
      // Usa o maior rosto (o paciente, não alguém ao fundo).
      final face = faces.reduce((a, b) =>
          a.boundingBox.width * a.boundingBox.height >=
                  b.boundingBox.width * b.boundingBox.height
              ? a
              : b);
      final dp = _interEyePx(face);
      if (dp == null) {
        lastRawDpPx = null;
        _notify();
        return;
      }
      imageLongSidePx = math.max(image.width, image.height).toDouble();
      lastRawDpPx = dp;
      _window.add(dp);
      if (_window.length > _windowSize) _window.removeAt(0);
      smoothedDpPx = median(_window);
      _lastFaceAt = DateTime.now();
      sampleCount++;
      error = null;
      _notify();
    } catch (e) {
      error = 'Erro na detecção: $e';
      _notify();
    } finally {
      _busy = false;
    }
  }

  /// Distância entre os centros dos olhos. Usa o contorno dos olhos (média
  /// de 16 pontos, precisão sub-pixel) e, na falta dele, os landmarks.
  double? _interEyePx(Face face) {
    math.Point<double>? centroid(FaceContourType t) {
      final pts = face.contours[t]?.points;
      if (pts == null || pts.isEmpty) return null;
      var x = 0.0, y = 0.0;
      for (final p in pts) {
        x += p.x;
        y += p.y;
      }
      return math.Point(x / pts.length, y / pts.length);
    }

    math.Point<double>? landmark(FaceLandmarkType t) {
      final p = face.landmarks[t]?.position;
      return p == null ? null : math.Point(p.x.toDouble(), p.y.toDouble());
    }

    var l = centroid(FaceContourType.leftEye);
    var r = centroid(FaceContourType.rightEye);
    if (l == null || r == null) {
      l = landmark(FaceLandmarkType.leftEye);
      r = landmark(FaceLandmarkType.rightEye);
    }
    if (l == null || r == null) return null;

    var d = l.distanceTo(r);
    // Cabeça girada para o lado encurta a distância aparente.
    final yaw = face.headEulerAngleY;
    if (yaw != null && yaw.abs() < 35) {
      d /= math.cos(yaw * math.pi / 180);
    }
    return d > 2 ? d : null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    final c = _controller;
    _controller = null;
    () async {
      try {
        if (c != null && c.value.isStreamingImages) await c.stopImageStream();
      } catch (_) {}
      await c?.dispose();
      await _detector.close();
    }();
    super.dispose();
  }
}
