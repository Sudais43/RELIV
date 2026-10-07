import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../features/activity/data/models/activity_model.dart';
import '../../../features/exercise/data/models/exercise_log_model.dart';
import '../../../features/logs/data/models/medication.dart' as medication_log;
import '../../../features/logs/data/models/water_intake_log.dart';
import '../../../features/medication/data/models/medication_model.dart';
import '../../../features/nutrition/data/models/food_model.dart';
import '../../../features/nutrition/data/models/meal_plan_model.dart';
import '../../../features/profile/data/models/user_profile_model.dart';
import '../../../features/workout/data/models/workout_log_model.dart';
import '../../../features/workout/data/models/workout_model.dart';
import '../../../features/logs/data/models/prescription_record_model.dart';
import '../../../features/analytics/data/models/cached_insights_model.dart';

/// Per-user Hive isolation: each Firebase UID gets its own set of boxes so
/// multiple accounts can share one device without leaking offline data.
class UserHiveScope {
  UserHiveScope._();

  static String? _currentUid;
  static bool _isDeactivating = false;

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

  static String scopedBoxName(String baseName, [String? uid]) {
    final resolvedUid = uid ?? _currentUid;
    if (resolvedUid == null || resolvedUid.isEmpty) return baseName;
    return '${baseName}_$resolvedUid';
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
    if (_currentUid == uid && _allBoxesOpen(uid)) return;

    if (_currentUid != null) {
      await deactivateUser();
    }

    _currentUid = uid;
    await _openUserBoxes(uid);
    debugPrint('UserHiveScope: activated for uid=$uid');
  }

  static bool _allBoxesOpen(String uid) {
    return userDataBoxNames.every(
      (base) => Hive.isBoxOpen(scopedBoxName(base, uid)),
    );
  }

  static Future<void> deactivateUser() async {
    final uid = _currentUid;
    if (uid == null) return;
    if (_isDeactivating) return;

    _isDeactivating = true;
    try {
      await _closeUserBoxes(uid);
      _currentUid = null;
      debugPrint('UserHiveScope: deactivated uid=$uid');
    } catch (e, st) {
      debugPrint('UserHiveScope: deactivate error: $e\n$st');
      _currentUid = null;
      rethrow;
    } finally {
      _isDeactivating = false;
    }
  }

  static Future<void> _openUserBoxes(String uid) async {
    await Future.wait([
      Hive.openBox<UserProfile>(scopedBoxName('user_profile', uid)),
      Hive.openBox<Medication>(scopedBoxName('medications', uid)),
      Hive.openBox<medication_log.Medication>(
        scopedBoxName('medication_logs', uid),
      ),
      Hive.openBox<WaterIntakeLog>(scopedBoxName('water_intake_logs', uid)),
      Hive.openBox<FoodLog>(scopedBoxName('food_logs', uid)),
      Hive.openBox<ActivityLog>(scopedBoxName('activity_logs', uid)),
      Hive.openBox<WorkoutPlan>(scopedBoxName('workout_plans', uid)),
      Hive.openBox<MealPlan>(scopedBoxName('meal_plans', uid)),
      Hive.openBox<WorkoutLog>(scopedBoxName('workout_logs', uid)),
      Hive.openBox<ExerciseLog>(scopedBoxName('exercise_logs', uid)),
      Hive.openBox<dynamic>(scopedBoxName('chat_history', uid)),
      Hive.openBox<CachedInsights>(scopedBoxName('insights_cache', uid)),
      Hive.openBox<PrescriptionRecord>(
        scopedBoxName('prescription_records', uid),
      ),
    ]);
  }

  /// Closes each box using the same type it was opened with (required by Hive).
  static Future<void> _closeUserBoxes(String uid) async {
    Future<void> close<T>(String baseName) async {
      final name = scopedBoxName(baseName, uid);
      if (!Hive.isBoxOpen(name)) return;
      await Hive.box<T>(name).close();
    }

    await close<UserProfile>('user_profile');
    await close<Medication>('medications');
    await close<medication_log.Medication>('medication_logs');
    await close<WaterIntakeLog>('water_intake_logs');
    await close<FoodLog>('food_logs');
    await close<ActivityLog>('activity_logs');
    await close<WorkoutPlan>('workout_plans');
    await close<MealPlan>('meal_plans');
    await close<WorkoutLog>('workout_logs');
    await close<ExerciseLog>('exercise_logs');
    await close<dynamic>('chat_history');
    await close<CachedInsights>('insights_cache');
    await close<PrescriptionRecord>('prescription_records');
  }

  /// Clears in-memory view only — persisted per-user boxes remain on disk.
  static Future<void> logout() async {
    await deactivateUser();
  }

  static Future<void> clearCurrentUserData() async {
    final uid = _currentUid;
    if (uid == null) return;

    Future<void> clear<T>(String baseName) async {
      final name = scopedBoxName(baseName, uid);
      if (!Hive.isBoxOpen(name)) return;
      await Hive.box<T>(name).clear();
    }

    await clear<UserProfile>('user_profile');
    await clear<Medication>('medications');
    await clear<medication_log.Medication>('medication_logs');
    await clear<WaterIntakeLog>('water_intake_logs');
    await clear<FoodLog>('food_logs');
    await clear<ActivityLog>('activity_logs');
    await clear<WorkoutPlan>('workout_plans');
    await clear<MealPlan>('meal_plans');
    await clear<WorkoutLog>('workout_logs');
    await clear<ExerciseLog>('exercise_logs');
    await clear<dynamic>('chat_history');
    await clear<CachedInsights>('insights_cache');
    await clear<PrescriptionRecord>('prescription_records');
  }
}

/// Shorthand for user-scoped Hive access.
class UserHive {
  static Box<T> box<T>(String baseName) => UserHiveScope.box<T>(baseName);
}
