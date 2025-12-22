import 'package:hive/hive.dart';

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

  WorkoutLog({
    required this.id,
    required this.exerciseName,
    required this.timestamp,
    required this.durationMinutes,
    required this.caloriesBurned,
    this.sets,
    this.reps,
    this.weight,
  });
}
