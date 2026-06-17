import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/activity/models/activity_model.dart';
import '../../features/exercise/models/exercise_log_model.dart';
import '../../features/logs/models/medication.dart' as medication_log;
import '../../features/logs/models/water_intake_log.dart';
import '../../features/medication/models/medication_model.dart';
import '../../features/nutrition/models/food_model.dart';
import '../../features/nutrition/models/meal_plan_model.dart';
import '../../features/profile/models/user_profile_model.dart';
import '../../features/workout/models/workout_log_model.dart';
import '../../features/workout/models/workout_model.dart';
import '../../features/logs/models/prescription_record_model.dart';
import '../../features/analytics/models/cached_insights_model.dart';

/// Per-user Hive isolation: each Firebase UID gets its own set of boxes so
/// multiple accounts can share one device without leaking offline data.
class UserHiveScope {
  UserHiveScope._();

  static String? _currentUid;

  static String? get currentUid => _currentUid;

  static const List<String> userDataBoxNames = [
    'user_profile',
    'medications',
    'medication_logs',
    'water_intake_logs',
    'food_logs',
    'activity_logs',
    'workout_plans',
    'meal_plans',
    'workout_logs',
    'exercise_logs',
    'chat_history',
    'insights_cache',
    'prescription_records',
  ];

  /// Hive boxes whose items are pushed to Firestore via [SyncService].
  static const List<String> firestoreSyncedBoxNames = [
    'user_profile',
    'medications',
    'water_intake_logs',
    'food_logs',
    'activity_logs',
    'workout_logs',
    'exercise_logs',
    'prescription_records',
  ];

  static String scopedBoxName(String baseName) {
    final uid = _currentUid;
    if (uid == null || uid.isEmpty) return baseName;
    return '${baseName}_$uid';
  }

  static bool get isActive => _currentUid != null;

  static Box<T> box<T>(String baseName) {
    final name = scopedBoxName(baseName);
    if (!Hive.isBoxOpen(name)) {
      throw StateError(
        'Hive box "$name" is not open. Call UserHiveScope.activateUser(uid) after sign-in.',
      );
    }
    return Hive.box<T>(name);
  }

  static Future<void> activateUser(String uid) async {
    if (_currentUid == uid) return;

    if (_currentUid != null) {
      await deactivateUser();
    }

    _currentUid = uid;
    await _openUserBoxes(uid);
    debugPrint('UserHiveScope: activated for uid=$uid');
  }

  static Future<void> deactivateUser() async {
    for (final baseName in userDataBoxNames) {
      final name = scopedBoxName(baseName);
      if (Hive.isBoxOpen(name)) {
        await Hive.box(name).close();
      }
    }
    _currentUid = null;
    debugPrint('UserHiveScope: deactivated');
  }

  static Future<void> _openUserBoxes(String uid) async {
    await Future.wait([
      Hive.openBox<UserProfile>(scopedBoxName('user_profile')),
      Hive.openBox<Medication>(scopedBoxName('medications')),
      Hive.openBox<medication_log.Medication>(scopedBoxName('medication_logs')),
      Hive.openBox<WaterIntakeLog>(scopedBoxName('water_intake_logs')),
      Hive.openBox<FoodLog>(scopedBoxName('food_logs')),
      Hive.openBox<ActivityLog>(scopedBoxName('activity_logs')),
      Hive.openBox<WorkoutPlan>(scopedBoxName('workout_plans')),
      Hive.openBox<MealPlan>(scopedBoxName('meal_plans')),
      Hive.openBox<WorkoutLog>(scopedBoxName('workout_logs')),
      Hive.openBox<ExerciseLog>(scopedBoxName('exercise_logs')),
      Hive.openBox(scopedBoxName('chat_history')),
      Hive.openBox<CachedInsights>(scopedBoxName('insights_cache')),
      Hive.openBox<PrescriptionRecord>(scopedBoxName('prescription_records')),
    ]);
  }

  /// Clears in-memory view only — persisted per-user boxes remain on disk.
  static Future<void> logout() async {
    await deactivateUser();
  }

  static Future<void> clearCurrentUserData() async {
    for (final baseName in userDataBoxNames) {
      final name = scopedBoxName(baseName);
      if (Hive.isBoxOpen(name)) {
        await Hive.box(name).clear();
      }
    }
  }
}

/// Shorthand for user-scoped Hive access.
class UserHive {
  static Box<T> box<T>(String baseName) => UserHiveScope.box<T>(baseName);
}
