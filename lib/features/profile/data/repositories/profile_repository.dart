import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile_model.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Box<UserProfile> get _profileBox =>
      UserHive.box<UserProfile>('user_profile');

  UserProfile? getProfile() {
    return _profileBox.get('current_user');
  }

  Future<void> saveProfileLocally(UserProfile profile) async {
    // Mark as not synced when user edits locally
    profile.needsSync = true;
    await _profileBox.put('current_user', profile);
  }

  /// Persists a profile downloaded from Firestore without marking it pending upload.
  Future<void> saveProfileFromRemote(UserProfile profile) async {
    profile.isSynced = true;
    await _profileBox.put('current_user', profile);
  }

  Future<void> syncProfile(UserProfile profile, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .set({
            ...profile.toMap(),
            'profileComplete': true,
            'needsProfileOnboarding': false,
          }, SetOptions(merge: true));
      // Mark local profile as synced
      profile.isSynced = true;
      await _profileBox.put('current_user', profile);
    } catch (e) {
      debugPrint("Profile sync failed: $e");
    }
  }

  Future<UserProfile?> fetchProfileFromFirebase(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final profileComplete = data['profileComplete'] == true;
        final hasUsableProfile = (data['name'] ?? '').toString().trim().isNotEmpty &&
            ((data['weightKg'] as num?)?.toDouble() ?? 0.0) > 0 &&
            ((data['heightCm'] as num?)?.toDouble() ?? 0.0) > 0;

        if (!profileComplete && !hasUsableProfile) {
          return null;
        }

        return UserProfile.fromMap(data);
      }
    } catch (e) {
      debugPrint("Failed to fetch profile: $e");
    }
    return null;
  }
}
