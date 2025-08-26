import 'package:flutter/material.dart';
import '../../application/services/notifications_service.dart';

class NudgeSettingsDialog extends StatelessWidget {
  const NudgeSettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rappels'),
      content: const Text('Configurer les rappels.'),
      actions: [
        TextButton(
          onPressed: () async {
            await NotificationsService.scheduleWeeklyForAll(
                1, 'Rappel', 'Hebdo', 1, 9, 0);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
