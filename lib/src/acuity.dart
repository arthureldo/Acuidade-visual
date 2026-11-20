import 'dart:math' as math;

/// Linhas da tabela, em notação Snellen 20/x (da maior para a menor).
const List<int> snellenDenominators = [200, 100, 70, 50, 40, 30, 25, 20, 15, 10];

/// Altura do optótipo em mm.
///
/// Pelo padrão de Snellen, a letra 20/20 tem 5 minutos de arco de altura
/// (cada traço = 1 minuto de arco). Uma linha 20/x é x/20 vezes maior.
double optotypeHeightMm({
  required double distanceMm,
  required num snellenDenominator,
}) {
  final arcMinutes = 5.0 * snellenDenominator / 20.0;
  final angleRad = arcMinutes / 60.0 * math.pi / 180.0;
  return 2.0 * distanceMm * math.tan(angleRad / 2.0);
}

class AcuityLine {
  const AcuityLine(this.denominator);

  final int denominator;

  String get snellenFeet => '20/$denominator';

  /// Notação métrica (6/x).
  String get snellenMetric {
    final m = 6.0 * denominator / 20.0;
    return '6/${formatNumber(m, m == m.roundToDouble() ? 0 : 1)}';
  }

  double get decimal => 20.0 / denominator;

  double get logMar => math.log(denominator / 20.0) / math.ln10;

  String get description =>
      '$snellenFeet  ·  $snellenMetric  ·  decimal ${formatNumber(decimal, 2)}'
      '  ·  logMAR ${formatNumber(logMar, 2)}';
}

/// Formata com vírgula decimal (pt-BR).
String formatNumber(double v, int digits) {
  final s = v.toStringAsFixed(digits).replaceAll('.', ',');
  return s == '-0,00' ? '0,00' : s;
}

/// Converte a distância entre os olhos na imagem em distância até a câmera
/// (modelo pinhole): distância = focal_px × DP_mm / DP_px.
double distanceFromInterPupilMm({
  required double focalPx,
  required double interPupilMm,
  required double interPupilPx,
}) =>
    focalPx * interPupilMm / interPupilPx;

/// Mediana de uma lista (não vazia).
double median(List<double> values) {
  final s = [...values]..sort();
  final mid = s.length ~/ 2;
  return s.length.isOdd ? s[mid] : (s[mid - 1] + s[mid]) / 2.0;
}
