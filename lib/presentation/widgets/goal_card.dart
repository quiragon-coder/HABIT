import 'package:flutter/material.dart';

class GoalProgress {
  final int weeklyGoalMinutes;
  final int weeklyDoneMinutes;
  final int monthlyGoalMinutes;
  final int monthlyDoneMinutes;

  const GoalProgress({
    required this.weeklyGoalMinutes,
    required this.weeklyDoneMinutes,
    required this.monthlyGoalMinutes,
    required this.monthlyDoneMinutes,
  });

  double get weeklyPct =>
      weeklyGoalMinutes == 0 ? 0 : weeklyDoneMinutes / weeklyGoalMinutes;

  double get monthlyPct =>
      monthlyGoalMinutes == 0 ? 0 : monthlyDoneMinutes / monthlyGoalMinutes;
}

class GoalCard extends StatelessWidget {
  final String activityName;
  final GoalProgress progress;

  const GoalCard({
    super.key,
    required this.activityName,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activityName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            _Bar(
              label: 'Semaine',
              value: progress.weeklyPct.clamp(0, 1),
              text: '${progress.weeklyDoneMinutes}/${progress.weeklyGoalMinutes} min',
              color: cs.primary,
            ),
            const SizedBox(height: 8),
            _Bar(
              label: 'Mois',
              value: progress.monthlyPct.clamp(0, 1),
              text: '${progress.monthlyDoneMinutes}/${progress.monthlyGoalMinutes} min',
              color: cs.tertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final double value;
  final String text;
  final Color color;

  const _Bar({
    required this.label,
    required this.value,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
