import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/logs/repositories/meds_repository.dart';
import '../../features/logs/repositories/nutrition_repository.dart';
import '../../features/logs/repositories/water_intake_repository.dart';
import '../../features/logs/repositories/workout_repository.dart';
import '../../features/medication/models/medication_model.dart';
import '../../features/nutrition/models/food_model.dart';
import '../../features/logs/models/water_intake_log.dart';
import '../../features/workout/models/workout_log_model.dart';

class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  static const Duration defaultInterval = Duration(minutes: 5);

  final NutritionRepository _nutritionRepository = NutritionRepository();
  final WorkoutRepository _workoutRepository = WorkoutRepository();
  final MedsRepository _medsRepository = MedsRepository();
  final WaterIntakeRepository _waterIntakeRepository = WaterIntakeRepository();

  Timer? _timer;
  StreamSubscription<User?>? _authSubscription;
  bool _isSyncing = false;

  void start({Duration interval = defaultInterval}) {
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) {
      if (user != null) {
        unawaited(syncNow());
      }
    });

    _timer ??= Timer.periodic(interval, (_) {
      unawaited(syncNow());
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _authSubscription?.cancel();
    _authSubscription = null;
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
    } finally {
      _isSyncing = false;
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
}
