import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'features/auth/presentation/screens/enhanced_login_screen.dart';
import 'features/home/presentation/screens/main_scaffold.dart';
import 'features/logs/presentation/provider/meds_provider.dart';
import 'features/logs/presentation/provider/nutrition_provider.dart';
import 'features/logs/presentation/provider/workout_provider.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/profile/presentation/screens/profile_setup_screen.dart';
import 'features/profile/presentation/provider/profile_provider.dart';
import 'core/data/services/sync_service.dart';
import 'core/data/services/user_hive_scope.dart';
import 'core/data/services/insights_service.dart';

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

              if (profile != null && _syncAttempted && !_isSyncing) {
                return const MainScaffold();
              }

              if (!_syncAttempted && !_isSyncing) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _syncProfile(context);
                });
              }

              if (_isSyncing || !_syncAttempted) {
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
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (UserHiveScope.isActive) {
              InsightsService.instance.cancelPendingRefresh();
              await UserHiveScope.logout();
            }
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
      if (mounted) {
        setState(() => _scopeReady = true);
      }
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
      await SyncService.instance
          .pullAllFromFirebase(currentUser.uid)
          .timeout(const Duration(seconds: 45));

      if (!mounted) return;

      final profileProvider = context.read<ProfileProvider>();
      final medsProvider = context.read<MedsProvider>();
      final nutritionProvider = context.read<NutritionProvider>();
      final workoutProvider = context.read<WorkoutProvider>();

      profileProvider.reloadForCurrentUser();
      medsProvider.reloadForCurrentUser();
      nutritionProvider.reloadForCurrentUser();
      workoutProvider.reloadForCurrentUser();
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
