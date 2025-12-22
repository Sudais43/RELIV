import 'package:hive/hive.dart';

part 'activity_model.g.dart';

@HiveType(typeId: 3)
class ActivityLog extends HiveObject {
  @HiveField(0)
  final String activityName; // e.g., "Running"

  @HiveField(1)
  final int durationMinutes;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final int? caloriesBurned; // Optional calories burned

  ActivityLog({
    required this.activityName,
    required this.durationMinutes,
    required this.timestamp,
    this.caloriesBurned,
  });
}
