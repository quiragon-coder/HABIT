import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/services/notifications_service.dart';

class NudgeSettingsDialog extends ConsumerStatefulWidget {
  const NudgeSettingsDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (_) => const Dialog(child: NudgeSettingsDialog()),
    );
  }

  @override
  ConsumerState<NudgeSettingsDialog> createState() => _NudgeSettingsDialogState();
}

class _NudgeSettingsDialogState extends ConsumerState<NudgeSettingsDialog> {
  final _weekdays = <int>{DateTime.monday, DateTime.wednesday, DateTime.friday};
  int _minute = 9;
  String _title = 'Petit rappel';
  String _body = 'On s’y met ?';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Rappels récurrents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),

          // … contrôles UI (switch / chips / champs) …

          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () async {
                  final service = NotificationsService();

                  // Hebdo
                  await service.scheduleWeeklyForAll(
                    weekdays: _weekdays.toList()..sort(),
                    minute: _minute,
                    title: _title,
                    body: _body,
                    activityId: 0, // requis par la signature actuelle
                  );

                  // Mensuel (ex: le 1er à la même minute)
                  await service.scheduleMonthlyForAll(
                    dayOfMonth: 1,
                    minute: _minute,
                    title: 'Bilan mensuel',
                    body: 'C’est reparti !',
                    activityId: 0,
                  );

                  if (mounted) Navigator.pop(context);
                },
                child: const Text('Enregistrer'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
