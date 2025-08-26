// lib/presentation/widgets/heatmap_calendar.dart
import 'package:flutter/material.dart';
import 'package:habits_timer/application/providers/unified_providers.dart';

class HeatmapCalendar extends StatelessWidget {
  final List<HeatDay?> days;
  final EdgeInsets padding;
  final int columns;
  final double cellSize;
  final double spacing;
  final double roundness;

  const HeatmapCalendar({
    super.key,
    required this.days,
    this.padding = const EdgeInsets.all(8),
    this.columns = 53,
    this.cellSize = 10,
    this.spacing = 2,
    this.roundness = 2,
  });

  @override
  Widget build(BuildContext context) {
    final map = <DateTime, int>{};
    for (final d in days) {
      if (d == null) continue;
      final k = DateTime(d.date.year, d.date.month, d.date.day);
      map[k] = d.minutes;
    }

    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 364));

    final cells = <Widget>[];
    for (int i = 0; i < 365; i++) {
      final day = first.add(Duration(days: i));
      final key = DateTime(day.year, day.month, day.day);
      final minutes = map[key] ?? 0;

      Color color;
      if (minutes <= 0) {
        color = Theme.of(context).colorScheme.surfaceContainerHighest;
      } else if (minutes < 15) {
        color = Colors.green.withOpacity(.25);
      } else if (minutes < 45) {
        color = Colors.green.withOpacity(.55);
      } else {
        color = Colors.green.withOpacity(.9);
      }

      cells.add(Container(
        width: cellSize,
        height: cellSize,
        margin: EdgeInsets.all(spacing / 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(roundness),
          color: color,
        ),
      ));
    }

    return Padding(
      padding: padding,
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        children: cells,
      ),
    );
  }
}
