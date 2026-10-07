import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'exercise_log_model.g.dart';

@HiveType(typeId: 21)
class ExerciseLog extends HiveObject {
  @HiveField(0)
  final String exerciseId;

  @HiveField(1)
  final int durationMinutes;

  @HiveField(2)
  final double calories;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String id;

  @HiveField(5, defaultValue: false)
  bool isSynced;

  ExerciseLog({
    String? id,
    required this.exerciseId,
    required this.durationMinutes,
    required this.calories,
    required this.timestamp,
    this.isSynced = false,
  }) : id = id ?? 'EXL_${const Uuid().v4()}';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'durationMinutes': durationMinutes,
      'calories': calories,
      'timestamp': timestamp.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory ExerciseLog.fromMap(Map<String, dynamic> map) {
    return ExerciseLog(
      id: map['id'] as String?,
      exerciseId: map['exerciseId'] as String,
      durationMinutes: map['durationMinutes'] as int,
      calories: (map['calories'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp'] as String),
      isSynced: map['isSynced'] as bool? ?? false,
    );
  }
}