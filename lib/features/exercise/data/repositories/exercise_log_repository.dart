import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/exercise_log_model.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class ExerciseLogRepository {
  static const String collectionName = 'exercise_logs';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<ExerciseLog> get _logBox => UserHive.box<ExerciseLog>(collectionName);

  List<ExerciseLog> getAllLogs() {
    return _logBox.values.toList();
  }

  Future<void> saveLogLocally(ExerciseLog log) async {
    await _logBox.put(log.id, log);
  }

  Future<void> syncLog(ExerciseLog log, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection(collectionName)
          .doc(log.id)
          .set(log.toMap());

      log.isSynced = true;
      await log.save();
    } catch (e) {
      debugPrint('Exercise sync failed: $e');
    }
  }

  Future<void> deleteLogFromSync(String logId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection(collectionName)
          .doc(logId)
          .delete();
    } catch (e) {
      debugPrint('Failed to delete exercise log from Firestore: $e');
    }
  }

  Future<List<ExerciseLog>> fetchAllLogsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection(collectionName)
          .get();

      return snapshot.docs
          .map((doc) => ExerciseLog.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Failed to fetch exercise logs: $e');
      return [];
    }
  }

  Future<void> saveAllLogsLocally(
    List<ExerciseLog> logs, {
    bool fromRemote = false,
  }) async {
    for (final log in logs) {
      if (fromRemote) {
        log.isSynced = true;
        await _logBox.put(log.id, log);
        continue;
      }
      if (_logBox.containsKey(log.id)) {
        continue;
      }
      await _logBox.put(log.id, log);
    }
  }
}