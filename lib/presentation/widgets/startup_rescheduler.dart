import 'package:flutter/material.dart';
import '../../application/services/notifications_service.dart';

class StartupRescheduler extends StatelessWidget {
  const StartupRescheduler({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await NotificationsService.init();
      await NotificationsService.requestPermissions();
      // Example: schedule sample weekly (Mon 20:00) and monthly (1st 20:00) for activityId=1
      await NotificationsService.scheduleWeeklyForAll(
          1, 'Rappel hebdo', 'N\'oublie pas ta session', 1, 20, 0);
      await NotificationsService.scheduleMonthlyForAll(
          1, 'Rappel mensuel', 'Point mensuel', 1, 20, 0);
    });
    return const SizedBox.shrink();
  }
}
