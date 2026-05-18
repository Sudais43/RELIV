import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_profile_model.dart';
import '../repositories/profile_repository.dart';
import 'dart:async';
import '../../../core/services/sync_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;
  UserProfile? _profile;

  ProfileProvider({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository() {
    _loadProfile();
  }

  UserProfile? get profile => _profile;

  void _loadProfile() {
    _profile = _repository.getProfile();
    notifyListeners();

    // Listen to Hive box updates so UI updates immediately when local profile changes
    try {
      final box = Hive.box<UserProfile>('user_profile');
      box.watch(key: 'current_user').listen((event) {
        final updated = box.get('current_user');
        _profile = updated;
        notifyListeners();
      });
    } catch (e) {
      // If box isn't open yet, ignore and rely on manual loads
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    // 1. Save locally
    await _repository.saveProfileLocally(profile);
    _profile = profile;
    notifyListeners();

    // Trigger background sync without blocking the save flow.
    unawaited(SyncService.instance.syncNow());
  }

  Future<void> fetchAndSaveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final remoteProfile = await _repository.fetchProfileFromFirebase(user.uid);
    if (remoteProfile != null) {
      await _repository.saveProfileLocally(remoteProfile);
      _profile = remoteProfile;
      notifyListeners();
    }
  }
}
