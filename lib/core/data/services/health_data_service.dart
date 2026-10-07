import 'package:hive/hive.dart';
import '../../../features/medication/data/models/medication_model.dart';
import '../../../features/nutrition/data/models/food_model.dart';
import '../../../features/workout/data/models/workout_log_model.dart';
import 'user_hive_scope.dart';

/// Centralized service for accessing and normalizing health data across the app
/// This ensures all screens read from consistent data sources and can prepare
/// normalized data for LLM consumption
class HealthDataService {
  static HealthDataService? _instance;
  
  factory HealthDataService() {
    _instance ??= HealthDataService._internal();
    return _instance!;
  }
  
  HealthDataService._internal();

  // Hive box getters for type-safe access
  Box<Medication> get medicationsBox => UserHive.box<Medication>('medications');
  Box<FoodLog> get foodLogsBox => UserHive.box<FoodLog>('food_logs');
  Box<WorkoutLog> get workoutLogsBox => UserHive.box<WorkoutLog>('workout_logs');

  /// Get all medications
  List<Medication> getAllMedications() {
    return medicationsBox.values.toList();
  }

  /// Get food logs for a specific date
  List<FoodLog> getFoodLogsForDate(DateTime date) {
    return foodLogsBox.values.where((log) => _isSameDay(log.timestamp, date)).toList();
  }

  /// Get workout logs for a specific date
  List<WorkoutLog> getWorkoutLogsForDate(DateTime date) {
    return workoutLogsBox.values.where((log) => _isSameDay(log.timestamp, date)).toList();
  }

  /// Get all food logs
  List<FoodLog> getAllFoodLogs() {
    return foodLogsBox.values.toList();
  }

  /// Get all workout logs
  List<WorkoutLog> getAllWorkoutLogs() {
    return workoutLogsBox.values.toList();
  }

  /// Get food logs for a date range
  List<FoodLog> getFoodLogsForRange(DateTime start, DateTime end) {
    return foodLogsBox.values.where((log) => 
      log.timestamp.isAfter(start.subtract(const Duration(days: 1))) &&
      log.timestamp.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  /// Get workout logs for a date range
  List<WorkoutLog> getWorkoutLogsForRange(DateTime start, DateTime end) {
    return workoutLogsBox.values.where((log) => 
      log.timestamp.isAfter(start.subtract(const Duration(days: 1))) &&
      log.timestamp.isBefore(end.add(const Duration(days: 1)))
    ).toList();
  }

  /// Get today's stats
  TodayStats getTodayStats() {
    final today = DateTime.now();
    final foodLogs = getFoodLogsForDate(today);
    final workoutLogs = getWorkoutLogsForDate(today);
    final medications = getAllMedications();

    return TodayStats(
      mealsLogged: foodLogs.length,
      exercisesCompleted: workoutLogs.length,
      medicationsScheduled: medications.length,
      totalCaloriesConsumed: foodLogs.fold<int>(0, (sum, log) => sum + (log.calories ?? 0)),
      totalCaloriesBurned: workoutLogs.fold<int>(0, (sum, log) => sum + log.caloriesBurned),
      totalWorkoutMinutes: workoutLogs.fold<int>(0, (sum, log) => sum + log.durationMinutes),
    );
  }

  /// Normalize all health data to JSON format for LLM consumption
  /// This creates a structured representation of the user's health data
  Map<String, dynamic> normalizeHealthDataForLLM({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final medications = getAllMedications();
    final foodLogs = getFoodLogsForRange(start, end);
    final workoutLogs = getWorkoutLogsForRange(start, end);

    return {
      'timestamp': DateTime.now().toIso8601String(),
      'date_range': {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      },
      'medications': medications.map((med) => {
        'name': med.name,
        'dosage': med.dosage,
        'time': med.time,
        'instructions': med.instructions,
      }).toList(),
      'nutrition': {
        'total_meals': foodLogs.length,
        'total_calories': foodLogs.fold<int>(0, (sum, log) => sum + (log.calories ?? 0)),
        'logs': foodLogs.map((log) => {
          'timestamp': log.timestamp.toIso8601String(),
          'meal_type': log.mealType,
          'food_name': log.mealName,
          'calories': log.calories,
          'protein': log.protein,
          'carbs': log.carbs,
          'fat': log.fat,
        }).toList(),
      },
      'workouts': {
        'total_exercises': workoutLogs.length,
        'total_minutes': workoutLogs.fold<int>(0, (sum, log) => sum + log.durationMinutes),
        'total_calories_burned': workoutLogs.fold<int>(0, (sum, log) => sum + log.caloriesBurned),
        'logs': workoutLogs.map((log) => {
          'timestamp': log.timestamp.toIso8601String(),
          'exercise_name': log.exerciseName,
          'duration_minutes': log.durationMinutes,
          'calories_burned': log.caloriesBurned,
          'sets': log.sets,
          'reps': log.reps,
          'weight': log.weight,
        }).toList(),
      },
      'summary': {
        'medication_count': medications.length,
        'meals_logged': foodLogs.length,
        'workouts_completed': workoutLogs.length,
        'average_daily_calories': foodLogs.isEmpty ? 0 : 
          (foodLogs.fold<int>(0, (sum, log) => sum + (log.calories ?? 0)) / 
          (end.difference(start).inDays + 1)).round(),
        'average_daily_workout_minutes': workoutLogs.isEmpty ? 0 : 
          (workoutLogs.fold<int>(0, (sum, log) => sum + log.durationMinutes) / 
          (end.difference(start).inDays + 1)).round(),
      },
    };
  }

  /// Get weekly summary for analytics
  WeeklySummary getWeeklySummary() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    
    final foodLogs = getFoodLogsForRange(weekAgo, now);
    final workoutLogs = getWorkoutLogsForRange(weekAgo, now);

    return WeeklySummary(
      totalMeals: foodLogs.length,
      totalCalories: foodLogs.fold<int>(0, (sum, log) => sum + (log.calories ?? 0)),
      totalWorkouts: workoutLogs.length,
      totalWorkoutMinutes: workoutLogs.fold<int>(0, (sum, log) => sum + log.durationMinutes),
      totalCaloriesBurned: workoutLogs.fold<int>(0, (sum, log) => sum + log.caloriesBurned),
      averageDailyCalories: foodLogs.isEmpty ? 0 : 
        (foodLogs.fold<int>(0, (sum, log) => sum + (log.calories ?? 0)) / 7).round(),
      averageDailyWorkoutMinutes: workoutLogs.isEmpty ? 0 : 
        (workoutLogs.fold<int>(0, (sum, log) => sum + log.durationMinutes) / 7).round(),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

/// Today's health statistics
class TodayStats {
  final int mealsLogged;
  final int exercisesCompleted;
  final int medicationsScheduled;
  final int totalCaloriesConsumed;
  final int totalCaloriesBurned;
  final int totalWorkoutMinutes;

  TodayStats({
    required this.mealsLogged,
    required this.exercisesCompleted,
    required this.medicationsScheduled,
    required this.totalCaloriesConsumed,
    required this.totalCaloriesBurned,
    required this.totalWorkoutMinutes,
  });

  int get netCalories => totalCaloriesConsumed - totalCaloriesBurned;
  
  bool get hasLoggedMeal => mealsLogged > 0;
  bool get hasLoggedExercise => exercisesCompleted > 0;
  bool get hasMedications => medicationsScheduled > 0;
}

/// Weekly health summary
class WeeklySummary {
  final int totalMeals;
  final int totalCalories;
  final int totalWorkouts;
  final int totalWorkoutMinutes;
  final int totalCaloriesBurned;
  final int averageDailyCalories;
  final int averageDailyWorkoutMinutes;

  WeeklySummary({
    required this.totalMeals,
    required this.totalCalories,
    required this.totalWorkouts,
    required this.totalWorkoutMinutes,
    required this.totalCaloriesBurned,
    required this.averageDailyCalories,
    required this.averageDailyWorkoutMinutes,
  });
}
