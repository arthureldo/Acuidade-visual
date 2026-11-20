import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Letras no estilo Sloan, desenhadas numa grade 5×5 (traço = 1 unidade).
/// Desenhamos à mão para não depender de fontes com licença restrita.
const String sloanLetters = 'CDHKNOVZ';

/// E direcional: 'E0' = abertura à direita, 'E90' = para baixo,
/// 'E180' = à esquerda, 'E270' = para cima.
const List<String> tumblingE = ['E0', 'E90', 'E180', 'E270'];

/// Sorteia [count] símbolos sem repetir o mesmo símbolo lado a lado.
List<String> randomSymbols(List<String> pool, int count, math.Random rng) {
  final out = <String>[];
  while (out.length < count) {
    final s = pool[rng.nextInt(pool.length)];
    if (out.isNotEmpty && out.last == s) continue;
    if (pool.length > count && out.contains(s)) continue;
    out.add(s);
  }
  return out;
}

class Optotype extends StatelessWidget {
  const Optotype(this.symbol, {super.key, required this.size});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: OptotypePainter(symbol)),
      );
}

class OptotypePainter extends CustomPainter {
  OptotypePainter(this.symbol, {this.color = Colors.black});

  final String symbol;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 5.0;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(u);

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    void rect(double l, double t, double w, double h) =>
        canvas.drawRect(Rect.fromLTWH(l, t, w, h), fill);
    void poly(List<Offset> pts) =>
        canvas.drawPath(Path()..addPolygon(pts, true), fill);
    const center = Offset(2.5, 2.5);
    final ring = Rect.fromCircle(center: center, radius: 2.0);

    if (symbol.startsWith('E')) {
      final degrees = int.tryParse(symbol.substring(1)) ?? 0;
      canvas.translate(2.5, 2.5);
      canvas.rotate(degrees * math.pi / 180.0);
      canvas.translate(-2.5, -2.5);
      rect(0, 0, 1, 5);
      rect(0, 0, 5, 1);
      rect(0, 2, 5, 1);
      rect(0, 4, 5, 1);
    } else {
      switch (symbol) {
        case 'C':
          // Abertura de 1 unidade à direita.
          const gap = 0.26;
          canvas.drawArc(ring, gap, 2 * math.pi - 2 * gap, false, stroke);
        case 'D':
          rect(0, 0, 1, 5);
          rect(1, 0, 1.5, 1);
          rect(1, 4, 1.5, 1);
          canvas.drawArc(ring, -math.pi / 2, math.pi, false, stroke);
        case 'H':
          rect(0, 0, 1, 5);
          rect(4, 0, 1, 5);
          rect(1, 2, 3, 1);
        case 'K':
          rect(0, 0, 1, 5);
          poly(const [Offset(1, 1.95), Offset(3.6, 0), Offset(5, 0), Offset(1, 3.45)]);
          poly(const [Offset(1.55, 2.95), Offset(2.45, 2.05), Offset(5, 5), Offset(3.75, 5)]);
        case 'N':
          rect(0, 0, 1, 5);
          rect(4, 0, 1, 5);
          canvas.drawLine(const Offset(0.6, 0), const Offset(4.4, 5),
              stroke..strokeWidth = 1.28);
        case 'O':
          canvas.drawOval(ring, stroke);
        case 'V':
          poly(const [
            Offset(0, 0),
            Offset(1.08, 0),
            Offset(2.5, 3.55),
            Offset(3.92, 0),
            Offset(5, 0),
            Offset(3, 5),
            Offset(2, 5),
          ]);
        case 'Z':
          rect(0, 0, 5, 1);
          rect(0, 4, 5, 1);
          poly(const [Offset(3.7, 1), Offset(5, 1), Offset(1.3, 4), Offset(0, 4)]);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OptotypePainter old) =>
      old.symbol != symbol || old.color != color;
}
