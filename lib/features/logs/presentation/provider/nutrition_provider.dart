import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../nutrition/data/models/food_model.dart';
import '../../data/repositories/nutrition_repository.dart';
import '../../../../core/data/services/sync_service.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class NutritionProvider extends ChangeNotifier {
  final NutritionRepository _repository;
  List<FoodLog> _foodLogs = [];

  NutritionProvider({NutritionRepository? repository})
    : _repository = repository ?? NutritionRepository();

  List<FoodLog> get foodLogs => _foodLogs;

  void reloadForCurrentUser() {
    loadFoodLogs();
    syncPendingLogs();
  }

  void loadFoodLogs() {
    if (!UserHiveScope.isActive) {
      _foodLogs = [];
      notifyListeners();
      return;
    }
    _foodLogs = _repository.getAllFoodLogs();
    // Sort by timestamp descending
    _foodLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    notifyListeners();
  }

  Future<void> syncPendingLogs() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final unsynced = _foodLogs.where((log) => !log.isSynced).toList();
    for (var log in unsynced) {
      await _repository.syncFoodLog(log, user.uid);
    }
    if (unsynced.isNotEmpty) {
      loadFoodLogs();
    }
  }

  Future<void> fetchAndSaveFoodLogs() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final remoteLogs = await _repository.fetchAllFoodLogsFromFirebase(user.uid);
    await _repository.saveAllFoodLogsLocally(remoteLogs, fromRemote: true);
    loadFoodLogs();
  }

  Future<void> addFoodLog(FoodLog log) async {
    await _repository.saveFoodLogLocally(log);
    loadFoodLogs();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      unawaited(SyncService.instance.syncNow());
    }
  }

  Future<void> deleteFoodLog(FoodLog log) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.deleteFoodLogFromSync(log.id, user.uid);
    }
    await log.delete();
    loadFoodLogs();
  }

  Future<void> toggleCompletion(FoodLog log) async {
    log.isCompleted = !log.isCompleted;
    log.isSynced = false; // Mark for re-sync
    await log.save();
    
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.syncFoodLog(log, user.uid);
    }
    notifyListeners();
  }
}
