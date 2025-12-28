import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/auth/screens/enhanced_login_screen.dart';
import 'features/auth/screens/reset_password_screen.dart';
import 'features/home/screens/main_scaffold.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/profile/screens/profile_setup_screen.dart';
import 'features/profile/models/user_profile_model.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Listen to the Supabase Auth State stream
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Check if we already have a session in the client even if stream is waiting
        final session = Supabase.instance.client.auth.currentSession;
        
        // If the stream has data, use it (it might be a sign out event)
        final streamSession = snapshot.data?.session;
        
        // Use the stream session if available, otherwise fallback to currentSession
        // But be careful: if stream emitted a "signed out" event, streamSession is null.
        // So we should rely on the stream state if it's active.
        
        final effectiveSession = snapshot.hasData ? streamSession : session;

        final event = snapshot.data?.event;

        // STATE 1: Loading (Only if we don't have a session and stream is waiting)
        if (snapshot.connectionState == ConnectionState.waiting && effectiveSession == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Handle Password Recovery Event
        if (event == AuthChangeEvent.passwordRecovery) {
          return const ResetPasswordScreen();
        }

        if (effectiveSession != null) {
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
