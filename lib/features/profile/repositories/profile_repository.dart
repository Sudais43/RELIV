import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile_model.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Box<UserProfile> _profileBox = Hive.box<UserProfile>('user_profile');

  UserProfile? getProfile() {
    return _profileBox.get('current_user');
  }

  Future<void> saveProfileLocally(UserProfile profile) async {
    await _profileBox.put('current_user', profile);
  }

  Future<void> syncProfile(UserProfile profile, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .set(profile.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint("Profile sync failed: $e");
    }
  }

  Future<UserProfile?> fetchProfileFromFirebase(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data()!);
      }
    } catch (e) {
      debugPrint("Failed to fetch profile: $e");
    }
    return null;
  }
}
