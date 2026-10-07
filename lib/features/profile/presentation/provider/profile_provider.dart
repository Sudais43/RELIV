import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/repositories/profile_repository.dart';
import 'dart:async';
import '../../../../core/data/services/sync_service.dart';
import '../../../../core/data/services/user_hive_scope.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;
  UserProfile? _profile;

  ProfileProvider({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository();

  UserProfile? get profile => _profile;

  void reloadForCurrentUser() {
    _loadProfile();
  }

  void _loadProfile() {
    if (!UserHiveScope.isActive) {
      _profile = null;
      notifyListeners();
      return;
    }

    _profile = _repository.getProfile();
    notifyListeners();

    try {
      final box = UserHive.box<UserProfile>('user_profile');
      box.watch(key: 'current_user').listen((event) {
        _profile = box.get('current_user');
        notifyListeners();
      });
    } catch (e) {
      debugPrint('ProfileProvider watch failed: $e');
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final user = FirebaseAuth.instance.currentUser;
    final enriched = user != null
        ? profile.copyWith(email: user.email)
        : profile;

    await _repository.saveProfileLocally(enriched);
    _profile = enriched;
    notifyListeners();

    unawaited(SyncService.instance.syncNow());
  }

  Future<void> fetchAndSaveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !UserHiveScope.isActive) return;

    final remoteProfile =
        await _repository.fetchProfileFromFirebase(user.uid);
    if (remoteProfile != null) {
      final withEmail = remoteProfile.copyWith(
        email: user.email,
        isSynced: true,
      );
      await _repository.saveProfileFromRemote(withEmail);
      _profile = withEmail;
      notifyListeners();
    }
  }
}
