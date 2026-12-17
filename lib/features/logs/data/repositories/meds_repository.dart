import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reliv/features/medication/data/models/medication_model.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class MedsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<Medication> get _medBox => UserHive.box<Medication>('medications');

  List<Medication> getAllMeds() {
    return _medBox.values.toList();
  }

  Future<void> saveMedicationLocally(Medication med) async {
    // Use the medication's unique ID as the key in Hive
    await _medBox.put(med.id, med);
  }

  Future<void> syncMedication(Medication med, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .doc(med.id)
          .set(med.toMap());

      med.isSynced = true;
      await med.save(); // HiveObject.save() updates the entry in the box
    } catch (e) {
      debugPrint("sync failed, will try later: $e");
    }
  }

  Future<void> deleteMedicationFromSync(String medId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .doc(medId)
          .delete();
    } catch (e) {
      debugPrint("failed to delete from firestore: $e");
    }
  }

  Future<List<Medication>> fetchAllMedsFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .get();

      return snapshot.docs
          .map((doc) => Medication.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint("Failed to fetch medications: $e");
      return [];
    }
  }

  Future<void> saveAllMedsLocally(
    List<Medication> meds, {
    bool fromRemote = false,
  }) async {
    for (var med in meds) {
      if (fromRemote) {
        med.isSynced = true;
        await _medBox.put(med.id, med);
        continue;
      }
      if (_medBox.containsKey(med.id)) {
        continue;
      }
      await _medBox.put(med.id, med);
    }
  }
}
