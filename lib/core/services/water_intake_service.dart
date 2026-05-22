import 'dart:async';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/logs/models/water_intake_log.dart';
import '../../features/logs/repositories/water_intake_repository.dart';

class WaterIntakeService {
  WaterIntakeService._();

  static const String boxName = 'water_intake_logs';

  static final WaterIntakeRepository _repository = WaterIntakeRepository();

  static Future<void> addGlass({int amount = 1}) async {
    final box = await _openBox();
    final user = FirebaseAuth.instance.currentUser;
    for (var i = 0; i < amount; i++) {
      final log = WaterIntakeLog(timestamp: DateTime.now(), amount: 1);
      await box.put(log.id, log);
      if (user != null) {
        unawaited(_repository.syncLog(log, user.uid));
      }
    }
  }

  static Future<Box<WaterIntakeLog>> _openBox() async {
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(WaterIntakeLogAdapter());
    }

    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<WaterIntakeLog>(boxName);
    }

    try {
      return await Hive.openBox<WaterIntakeLog>(boxName);
    } catch (e) {
      await Hive.initFlutter();
      if (!Hive.isAdapterRegistered(12)) {
        Hive.registerAdapter(WaterIntakeLogAdapter());
      }
      return await Hive.openBox<WaterIntakeLog>(boxName);
    }
  }

  static Future<void> addGlassInBackground({int amount = 1}) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(WaterIntakeLogAdapter());
    }
    final box = await Hive.openBox<WaterIntakeLog>(boxName);
    for (var i = 0; i < amount; i++) {
      final log = WaterIntakeLog(timestamp: DateTime.now(), amount: 1);
      await box.put(log.id, log);
    }
  }

  static List<WaterIntakeLog> getLogsForDate(DateTime date) {
    final box = Hive.box<WaterIntakeLog>(boxName);
    return box.values
        .where((log) => _isSameDay(log.timestamp, date))
        .toList(growable: false);
  }

  static int getCountForDate(DateTime date) {
    return getLogsForDate(date).fold<int>(0, (sum, log) => sum + log.amount);
  }

  static Future<void> syncPending(String userId) async {
    final box = Hive.box<WaterIntakeLog>(boxName);
    final pending = box.values
        .where((log) => !log.isSynced)
        .toList(growable: false);
    for (final log in pending) {
      await _repository.syncLog(log, userId);
    }
  }

  static Future<void> fetchAndSaveFromFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _openBox();
      final remoteLogs = await _repository.fetchAllLogsFromFirebase(user.uid);
      if (remoteLogs.isEmpty) return;
      await _repository.saveAllLogsLocally(remoteLogs);
    } catch (e) {
      debugPrint('Failed to fetch water logs from Firebase: $e');
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
