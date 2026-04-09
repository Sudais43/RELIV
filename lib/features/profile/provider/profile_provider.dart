import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile_model.dart';
import '../repositories/profile_repository.dart';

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
  }

  Future<void> saveProfile(UserProfile profile) async {
    // 1. Save locally
    await _repository.saveProfileLocally(profile);
    _profile = profile;
    notifyListeners();

    // 2. Sync to Firebase if user is logged in
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.syncProfile(profile, user.uid);
    }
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
