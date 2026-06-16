import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:reliv/features/medication/models/medication_model.dart';
import '../repositories/meds_repository.dart';
import '../../../core/services/user_hive_scope.dart';

class MedsProvider extends ChangeNotifier {
  final MedsRepository _repository;
  List<Medication> _medications = [];

  MedsProvider({MedsRepository? repository})
    : _repository = repository ?? MedsRepository();

  List<Medication> get medications => _medications;

  void reloadForCurrentUser() {
    loadMedications();
    syncPendingLogs();
  }

  void loadMedications() {
    if (!UserHiveScope.isActive) {
      _medications = [];
      notifyListeners();
      return;
    }
    final allMeds = _repository.getAllMeds();
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final expired = <Medication>[];

    _medications = allMeds.where((med) {
      if (med.isScheduled) return true;

      final startDate = med.startDate;
      if (startDate == null) return false;

      final medDate = DateTime(startDate.year, startDate.month, startDate.day);
      final isExpired = medDate.isBefore(todayDate);
      if (isExpired) {
        expired.add(med);
        return false;
      }

      return true;
    }).toList();

    if (expired.isNotEmpty) {
      _purgeExpiredOneTimeMeds(expired);
    }

    notifyListeners();
  }

  void _purgeExpiredOneTimeMeds(List<Medication> expired) {
    final user = FirebaseAuth.instance.currentUser;
    for (final med in expired) {
      if (user != null && med.id != null) {
        unawaited(_repository.deleteMedicationFromSync(med.id!, user.uid));
      }
      unawaited(med.delete());
    }
  }

  Future<void> syncPendingLogs() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final unsynced = _medications.where((med) => !med.isSynced).toList();
    for (var med in unsynced) {
      await _repository.syncMedication(med, user.uid);
    }
    if (unsynced.isNotEmpty) {
      loadMedications();
    }
  }

  Future<void> fetchAndSaveMeds() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final remoteMeds = await _repository.fetchAllMedsFromFirebase(user.uid);
    if (remoteMeds.isNotEmpty) {
      await _repository.saveAllMedsLocally(remoteMeds);
      loadMedications();
    }
  }

  Future<void> addMedication(Medication med) async {
    // 1. Offline-first: save locally immediately
    await _repository.saveMedicationLocally(med);

    // 2. Update UI instantly
    loadMedications();

    // 3. Attempt sync if user is logged in
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.syncMedication(med, user.uid);

      // Reload to update isSynced status in UI
      loadMedications();
    }
  }

  Future<void> deleteMedication(Medication med) async {
    // Delete from Firebase if synced
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && med.id != null) {
      await _repository.deleteMedicationFromSync(med.id!, user.uid);
    }

    // Delete locally
    await med.delete();

    // Refresh UI
    loadMedications();
  }
}
