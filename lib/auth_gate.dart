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

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isSyncing = false;
  String? _lastUserId;
  bool _syncAttempted = false;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        // Reset state if user changes
        if (user?.uid != _lastUserId) {
          _lastUserId = user?.uid;
          _isSyncing = false;
          _syncAttempted = false;
        }

        if (user != null) {
          return Consumer<ProfileProvider>(
            builder: (context, profileProvider, _) {
              final profile = profileProvider.profile;

              // If we have a profile, we're good to go
              if (profile != null) {
                return const MainScaffold();
              }

              // If no profile, we need to try syncing first
              if (!_syncAttempted && !_isSyncing) {
                // Schedule the sync for the next frame to avoid building-during-build error
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _syncProfile(context);
                });
              }

              // Show loading while syncing
              if (_isSyncing || (!_syncAttempted && profile == null)) {
                return const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Checking for existing profile...'),
                      ],
                    ),
                  ),
                );
              }

              // If syncing finished and profile is STILL null, show setup
              return const ProfileSetupScreen();
            },
          );
        }

        // Unauthenticated State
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

      await Future.wait([
        profileProvider.fetchAndSaveProfile(),
        medsProvider.fetchAndSaveMeds(),
        nutritionProvider.fetchAndSaveFoodLogs(),
        workoutProvider.fetchAndSaveWorkoutLogs(),
        SyncService.instance.fetchAndSaveActivityLogs(currentUser.uid),
        SyncService.instance.fetchAndSaveExerciseLogs(currentUser.uid),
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
