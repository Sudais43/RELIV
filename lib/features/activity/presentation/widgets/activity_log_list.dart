import 'package:material_ui/material_ui.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../data/models/activity_model.dart';

class ActivityLogList extends StatelessWidget {
  const ActivityLogList({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<ActivityLog>>(
      valueListenable: UserHive.box<ActivityLog>('activity_logs').listenable(),
      builder: (context, box, _) {
        if (box.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text(
                "No activities logged yet.\nTap 'Move' to log your first workout!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final logs = box.values.toList().reversed.toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: logs.length > 5 ? 5 : logs.length,
          itemBuilder: (context, index) {
            final log = logs[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: GlassCard(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.red,
                    child: Icon(Icons.directions_run, color: Colors.white),
                  ),
                  title: Text(
                    log.activityName,
                    style: AppTheme.body().copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    "${log.durationMinutes} mins • ${DateFormat('MMM dd, hh:mm a').format(log.timestamp)}",
                    style: AppTheme.body().copyWith(fontSize: 12, color: Colors.grey),
                  ),
                  trailing: log.caloriesBurned != null
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department, color: Colors.orange, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              "${log.caloriesBurned}",
                              style: AppTheme.body().copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        )
                      : null,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
