import 'package:flutter/material.dart';

import 'acuity.dart';

/// Campo numérico com botões − e +.
class ValueStepper extends StatelessWidget {
  const ValueStepper({
    super.key,
    required this.label,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.unit,
    required this.digits,
    required this.onChanged,
  });

  final String label;
  final double value, step, min, max;
  final String unit;
  final int digits;
  final ValueChanged<double> onChanged;

  void _change(double delta) {
    final v = (value + delta).clamp(min, max);
    // Arredonda para evitar 2.9999999.
    onChanged(double.parse(v.toStringAsFixed(digits)));
  }

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(label)),
          IconButton(
              onPressed: value > min ? () => _change(-step) : null,
              icon: const Icon(Icons.remove_circle_outline)),
          SizedBox(
            width: 84,
            child: Text('${formatNumber(value, digits)} $unit',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
          ),
          IconButton(
              onPressed: value < max ? () => _change(step) : null,
              icon: const Icon(Icons.add_circle_outline)),
        ],
      );
}
