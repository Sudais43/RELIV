import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'workout_log_model.g.dart';

@HiveType(typeId: 8)
class WorkoutLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String exerciseName;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final int durationMinutes;

  @HiveField(4)
  final int caloriesBurned;

  @HiveField(5)
  final int? sets;

  @HiveField(6)
  final int? reps;

  @HiveField(7)
  final double? weight;

  @HiveField(8, defaultValue: false)
  bool isSynced;

  WorkoutLog({
    String? id,
    required this.exerciseName,
    required this.timestamp,
    required this.durationMinutes,
    required this.caloriesBurned,
    this.sets,
    this.reps,
    this.weight,
    this.isSynced = false,
  }) : id = id ?? 'WRK_${const Uuid().v4()}';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseName': exerciseName,
      'timestamp': timestamp.toIso8601String(),
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'isSynced': isSynced,
    };
  }

  factory WorkoutLog.fromMap(Map<String, dynamic> map) {
    return WorkoutLog(
      id: map['id'],
      exerciseName: map['exerciseName'],
      timestamp: DateTime.parse(map['timestamp']),
      durationMinutes: map['durationMinutes'],
      caloriesBurned: map['caloriesBurned'],
      sets: map['sets'],
      reps: map['reps'],
      weight: (map['weight'] as num?)?.toDouble(),
      isSynced: map['isSynced'] ?? false,
    );
  }
}
