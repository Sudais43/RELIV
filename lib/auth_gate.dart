import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/auth/screens/enhanced_login_screen.dart';
import 'features/home/screens/main_scaffold.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/profile/screens/profile_setup_screen.dart';
import 'features/profile/models/user_profile_model.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Listen to the Firebase Auth State stream
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        // Use the stream's data, or fallback to the synchronous currentUser
        final user = snapshot.data ?? FirebaseAuth.instance.currentUser;

        // STATE 1: Loading
        if (user == null &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (user != null) {
          // STATE 3: Authenticated - Check if profile exists
          // We use ValueListenableBuilder to listen to changes in the profile box
          // This ensures that if the profile is added, we switch to MainScaffold immediately
          return ValueListenableBuilder(
            valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
            builder: (context, Box<UserProfile> box, _) {
              if (box.isEmpty) {
                // User has no profile - Force profile creation
                return const ProfileSetupScreen();
              } else {
                // User has profile - Go to Main Hub
                return const MainScaffold();
              }
            },
          );
        } else {
          // STATE 2: Unauthenticated - Check onboarding status
          // Listen to settings box to switch to Login screen automatically
          return ValueListenableBuilder(
            valueListenable: Hive.box('settings').listenable(keys: ['onboarding_complete']),
            builder: (context, Box box, _) {
              final onboardingComplete = box.get(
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
      },
    );
  }
}
