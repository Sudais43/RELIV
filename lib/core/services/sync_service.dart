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
import '../../features/logs/repositories/prescription_repository.dart';
import '../../features/activity/repositories/activity_repository.dart';
import '../../features/exercise/repositories/exercise_log_repository.dart';
import '../../features/profile/repositories/profile_repository.dart';
import '../../features/medication/models/medication_model.dart';
import '../../features/nutrition/models/food_model.dart';
import '../../features/logs/models/water_intake_log.dart';
import '../../features/workout/models/workout_log_model.dart';
import '../../features/activity/models/activity_model.dart';
import '../../features/exercise/models/exercise_log_model.dart';
import '../../features/profile/models/user_profile_model.dart';
import '../../features/logs/models/prescription_record_model.dart';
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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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

  Future<void> syncNow() async {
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
    } finally {
      _isSyncing = false;
    }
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
    if (remoteLogs.isNotEmpty) {
      await _activityRepository.saveAllActivityLogsLocally(remoteLogs);
    }
  }

  Future<void> fetchAndSaveExerciseLogs(String userId) async {
    final remoteLogs =
        await _exerciseLogRepository.fetchAllLogsFromFirebase(userId);
    if (remoteLogs.isNotEmpty) {
      await _exerciseLogRepository.saveAllLogsLocally(remoteLogs);
    }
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
