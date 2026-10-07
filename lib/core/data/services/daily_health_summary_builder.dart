import 'package:intl/intl.dart';

import '../../../features/activity/data/models/activity_model.dart';
import '../../../features/logs/data/models/water_intake_log.dart';
import '../../../features/medication/data/models/medication_model.dart';
import '../../../features/nutrition/data/models/food_model.dart';
import '../../../features/workout/data/models/workout_log_model.dart';
import 'user_hive_scope.dart';

/// Builds structured local log summaries for AI prompts and the insights UI.
class DailyHealthSummaryBuilder {
  DailyHealthSummaryBuilder._();

  static final DailyHealthSummaryBuilder instance = DailyHealthSummaryBuilder._();

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Meal adherence: days in the last 7 with at least one food log / 7.
  static double mealAdherenceLast7Days() {
    if (!UserHiveScope.isActive) return 0;
    final foods = UserHive.box<FoodLog>('food_logs').values.toList();
    final days = List.generate(7, (i) => _dayStart(DateTime.now().subtract(Duration(days: 6 - i))));
    var logged = 0;
    for (final day in days) {
      if (foods.any((f) => _isSameDay(f.timestamp, day))) logged++;
    }
    return logged / 7;
  }

  /// Exercise adherence: days in the last 7 with workout or activity / 7.
  static double exerciseAdherenceLast7Days() {
    if (!UserHiveScope.isActive) return 0;
    final workouts = UserHive.box<WorkoutLog>('workout_logs').values.toList();
    final activities = UserHive.box<ActivityLog>('activity_logs').values.toList();
    final days = List.generate(7, (i) => _dayStart(DateTime.now().subtract(Duration(days: 6 - i))));
    var logged = 0;
    for (final day in days) {
      final hasWorkout = workouts.any((w) => _isSameDay(w.timestamp, day));
      final hasActivity = activities.any((a) => _isSameDay(a.timestamp, day));
      if (hasWorkout || hasActivity) logged++;
    }
    return logged / 7;
  }

  /// Fingerprint for today's log activity (counts only — stable for caching).
  String todayLogFingerprint() {
    if (!UserHiveScope.isActive) return '';
    final today = _dayStart(DateTime.now());
    int countOnDay<T>(String box, DateTime Function(T) ts) {
      try {
        return UserHive.box<T>(box).values.where((e) => _isSameDay(ts(e), today)).length;
      } catch (_) {
        return 0;
      }
    }

    double waterGlassesToday() {
      try {
        return UserHive.box<WaterIntakeLog>('water_intake_logs')
            .values
            .where((w) => _isSameDay(w.timestamp, today))
            .fold<double>(0, (s, w) => s + w.amount);
      } catch (_) {
        return 0;
      }
    }

    return [
      DateFormat('yyyy-MM-dd').format(today),
      'food:${countOnDay<FoodLog>('food_logs', (f) => f.timestamp)}',
      'workout:${countOnDay<WorkoutLog>('workout_logs', (w) => w.timestamp)}',
      'activity:${countOnDay<ActivityLog>('activity_logs', (a) => a.timestamp)}',
      'water:${waterGlassesToday().round()}',
      'meds:${UserHive.box<Medication>('medications').length}',
    ].join('|');
  }

  /// Human-readable multi-day snapshot for AI + detail sheet.
  String buildMultiDaySummary({int days = 3}) {
    if (!UserHiveScope.isActive) return 'No local health logs available.';

    final foods = UserHive.box<FoodLog>('food_logs').values.toList();
    final workouts = UserHive.box<WorkoutLog>('workout_logs').values.toList();
    final activities = UserHive.box<ActivityLog>('activity_logs').values.toList();
    final water = UserHive.box<WaterIntakeLog>('water_intake_logs').values.toList();
    final meds = UserHive.box<Medication>('medications').values.toList();
    final fmt = DateFormat('EEE, MMM d');

    final buffer = StringBuffer('LOCAL DEVICE LOG SNAPSHOT (ground truth):\n');

    for (var i = days - 1; i >= 0; i--) {
      final day = _dayStart(DateTime.now().subtract(Duration(days: i)));
      final dayFoods = foods.where((f) => _isSameDay(f.timestamp, day)).toList();
      final dayWorkouts = workouts.where((w) => _isSameDay(w.timestamp, day)).toList();
      final dayActivities = activities.where((a) => _isSameDay(a.timestamp, day)).toList();
      final dayWater = water.where((w) => _isSameDay(w.timestamp, day)).toList();

      final foodCals = dayFoods.fold<double>(0, (s, f) => s + (f.calories ?? 0));
      final burn = dayWorkouts.fold<double>(0, (s, w) => s + w.caloriesBurned) +
          dayActivities.fold<double>(0, (s, a) => s + (a.caloriesBurned ?? 0));
      final activityMins =
          dayActivities.fold<int>(0, (s, a) => s + a.durationMinutes);
      final waterGlasses =
          dayWater.fold<double>(0, (s, w) => s + w.amount);

      buffer.writeln('\n${fmt.format(day)}:');
      buffer.writeln(
        '- Meals: ${dayFoods.length} logged, ${foodCals.round()} kcal consumed',
      );
      buffer.writeln(
        '- Exercise: ${dayWorkouts.length} workout(s), ${burn.round()} kcal burned',
      );
      buffer.writeln('- Activity: $activityMins min logged');
      buffer.writeln('- Hydration: ${waterGlasses.round()} glass(es) of water');
    }

    if (meds.isNotEmpty) {
      buffer.writeln('\nActive medications (${meds.length}):');
      for (final m in meds.take(8)) {
        buffer.writeln('- ${m.name} ${m.dosage} at ${m.time}');
      }
    }

    return buffer.toString().trim();
  }

  /// Structured sections for the full-summary bottom sheet.
  List<({String title, String body})> buildDetailSections({int days = 3}) {
    if (!UserHiveScope.isActive) return [];

    final foods = UserHive.box<FoodLog>('food_logs').values.toList();
    final workouts = UserHive.box<WorkoutLog>('workout_logs').values.toList();
    final activities = UserHive.box<ActivityLog>('activity_logs').values.toList();
    final water = UserHive.box<WaterIntakeLog>('water_intake_logs').values.toList();
    final fmt = DateFormat('EEE, MMM d');
    final sections = <({String title, String body})>[];

    final activityLines = <String>[];
    final hydrationLines = <String>[];

    for (var i = days - 1; i >= 0; i--) {
      final day = _dayStart(DateTime.now().subtract(Duration(days: i)));
      final dayWorkouts = workouts.where((w) => _isSameDay(w.timestamp, day)).toList();
      final dayActivities = activities.where((a) => _isSameDay(a.timestamp, day)).toList();
      final dayWater = water.where((w) => _isSameDay(w.timestamp, day)).toList();
      final dayFoods = foods.where((f) => _isSameDay(f.timestamp, day)).toList();

      final burn = dayWorkouts.fold<double>(0, (s, w) => s + w.caloriesBurned) +
          dayActivities.fold<double>(0, (s, a) => s + (a.caloriesBurned ?? 0));
      final activityMins =
          dayActivities.fold<int>(0, (s, a) => s + a.durationMinutes);
      final waterGlasses =
          dayWater.fold<double>(0, (s, w) => s + w.amount);
      final foodCals = dayFoods.fold<double>(0, (s, f) => s + (f.calories ?? 0));

      activityLines.add(
        '${fmt.format(day)}: ${dayWorkouts.length} workout(s), $activityMins min activity, ${burn.round()} kcal burned, ${dayFoods.length} meal(s) (${foodCals.round()} kcal)',
      );
      hydrationLines.add(
        '${fmt.format(day)}: ${waterGlasses.round()} glass(es) (${dayWater.length} log${dayWater.length == 1 ? '' : 's'})',
      );
    }

    sections.add((
      title: 'Activity (last $days days)',
      body: activityLines.join('\n'),
    ));
    sections.add((
      title: 'Hydration (last $days days)',
      body: hydrationLines.join('\n'),
    ));

    return sections;
  }
}
