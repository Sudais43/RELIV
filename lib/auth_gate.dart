import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'features/auth/screens/enhanced_login_screen.dart';
import 'features/home/screens/main_scaffold.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/profile/screens/profile_setup_screen.dart';
import 'features/profile/models/user_profile_model.dart';
import 'features/profile/provider/profile_provider.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isSyncing = false;
  String? _lastUserId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final user = snapshot.data;

        // Reset sync state if user changes
        if (user?.uid != _lastUserId) {
          _lastUserId = user?.uid;
          _isSyncing = false;
        }

        if (user != null) {
          return Consumer<ProfileProvider>(
            builder: (context, profileProvider, _) {
              final profile = profileProvider.profile;

              if (profile == null) {
                // If we haven't tried syncing yet, do it now
                if (!_isSyncing) {
                  _syncProfile(context);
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
                
                // If syncing finished and profile is still null, show setup
                return const ProfileSetupScreen();
              }

              // Profile exists
              return const MainScaffold();
            },
          );
        }

        // Unauthenticated State
        final settingsBox = Hive.box('settings');
        final onboardingComplete = settingsBox.get(
          'onboarding_complete',
          defaultValue: false,
        );

        if (onboardingComplete) {
          return const EnhancedLoginScreen();
        } else {
          return const OnboardingScreen();
        }
      },
    );
  }

  Future<void> _syncProfile(BuildContext context) async {
    setState(() {
      _isSyncing = true;
    });
    
    try {
      await context.read<ProfileProvider>().fetchAndSaveProfile();
    } catch (e) {
      debugPrint("AuthGate: Profile sync failed: $e");
    } finally {
      if (mounted) {
        setState(() {
          // We keep _isSyncing true so we don't re-trigger, 
          // but the builder will now see the profile status correctly.
        });
      }
    }
  }
}

