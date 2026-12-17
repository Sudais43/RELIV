import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../nutrition/data/models/food_model.dart';

import '../../../../core/data/services/user_hive_scope.dart';

class NutritionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<FoodLog> get _foodBox => UserHive.box<FoodLog>('food_logs');

  List<FoodLog> getAllFoodLogs() {
    return _foodBox.values.toList();
  }

  Future<void> saveFoodLogLocally(FoodLog log) async {
    await _foodBox.put(log.id, log);
  }

  Future<void> syncFoodLog(FoodLog log, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('food_logs')
          .doc(log.id)
          .set(log.toMap());

      log.isSynced = true;
      await log.save();
    } catch (e) {
      debugPrint("Nutrition sync failed: $e");
    }
  }

  Future<void> deleteFoodLogFromSync(String logId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('food_logs')
          .doc(logId)
          .delete();
    } catch (e) {
      debugPrint("Failed to delete food log from firestore: $e");
    }
  }

  Future<List<FoodLog>> fetchAllFoodLogsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('food_logs')
          .get();

      return snapshot.docs
          .map((doc) => FoodLog.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint("Failed to fetch food logs: $e");
      return [];
    }
  }

  Future<void> saveAllFoodLogsLocally(
    List<FoodLog> logs, {
    bool fromRemote = false,
  }) async {
    for (var log in logs) {
      if (fromRemote) {
        log.isSynced = true;
        await _foodBox.put(log.id, log);
        continue;
      }
      if (_foodBox.containsKey(log.id)) {
        continue;
      }
      await _foodBox.put(log.id, log);
    }
  }
}
