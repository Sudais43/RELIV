import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../workout/data/models/workout_log_model.dart';
import '../../data/repositories/workout_repository.dart';
import '../../../../core/data/services/sync_service.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class WorkoutProvider extends ChangeNotifier {
  final WorkoutRepository _repository;
  List<WorkoutLog> _workoutLogs = [];

  WorkoutProvider({WorkoutRepository? repository})
    : _repository = repository ?? WorkoutRepository();

  List<WorkoutLog> get workoutLogs => _workoutLogs;

  void reloadForCurrentUser() {
    loadWorkoutLogs();
    syncPendingLogs();
  }

  void loadWorkoutLogs() {
    if (!UserHiveScope.isActive) {
      _workoutLogs = [];
      notifyListeners();
      return;
    }
    _workoutLogs = _repository.getAllWorkoutLogs();
    // Sort by timestamp descending
    _workoutLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    notifyListeners();
  }

  Future<void> syncPendingLogs() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final unsynced = _workoutLogs.where((log) => !log.isSynced).toList();
    for (var log in unsynced) {
      await _repository.syncWorkoutLog(log, user.uid);
    }
    if (unsynced.isNotEmpty) {
      loadWorkoutLogs();
    }
  }

  Future<void> fetchAndSaveWorkoutLogs() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final remoteLogs = await _repository.fetchAllWorkoutLogsFromFirebase(user.uid);
    await _repository.saveAllWorkoutLogsLocally(remoteLogs, fromRemote: true);
    loadWorkoutLogs();
  }

  Future<void> addWorkoutLog(WorkoutLog log) async {
    await _repository.saveWorkoutLogLocally(log);
    loadWorkoutLogs();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      unawaited(SyncService.instance.syncNow());
    }
  }

  Future<void> deleteWorkoutLog(WorkoutLog log) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.deleteWorkoutLogFromSync(log.id, user.uid);
    }
    await log.delete();
    loadWorkoutLogs();
  }
}
