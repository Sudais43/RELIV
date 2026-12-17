import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive/hive.dart';

import '../models/prescription_record_model.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class PrescriptionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<PrescriptionRecord> get _box =>
      UserHive.box<PrescriptionRecord>('prescription_records');

  List<PrescriptionRecord> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveLocally(PrescriptionRecord record) async {
    record.isSynced = false;
    await _box.put(record.id, record);
  }

  Future<void> sync(PrescriptionRecord record, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('prescription_records')
          .doc(record.id)
          .set(record.toMap());
      record.isSynced = true;
      await record.save();
    } catch (e) {
      debugPrint('Prescription sync failed: $e');
    }
  }

  Future<List<PrescriptionRecord>> fetchFromFirebase(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('prescription_records')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => PrescriptionRecord.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Failed to fetch prescriptions: $e');
      return [];
    }
  }

  Future<void> saveAllLocally(
    List<PrescriptionRecord> records, {
    bool fromRemote = false,
  }) async {
    for (final record in records) {
      if (fromRemote) {
        record.isSynced = true;
        await _box.put(record.id, record);
        continue;
      }
      if (!_box.containsKey(record.id)) {
        record.isSynced = true;
        await _box.put(record.id, record);
      }
    }
  }
}
