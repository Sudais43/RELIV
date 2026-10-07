import 'package:hive_flutter/hive_flutter.dart';
import 'user_hive_scope.dart';

import '../../../features/exercise/data/models/exercise_log_model.dart';
import '../../../features/exercise/data/models/exercise_model.dart';
import '../../../features/nutrition/data/models/food_model.dart';
import '../../../features/profile/data/models/user_profile_model.dart';
import 'exercise_service.dart';
import 'log_service.dart';

class AnalyticsService {
  static double calculateCalories({
    required double met,
    required int durationMinutes,
    required double weightKg,
  }) {
    final hours = durationMinutes / 60.0;
    return met * weightKg * hours;
  }

  static double resolvedWeightKg(UserProfile? profile, {double? overrideWeightKg}) {
    if (overrideWeightKg != null && overrideWeightKg > 0) {
      return overrideWeightKg;
    }

    if (profile != null && profile.weightKg > 0) {
      return profile.weightKg;
    }

    return 70.0;
  }

  static double calculateCaloriesForExercise(
    Exercise exercise,
    int durationMinutes, {
    UserProfile? profile,
    double? overrideWeightKg,
  }) {
    final weightKg = resolvedWeightKg(profile, overrideWeightKg: overrideWeightKg);
    return calculateCalories(met: exercise.met, durationMinutes: durationMinutes, weightKg: weightKg);
  }

  static double totalCaloriesBurnedToday() {
    return getLogsForDateRange(DateTime.now(), DateTime.now()).fold<double>(0, (sum, log) => sum + log.calories);
  }

  static double totalCaloriesBurnedWeekly() {
    final now = DateTime.now();
    final weekAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
    return getLogsForDateRange(weekAgo, now).fold<double>(0, (sum, log) => sum + log.calories);
  }

  static double totalCaloriesBurnedForRange(DateTime start, DateTime end) {
    return getLogsForDateRange(start, end).fold<double>(0, (sum, log) => sum + log.calories);
  }

  static double totalCaloriesConsumedToday() {
    final foodBox = UserHive.box<FoodLog>('food_logs');
    final now = DateTime.now();
    return foodBox.values
        .where((log) => _isSameDay(log.timestamp, now))
        .fold<double>(0, (sum, log) => sum + (log.calories ?? 0));
  }

  static double totalCaloriesConsumedForRange(DateTime start, DateTime end) {
    final foodBox = UserHive.box<FoodLog>('food_logs');
    final cleanedStart = DateTime(start.year, start.month, start.day);
    final cleanedEnd = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
    return foodBox.values
        .where((log) => !log.timestamp.isBefore(cleanedStart) && !log.timestamp.isAfter(cleanedEnd))
        .fold<double>(0, (sum, log) => sum + (log.calories ?? 0));
  }

  static double netCaloriesToday() {
    return totalCaloriesConsumedToday() - totalCaloriesBurnedToday();
  }

  static double netCaloriesForRange(DateTime start, DateTime end) {
    return totalCaloriesConsumedForRange(start, end) - totalCaloriesBurnedForRange(start, end);
  }

  static double calorieBalanceProgressForRange(DateTime start, DateTime end) {
    final consumed = totalCaloriesConsumedForRange(start, end);
    final burned = totalCaloriesBurnedForRange(start, end);
    final total = consumed + burned;
    if (total <= 0) {
      return 0;
    }

    return (burned / total).clamp(0.0, 1.0);
  }

  static Map<String, double> groupCaloriesByExercise({DateTime? start, DateTime? end}) {
    final logs = getLogsForDateRange(start ?? DateTime.now(), end ?? DateTime.now());
    final grouped = <String, double>{};

    for (final log in logs) {
      final exerciseName = exerciseForLog(log)?.name ?? log.exerciseId;
      grouped[exerciseName] = (grouped[exerciseName] ?? 0) + log.calories;
    }

    return grouped;
  }

  static List<ExerciseLog> getLogsForDateRange(DateTime start, DateTime end) {
    final cleanedStart = DateTime(start.year, start.month, start.day);
    final cleanedEnd = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
    return LogService.instance
        .getAllLogs()
        .where((log) => !log.timestamp.isBefore(cleanedStart) && !log.timestamp.isAfter(cleanedEnd))
        .toList(growable: false);
  }

  static Exercise? exerciseForLog(ExerciseLog log) {
    return ExerciseService.instance.getById(log.exerciseId);
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}