import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../features/logs/data/repositories/meds_repository.dart';
import '../../../features/logs/data/repositories/nutrition_repository.dart';
import '../../../features/logs/data/repositories/water_intake_repository.dart';
import '../../../features/logs/data/repositories/workout_repository.dart';
import '../../../features/logs/data/repositories/prescription_repository.dart';
import '../../../features/activity/data/repositories/activity_repository.dart';
import '../../../features/exercise/data/repositories/exercise_log_repository.dart';
import '../../../features/profile/data/repositories/profile_repository.dart';
import '../../../features/medication/data/models/medication_model.dart';
import '../../../features/nutrition/data/models/food_model.dart';
import '../../../features/logs/data/models/water_intake_log.dart';
import '../../../features/workout/data/models/workout_log_model.dart';
import '../../../features/activity/data/models/activity_model.dart';
import '../../../features/exercise/data/models/exercise_log_model.dart';
import '../../../features/logs/data/models/prescription_record_model.dart';
import 'insights_service.dart';
import 'user_hive_scope.dart';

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
  final ProfileRepository _profileRepository = ProfileRepository();
  final PrescriptionRepository _prescriptionRepository = PrescriptionRepository();

  Timer? _timer;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  bool _isSyncing = false;
  bool _isPulling = false;

  void start({Duration interval = defaultInterval}) {
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) {
      if (user != null && UserHiveScope.isActive) {
        unawaited(syncNow());
      }
    });

    _timer ??= Timer.periodic(interval, (_) {
      unawaited(syncNow());
    });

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

  /// Downloads all user collections from Firestore into Hive (new device / login).
  Future<void> pullAllFromFirebase(String userId) async {
    if (_isPulling || !UserHiveScope.isActive) return;
    _isPulling = true;
    try {
      final remoteProfile =
          await _profileRepository.fetchProfileFromFirebase(userId);
      if (remoteProfile != null) {
        final email = FirebaseAuth.instance.currentUser?.email;
        final profile = remoteProfile.copyWith(
          email: email,
          isSynced: true,
        );
        await _profileRepository.saveProfileFromRemote(profile);
      }

      final results = await Future.wait([
        _nutritionRepository.fetchAllFoodLogsFromFirebase(userId),
        _workoutRepository.fetchAllWorkoutLogsFromFirebase(userId),
        _medsRepository.fetchAllMedsFromFirebase(userId),
        _waterIntakeRepository.fetchAllLogsFromFirebase(userId),
        _activityRepository.fetchAllActivityLogsFromFirebase(userId),
        _exerciseLogRepository.fetchAllLogsFromFirebase(userId),
        _prescriptionRepository.fetchFromFirebase(userId),
      ]);

      await Future.wait([
        _nutritionRepository.saveAllFoodLogsLocally(
          results[0] as List<FoodLog>,
          fromRemote: true,
        ),
        _workoutRepository.saveAllWorkoutLogsLocally(
          results[1] as List<WorkoutLog>,
          fromRemote: true,
        ),
        _medsRepository.saveAllMedsLocally(
          results[2] as List<Medication>,
          fromRemote: true,
        ),
        _waterIntakeRepository.saveAllLogsLocally(
          results[3] as List<WaterIntakeLog>,
          fromRemote: true,
        ),
        _activityRepository.saveAllActivityLogsLocally(
          results[4] as List<ActivityLog>,
          fromRemote: true,
        ),
        _exerciseLogRepository.saveAllLogsLocally(
          results[5] as List<ExerciseLog>,
          fromRemote: true,
        ),
        _prescriptionRepository.saveAllLocally(
          results[6] as List<PrescriptionRecord>,
          fromRemote: true,
        ),
      ]);

      debugPrint('SyncService: pulled remote data for uid=$userId');
      InsightsService.instance.scheduleRefreshAfterSync();
    } catch (e) {
      debugPrint('SyncService: pullAllFromFirebase failed: $e');
      rethrow;
    } finally {
      _isPulling = false;
    }
  }

  Future<void> syncNow({bool triggerInsights = true}) async {
    if (_isSyncing || !UserHiveScope.isActive) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    _isSyncing = true;
    try {
      await _syncProfile(user.uid);
      await _syncFoodLogs(user.uid);
      await _syncWorkoutLogs(user.uid);
      await _syncMedications(user.uid);
      await _syncWaterIntakeLogs(user.uid);
      await _syncActivityLogs(user.uid);
      await _syncExerciseLogs(user.uid);
      await _syncPrescriptionRecords(user.uid);

      if (triggerInsights) {
        InsightsService.instance.scheduleRefreshAfterSync();
      }
    } finally {
      _isSyncing = false;
    }
  }

  /// Push pending Firestore changes before logout (no AI insights).
  Future<void> syncPendingForLogout() async {
    var waitedMs = 0;
    while (_isSyncing && waitedMs < 8000) {
      await Future.delayed(const Duration(milliseconds: 200));
      waitedMs += 200;
    }

    await syncNow(triggerInsights: false).timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        debugPrint('SyncService: logout sync timed out');
      },
    );
  }

  bool hasPendingFirestoreSync() {
    if (!UserHiveScope.isActive) return false;

    for (final boxName in UserHiveScope.firestoreSyncedBoxNames) {
      try {
        final box = UserHive.box(boxName);
        final hasUnsynced = box.values.any((e) {
          try {
            return (e as dynamic).isSynced == false;
          } catch (_) {
            return false;
          }
        });
        if (hasUnsynced) return true;
      } catch (e) {
        debugPrint('SyncService: pending check failed for $boxName: $e');
      }
    }
    return false;
  }

  Future<void> _syncProfile(String userId) async {
    final profile = _profileRepository.getProfile();
    if (profile != null && !profile.isSynced) {
      await _profileRepository.syncProfile(profile, userId);
    }
  }

  Future<void> fetchAndSaveActivityLogs(String userId) async {
    final remoteLogs =
        await _activityRepository.fetchAllActivityLogsFromFirebase(userId);
    await _activityRepository.saveAllActivityLogsLocally(
      remoteLogs,
      fromRemote: true,
    );
  }

  Future<void> fetchAndSaveExerciseLogs(String userId) async {
    final remoteLogs =
        await _exerciseLogRepository.fetchAllLogsFromFirebase(userId);
    await _exerciseLogRepository.saveAllLogsLocally(
      remoteLogs,
      fromRemote: true,
    );
  }

  Future<void> _syncFoodLogs(String userId) async {
    final box = UserHive.box<FoodLog>('food_logs');
    final pending =
        box.values.where((log) => !log.isSynced).toList(growable: false);
    for (final log in pending) {
      await _nutritionRepository.syncFoodLog(log, userId);
    }
  }

  Future<void> _syncWorkoutLogs(String userId) async {
    final box = UserHive.box<WorkoutLog>('workout_logs');
    final pending =
        box.values.where((log) => !log.isSynced).toList(growable: false);
    for (final log in pending) {
      await _workoutRepository.syncWorkoutLog(log, userId);
    }
  }

  Future<void> _syncMedications(String userId) async {
    final box = UserHive.box<Medication>('medications');
    final pending =
        box.values.where((med) => !med.isSynced).toList(growable: false);
    for (final med in pending) {
      await _medsRepository.syncMedication(med, userId);
    }
  }

  Future<void> _syncWaterIntakeLogs(String userId) async {
    final box = UserHive.box<WaterIntakeLog>('water_intake_logs');
    final pending =
        box.values.where((log) => !log.isSynced).toList(growable: false);
    for (final log in pending) {
      await _waterIntakeRepository.syncLog(log, userId);
    }
  }

  Future<void> _syncActivityLogs(String userId) async {
    final box = UserHive.box<ActivityLog>('activity_logs');
    final pending =
        box.values.where((log) => !log.isSynced).toList(growable: false);
    for (final log in pending) {
      await _activityRepository.syncActivityLog(log, userId);
    }
  }

  Future<void> _syncExerciseLogs(String userId) async {
    final box = UserHive.box<ExerciseLog>('exercise_logs');
    final pending =
        box.values.where((log) => !log.isSynced).toList(growable: false);
    for (final log in pending) {
      await _exerciseLogRepository.syncLog(log, userId);
    }
  }

  Future<void> _syncPrescriptionRecords(String userId) async {
    final box = UserHive.box<PrescriptionRecord>('prescription_records');
    final pending =
        box.values.where((r) => !r.isSynced).toList(growable: false);
    for (final record in pending) {
      await _prescriptionRepository.sync(record, userId);
    }
  }
}
