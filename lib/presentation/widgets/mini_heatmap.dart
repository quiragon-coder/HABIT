// lib/presentation/widgets/mini_heatmap.dart
import 'package:flutter/material.dart';
import 'package:habits_timer/application/providers/unified_providers.dart';

class MiniHeatmap extends StatelessWidget {
  final List<HeatDay> days;

  const MiniHeatmap({super.key, required this.days});

  @override
  Widget build(BuildContext context) {
    final map = {for (final d in days) DateTime(d.date.year, d.date.month, d.date.day): d.minutes};
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 27));

    final boxes = <Widget>[];
    for (int i = 0; i < 28; i++) {
      final day = first.add(Duration(days: i));
      final key = DateTime(day.year, day.month, day.day);
      final minutes = map[key] ?? 0;

      Color color;
      if (minutes <= 0) {
        color = Theme.of(context).colorScheme.surfaceVariant;
      } else if (minutes < 15) {
        color = Colors.blue.withOpacity(.25);
      } else if (minutes < 45) {
        color = Colors.blue.withOpacity(.55);
      } else {
        color = Colors.blue.withOpacity(.9);
      }

      boxes.add(Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: color,
        ),
      ));
    }

    return Wrap(
      spacing: 2,
      runSpacing: 2,
      children: boxes,
    );
  }
}
