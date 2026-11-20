import 'package:acuidade_visual/src/optotypes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('desenha todos os optótipos sem erro', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Wrap(children: [
        for (final s in [...sloanLetters.split(''), ...tumblingE])
          Optotype(s, size: 50),
      ]),
    ));
    expect(find.byType(Optotype), findsNWidgets(12));
  });
}
