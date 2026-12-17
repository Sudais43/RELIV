import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/activity_model.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class ActivityRepository {
  static const String collectionName = 'activity_logs';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<ActivityLog> get _activityBox =>
      UserHive.box<ActivityLog>(collectionName);

  List<ActivityLog> getAllActivityLogs() {
    return _activityBox.values.toList();
  }

  Future<void> saveActivityLogLocally(ActivityLog log) async {
    await _activityBox.put(log.id, log);
  }

  Future<void> syncActivityLog(ActivityLog log, String userId) async {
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
      debugPrint('Activity sync failed: $e');
    }
  }

  Future<void> deleteActivityLogFromSync(String logId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection(collectionName)
          .doc(logId)
          .delete();
    } catch (e) {
      debugPrint('Failed to delete activity log from Firestore: $e');
    }
  }

  Future<List<ActivityLog>> fetchAllActivityLogsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection(collectionName)
          .get();

      return snapshot.docs
          .map((doc) => ActivityLog.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Failed to fetch activity logs: $e');
      return [];
    }
  }

  Future<void> saveAllActivityLogsLocally(
    List<ActivityLog> logs, {
    bool fromRemote = false,
  }) async {
    for (final log in logs) {
      if (fromRemote) {
        log.isSynced = true;
        await _activityBox.put(log.id, log);
        continue;
      }
      if (_activityBox.containsKey(log.id)) {
        continue;
      }
      await _activityBox.put(log.id, log);
    }
  }
}