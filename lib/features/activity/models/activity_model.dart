import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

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

  @HiveField(4, defaultValue: false)
  bool isSynced;

  @HiveField(5)
  String id;

  ActivityLog({
    String? id,
    required this.activityName,
    required this.durationMinutes,
    required this.timestamp,
    this.caloriesBurned,
    this.isSynced = false,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'activityName': activityName,
      'durationMinutes': durationMinutes,
      'timestamp': timestamp.toIso8601String(),
      'caloriesBurned': caloriesBurned,
      'isSynced': isSynced,
    };
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'],
      activityName: map['activityName'],
      durationMinutes: map['durationMinutes'],
      timestamp: DateTime.parse(map['timestamp']),
      caloriesBurned: map['caloriesBurned'],
      isSynced: map['isSynced'] ?? false,
    );
  }
}
