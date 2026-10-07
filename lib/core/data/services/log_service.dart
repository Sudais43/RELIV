import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../features/exercise/data/models/exercise_log_model.dart';
import '../../../features/exercise/data/repositories/exercise_log_repository.dart';
import 'exercise_service.dart';
import 'user_hive_scope.dart';

class LogService {
  LogService._();

  static final LogService instance = LogService._();

  static const String logsBoxName = 'exercise_logs';
  static const Duration duplicateGuardWindow = Duration(seconds: 2);

  Box<ExerciseLog> get logsBox => UserHive.box<ExerciseLog>(logsBoxName);
  final ExerciseLogRepository _repository = ExerciseLogRepository();

  final Map<String, DateTime> _recentSubmissions = {};

  Future<void> addLog(ExerciseLog log) async {
    await _cleanupInvalidLogs();

    final exercise = ExerciseService.instance.getById(log.exerciseId);
    if (exercise == null) {
      throw StateError('Cannot save exercise log for missing exercise: ${log.exerciseId}');
    }

    final fingerprint = _fingerprint(log.exerciseId, log.durationMinutes, log.timestamp);
    final now = DateTime.now();
    final recent = _recentSubmissions[fingerprint];
    if (recent != null && now.difference(recent) < duplicateGuardWindow) {
      return;
    }
    _recentSubmissions[fingerprint] = now;

    if (_hasDuplicateOnDisk(log)) {
      return;
    }

    await logsBox.put(log.id, log);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.syncLog(log, user.uid);
    }
  }

  List<ExerciseLog> getLogsByDate(DateTime date) {
    final validLogs = logsBox.values.where(_isValidLog).where((log) => _isSameDay(log.timestamp, date));
    return validLogs.toList(growable: false);
  }

  List<ExerciseLog> getAllLogs() {
    return logsBox.values.where(_isValidLog).toList(growable: false);
  }

  Future<void> deleteLog(ExerciseLog log) async {
    await log.delete();
  }

  void resetTransientState() {
    _recentSubmissions.clear();
  }

  Future<void> _cleanupInvalidLogs() async {
    final invalidKeys = <dynamic>[];
    for (final entry in logsBox.toMap().entries) {
      final value = entry.value;
      if (!ExerciseService.instance.hasExercise(value.exerciseId)) {
        invalidKeys.add(entry.key);
      }
    }

    for (final key in invalidKeys) {
      await logsBox.delete(key);
    }
  }

  bool _isValidLog(ExerciseLog log) {
    return ExerciseService.instance.hasExercise(log.exerciseId);
  }

  bool _hasDuplicateOnDisk(ExerciseLog log) {
    return logsBox.values.any((existing) {
      if (existing.exerciseId != log.exerciseId) {
        return false;
      }

      final withinWindow = existing.timestamp.difference(log.timestamp).abs() < duplicateGuardWindow;
      return withinWindow && existing.durationMinutes == log.durationMinutes && (existing.calories - log.calories).abs() < 0.5;
    });
  }

  String _fingerprint(String exerciseId, int durationMinutes, DateTime timestamp) {
    return '$exerciseId:$durationMinutes:${timestamp.toIso8601String().substring(0, 16)}';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}