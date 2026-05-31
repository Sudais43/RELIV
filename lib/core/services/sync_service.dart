import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/logs/repositories/meds_repository.dart';
import '../../features/logs/repositories/nutrition_repository.dart';
import '../../features/logs/repositories/water_intake_repository.dart';
import '../../features/logs/repositories/workout_repository.dart';
import '../../features/activity/repositories/activity_repository.dart';
import '../../features/exercise/repositories/exercise_log_repository.dart';
import '../../features/medication/models/medication_model.dart';
import '../../features/nutrition/models/food_model.dart';
import '../../features/logs/models/water_intake_log.dart';
import '../../features/workout/models/workout_log_model.dart';
import '../../features/activity/models/activity_model.dart';
import '../../features/exercise/models/exercise_log_model.dart';
import '../../features/profile/models/user_profile_model.dart';

class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  static const Duration defaultInterval = Duration(minutes: 5);

  final NutritionRepository _nutritionRepository = NutritionRepository();
  final WorkoutRepository _workoutRepository = WorkoutRepository();
  final MedsRepository _medsRepository = MedsRepository();
  final WaterIntakeRepository _waterIntakeRepository = WaterIntakeRepository();
  final ActivityRepository _activityRepository = ActivityRepository();
  final ExerciseLogRepository _exerciseLogRepository = ExerciseLogRepository();

  Timer? _timer;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isSyncing = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _retryCount = 0;

  void start({Duration interval = defaultInterval}) {
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) {
      if (user != null) {
        unawaited(syncNow());
      }
    });

    // Periodic polling as a fallback
    _timer ??= Timer.periodic(interval, (_) {
      unawaited(syncNow());
    });

    // Listen for network connectivity changes and trigger an immediate sync when online
    _connectivitySubscription ??= Connectivity().onConnectivityChanged.listen((
      result,
    ) {
      if (result != ConnectivityResult.none) {
        unawaited(syncNow());
      }
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _authSubscription?.cancel();
    _authSubscription = null;
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  Future<void> syncNow() async {
    if (_isSyncing) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    _isSyncing = true;
    try {
      await _syncFoodLogs(user.uid);
      await _syncWorkoutLogs(user.uid);
      await _syncMedications(user.uid);
      await _syncWaterIntakeLogs(user.uid);
      await _syncActivityLogs(user.uid);
      await _syncExerciseLogs(user.uid);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> fetchAndSaveActivityLogs(String userId) async {
    final remoteLogs = await _activityRepository.fetchAllActivityLogsFromFirebase(userId);
    if (remoteLogs.isNotEmpty) {
      await _activityRepository.saveAllActivityLogsLocally(remoteLogs);
    }
  }

  Future<void> fetchAndSaveExerciseLogs(String userId) async {
    final remoteLogs = await _exerciseLogRepository.fetchAllLogsFromFirebase(userId);
    if (remoteLogs.isNotEmpty) {
      await _exerciseLogRepository.saveAllLogsLocally(remoteLogs);
    }
  }

  Future<void> _performBatchSync(String userId) async {
    try {
      final batch = _firestore.batch();

      // 1) Profile
      final profileBox = Hive.box('user_profile');
      final UserProfile? profile = profileBox.get('current_user');
      if (profile != null && profile.isSynced == false) {
        final docRef = _firestore.collection('users').doc(userId);
        batch.set(docRef, profile.toMap(), SetOptions(merge: true));
      }

      // 2) Food logs
      final foodBox = Hive.box('food_logs');
      final pendingFood = foodBox.values
          .where((e) => (e as dynamic).isSynced == false)
          .toList(growable: false);
      for (final f in pendingFood) {
        final map = (f as dynamic).toMap();
        final docRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('food_logs')
            .doc(map['id']);
        batch.set(docRef, map, SetOptions(merge: true));
      }

      // 3) Workout logs
      final workoutBox = Hive.box('workout_logs');
      final pendingWorkout = workoutBox.values
          .where((e) => (e as dynamic).isSynced == false)
          .toList(growable: false);
      for (final w in pendingWorkout) {
        final map = (w as dynamic).toMap();
        final docRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('workout_logs')
            .doc(map['id']);
        batch.set(docRef, map, SetOptions(merge: true));
      }

      // 4) Medications
      final medsBox = Hive.box('medications');
      final pendingMeds = medsBox.values
          .where((e) => (e as dynamic).isSynced == false)
          .toList(growable: false);
      for (final m in pendingMeds) {
        final map = (m as dynamic).toMap();
        final docRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('medications')
            .doc(map['id']);
        batch.set(docRef, map, SetOptions(merge: true));
      }

      // If nothing to do, return early
      if (profile == null &&
          pendingFood.isEmpty &&
          pendingWorkout.isEmpty &&
          pendingMeds.isEmpty) {
        return;
      }

      // Commit the batch
      await batch.commit();

      // Mark all as synced locally on success
      if (profile != null && profile.isSynced == false) {
        profile.isSynced = true;
        await profile.save();
      }

      for (final f in pendingFood) {
        (f as dynamic).isSynced = true;
        await (f as dynamic).save();
      }

      for (final w in pendingWorkout) {
        (w as dynamic).isSynced = true;
        await (w as dynamic).save();
      }

      for (final m in pendingMeds) {
        (m as dynamic).isSynced = true;
        await (m as dynamic).save();
      }
    } catch (e) {
      debugPrint('Batch sync failed: $e');
      // Simple retry/backoff: schedule a retry after a delay that grows with _retryCount
      _retryCount = (_retryCount + 1).clamp(0, 6);
      final retryDelay = Duration(seconds: (5 * (_retryCount)).clamp(5, 300));
      Timer(retryDelay, () {
        unawaited(syncNow());
      });
    }
  }

  Future<void> _syncFoodLogs(String userId) async {
    final box = Hive.box<FoodLog>('food_logs');
    final pending = box.values
        .where((log) => !log.isSynced)
        .toList(growable: false);
    for (final log in pending) {
      await _nutritionRepository.syncFoodLog(log, userId);
    }
  }

  Future<void> _syncWorkoutLogs(String userId) async {
    final box = Hive.box<WorkoutLog>('workout_logs');
    final pending = box.values
        .where((log) => !log.isSynced)
        .toList(growable: false);
    for (final log in pending) {
      await _workoutRepository.syncWorkoutLog(log, userId);
    }
  }

  Future<void> _syncMedications(String userId) async {
    final box = Hive.box<Medication>('medications');
    final pending = box.values
        .where((med) => !med.isSynced)
        .toList(growable: false);
    for (final med in pending) {
      await _medsRepository.syncMedication(med, userId);
    }
  }

  Future<void> _syncWaterIntakeLogs(String userId) async {
    final box = Hive.box<WaterIntakeLog>('water_intake_logs');
    final pending = box.values
        .where((log) => !log.isSynced)
        .toList(growable: false);
    for (final log in pending) {
      await _waterIntakeRepository.syncLog(log, userId);
    }
  }

  Future<void> _syncActivityLogs(String userId) async {
    final box = Hive.box<ActivityLog>('activity_logs');
    final pending = box.values
        .where((log) => !log.isSynced)
        .toList(growable: false);
    for (final log in pending) {
      await _activityRepository.syncActivityLog(log, userId);
    }
  }

  Future<void> _syncExerciseLogs(String userId) async {
    final box = Hive.box<ExerciseLog>('exercise_logs');
    final pending = box.values
        .where((log) => !log.isSynced)
        .toList(growable: false);
    for (final log in pending) {
      await _exerciseLogRepository.syncLog(log, userId);
    }
  }
}
