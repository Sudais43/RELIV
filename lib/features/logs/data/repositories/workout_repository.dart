import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../workout/data/models/workout_log_model.dart';

import '../../../../core/data/services/user_hive_scope.dart';

class WorkoutRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<WorkoutLog> get _workoutLogBox =>
      UserHive.box<WorkoutLog>('workout_logs');

  List<WorkoutLog> getAllWorkoutLogs() {
    return _workoutLogBox.values.toList();
  }

  Future<void> saveWorkoutLogLocally(WorkoutLog log) async {
    await _workoutLogBox.put(log.id, log);
  }

  Future<void> syncWorkoutLog(WorkoutLog log, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('workout_logs')
          .doc(log.id)
          .set(log.toMap());

      log.isSynced = true;
      await log.save();
    } catch (e) {
      debugPrint("Workout sync failed: $e");
    }
  }

  Future<void> deleteWorkoutLogFromSync(String logId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('workout_logs')
          .doc(logId)
          .delete();
    } catch (e) {
      debugPrint("Failed to delete workout log from firestore: $e");
    }
  }

  Future<List<WorkoutLog>> fetchAllWorkoutLogsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workout_logs')
          .get();

      return snapshot.docs
          .map((doc) => WorkoutLog.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint("Failed to fetch workout logs: $e");
      return [];
    }
  }

  Future<void> saveAllWorkoutLogsLocally(
    List<WorkoutLog> logs, {
    bool fromRemote = false,
  }) async {
    for (var log in logs) {
      if (fromRemote) {
        log.isSynced = true;
        await _workoutLogBox.put(log.id, log);
        continue;
      }
      if (_workoutLogBox.containsKey(log.id)) {
        continue;
      }
      await _workoutLogBox.put(log.id, log);
    }
  }
}
