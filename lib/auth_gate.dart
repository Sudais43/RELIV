import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'features/auth/screens/enhanced_login_screen.dart';
import 'features/home/screens/main_scaffold.dart';
import 'features/logs/provider/meds_provider.dart';
import 'features/logs/provider/nutrition_provider.dart';
import 'features/logs/provider/workout_provider.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/profile/screens/profile_setup_screen.dart';
import 'features/profile/provider/profile_provider.dart';
import 'core/services/sync_service.dart';
import 'core/services/user_hive_scope.dart';
import 'features/logs/repositories/prescription_repository.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isSyncing = false;
  String? _lastUserId;
  bool _syncAttempted = false;
  bool _scopeReady = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        if (user?.uid != _lastUserId) {
          _lastUserId = user?.uid;
          _isSyncing = false;
          _syncAttempted = false;
          _scopeReady = false;
        }

        if (user != null) {
          if (!_scopeReady) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _activateUserScope(context, user.uid);
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Consumer<ProfileProvider>(
            builder: (context, profileProvider, _) {
              final profile = profileProvider.profile;

              if (profile != null) {
                return const MainScaffold();
              }

              if (!_syncAttempted && !_isSyncing) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _syncProfile(context);
                });
              }

              if (_isSyncing || (!_syncAttempted && profile == null)) {
                return const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading your health data...'),
                      ],
                    ),
                  ),
                );
              }

              return const ProfileSetupScreen();
            },
          );
        }

        if (_scopeReady) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            UserHiveScope.logout();
            if (mounted) setState(() => _scopeReady = false);
          });
        }

        final settingsBox = Hive.box('settings');
        return ValueListenableBuilder(
          valueListenable: settingsBox.listenable(
            keys: ['onboarding_complete'],
          ),
          builder: (context, box, _) {
            final onboardingComplete =
                box.get('onboarding_complete', defaultValue: false) == true;
            if (onboardingComplete) {
              return const EnhancedLoginScreen();
            }
            return const OnboardingScreen();
          },
        );
      },
    );
  }

  Future<void> _activateUserScope(BuildContext context, String uid) async {
    if (!mounted || _scopeReady) return;

    try {
      await UserHiveScope.activateUser(uid);

      context.read<ProfileProvider>().reloadForCurrentUser();
      context.read<MedsProvider>().reloadForCurrentUser();
      context.read<NutritionProvider>().reloadForCurrentUser();
      context.read<WorkoutProvider>().reloadForCurrentUser();

      if (mounted) {
        setState(() => _scopeReady = true);
      }
    } catch (e) {
      debugPrint('AuthGate: failed to activate user scope: $e');
    }
  }

  Future<void> _syncProfile(BuildContext context) async {
    if (!mounted || _isSyncing) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    setState(() {
      _isSyncing = true;
    });

    try {
      final profileProvider = context.read<ProfileProvider>();
      final medsProvider = context.read<MedsProvider>();
      final nutritionProvider = context.read<NutritionProvider>();
      final workoutProvider = context.read<WorkoutProvider>();
      final prescriptionRepo = PrescriptionRepository();

      await Future.wait([
        profileProvider.fetchAndSaveProfile(),
        medsProvider.fetchAndSaveMeds(),
        nutritionProvider.fetchAndSaveFoodLogs(),
        workoutProvider.fetchAndSaveWorkoutLogs(),
        SyncService.instance.fetchAndSaveActivityLogs(currentUser.uid),
        SyncService.instance.fetchAndSaveExerciseLogs(currentUser.uid),
        prescriptionRepo.fetchFromFirebase(currentUser.uid).then(
              (records) => prescriptionRepo.saveAllLocally(records),
            ),
      ]).timeout(const Duration(seconds: 15));
    } catch (e) {
      debugPrint("AuthGate: Data sync failed or timed out: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _syncAttempted = true;
        });
      }
    }
  }
}
