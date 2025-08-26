import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/services/notifications_service.dart';

class StartupRescheduler extends ConsumerWidget {
  const StartupRescheduler({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final service = NotificationsService();

      await service.scheduleWeeklyForAll(
        weekdays: const [DateTime.monday, DateTime.wednesday, DateTime.friday],
        minute: 9,
        title: 'On avance ?',
        body: 'Petit rappel pour tes habitudes',
        activityId: 0,
      );

      await service.scheduleMonthlyForAll(
        dayOfMonth: 1,
        minute: 9,
        title: 'Bilan mensuel',
        body: 'Nouveaux objectifs !',
        activityId: 0,
      );
    });

    return const SizedBox.shrink();
  }
}
