import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/water_intake_log.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class WaterIntakeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<WaterIntakeLog> get _waterBox =>
      UserHive.box<WaterIntakeLog>('water_intake_logs');

  List<WaterIntakeLog> getAllLogs() {
    return _waterBox.values.toList();
  }

  Future<void> saveLogLocally(WaterIntakeLog log) async {
    await _waterBox.put(log.id, log);
  }

  Future<void> syncLog(WaterIntakeLog log, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('water_intake_logs')
          .doc(log.id)
          .set(log.toMap());

      log.isSynced = true;
      await log.save();
    } catch (e) {
      debugPrint('Water log sync failed: $e');
    }
  }

  Future<List<WaterIntakeLog>> fetchAllLogsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('water_intake_logs')
          .get();

      return snapshot.docs
          .map((doc) => WaterIntakeLog.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Failed to fetch water logs: $e');
      return [];
    }
  }

  Future<void> saveAllLogsLocally(
    List<WaterIntakeLog> logs, {
    bool fromRemote = false,
  }) async {
    for (final log in logs) {
      if (fromRemote) {
        log.isSynced = true;
        await _waterBox.put(log.id, log);
        continue;
      }
      if (_waterBox.containsKey(log.id)) {
        continue;
      }
      await _waterBox.put(log.id, log);
    }
  }
}
