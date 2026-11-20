import 'dart:math' as math;

import 'package:acuidade_visual/src/acuity.dart';
import 'package:acuidade_visual/src/optotypes.dart';
import 'package:acuidade_visual/src/screen_density.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('tamanho do optótipo', () {
    test('20/20 a 6 m tem ~8,73 mm', () {
      expect(optotypeHeightMm(distanceMm: 6000, snellenDenominator: 20),
          closeTo(8.73, 0.01));
    });
    test('20/200 a 3 m tem ~43,6 mm', () {
      expect(optotypeHeightMm(distanceMm: 3000, snellenDenominator: 200),
          closeTo(43.6, 0.1));
    });
    test('20/20 a 40 cm tem ~0,58 mm', () {
      expect(optotypeHeightMm(distanceMm: 400, snellenDenominator: 20),
          closeTo(0.58, 0.01));
    });
  });

  group('notações', () {
    test('20/40', () {
      const l = AcuityLine(40);
      expect(l.decimal, 0.5);
      expect(l.logMar, closeTo(0.301, 0.001));
      expect(l.snellenMetric, '6/12');
    });
    test('20/25 → 6/7,5', () {
      expect(const AcuityLine(25).snellenMetric, '6/7,5');
    });
  });

  test('distância pela DP (pinhole)', () {
    // focal 1371 px, DP 63 mm ocupando 28,8 px → 3 m
    expect(
        distanceFromInterPupilMm(
            focalPx: 1371, interPupilMm: 63, interPupilPx: 28.791),
        closeTo(3000, 1));
  });

  test('mediana', () {
    expect(median([3, 1, 2]), 2);
    expect(median([4, 1, 3, 2]), 2.5);
  });

  test('símbolos sem repetição lado a lado', () {
    final rng = math.Random(1);
    for (var i = 0; i < 200; i++) {
      final s = randomSymbols(tumblingE, 5, rng);
      for (var j = 1; j < s.length; j++) {
        expect(s[j], isNot(s[j - 1]));
      }
    }
  });

  group('densidade de tela iOS', () {
    test('iPhone 14 Pro', () => expect(iosPointsPerInch('iPhone15,2'), 460 / 3));
    test('iPhone SE 3', () => expect(iosPointsPerInch('iPhone14,6'), 163));
    test('iPad mini 6', () => expect(iosPointsPerInch('iPad14,1'), 163));
    test('iPad Air', () => expect(iosPointsPerInch('iPad13,16'), 132));
    test('desconhecido', () => expect(iosPointsPerInch('Watch6,1'), isNull));
  });
}
