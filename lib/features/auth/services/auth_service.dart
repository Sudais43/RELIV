import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ════════════════════════════════════════════════════════════════════════════
  // Email/Password Sign Up
  // ════════════════════════════════════════════════════════════════════════════
  Future<UserCredential> signUp(String email, String password) async {
    // 1. Create the Auth user
    UserCredential userCredential = await _firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);

    // 2. Create the user document in Firestore
    if (userCredential.user != null) {
      await _createUserInFirestore(userCredential.user!, email: email);
    }

    return userCredential;
  }

  // ════════════════════════════════════════════════════════════════════════════
  // Email/Password Sign In
  // ════════════════════════════════════════════════════════════════════════════
  Future<UserCredential> signIn(String email, String password) async {
    UserCredential userCredential = await _firebaseAuth
        .signInWithEmailAndPassword(email: email, password: password);

    // Update lastLogin when they sign in
    if (userCredential.user != null) {
      unawaited(_updateLastLogin(userCredential.user!.uid));
    }

    return userCredential;
  }

  // ════════════════════════════════════════════════════════════════════════════
  // Google Sign In
  // ════════════════════════════════════════════════════════════════════════════
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 1. Trigger the Google Authentication flow
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // 2. Obtain the auth details (ID Token)
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // 3. Obtain the access token via authorizationClient
      final GoogleSignInClientAuthorization clientAuth =
          await googleUser.authorizationClient.authorizeScopes([
        'email',
        'profile',
        'openid',
      ]);

      // 4. Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: clientAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 5. Sign in to Firebase Auth
      UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      // 6. Check if this is the first sign-in (document exists?)
      if (userCredential.user != null) {
        final docRef = _firestore.collection('users').doc(userCredential.user!.uid);
        final snapshot = await docRef.get();
        final firstTime = !snapshot.exists;

        if (firstTime) {
          await docRef.set({
            'uid': userCredential.user!.uid,
            'email': googleUser.email,
            'displayName': googleUser.displayName ?? '',
            'photoUrl': googleUser.photoUrl ?? '',
            'profileComplete': false,
            'needsProfileOnboarding': true,
            'createdAt': FieldValue.serverTimestamp(),
            'lastLogin': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } else {
          await _createUserInFirestore(
            userCredential.user!,
            email: googleUser.email,
            displayName: googleUser.displayName,
            photoUrl: googleUser.photoUrl,
          );
        }

        // Flag onboarding locally if needed so UI can react immediately
        try {
          final settings = Hive.box('settings');
          if (firstTime) {
            await settings.put('needs_profile_onboarding', true);
            await settings.put('profile_onboarding_required', true);
          } else {
            await settings.put('needs_profile_onboarding', false);
            await settings.put('profile_onboarding_required', false);
          }
        } catch (e) {
          debugPrint('Could not write onboarding flag to Hive: $e');
        }
      }

      return userCredential;
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      rethrow;
    }
  }

  // ════════════════════════════════════════════════════════════════════════════
  // Sign Out
  // ════════════════════════════════════════════════════════════════════════════
  Future<void> signOut() async {
    try {
      // It's good practice to try signing out of Google even if they used Email/Password,
      // as it clears any cached Google sessions.
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint("Google Sign Out Error: $e");
    }

    // Always sign out of Firebase
    await _firebaseAuth.signOut();
  }

  // ════════════════════════════════════════════════════════════════════════════
  // Password Recovery
  // ════════════════════════════════════════════════════════════════════════════
  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  // ════════════════════════════════════════════════════════════════════════════
  // Current User Helpers
  // ════════════════════════════════════════════════════════════════════════════

  // Get current user email (for display)
  String? get currentUserEmail => _firebaseAuth.currentUser?.email;

  // Get current user UID (essential for offline/online sync routing)
  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  // ════════════════════════════════════════════════════════════════════════════
  // Private Helper Methods (Firestore Database)
  // ════════════════════════════════════════════════════════════════════════════

  Future<void> _createUserInFirestore(
    User user, {
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    // We use SetOptions(merge: true) so we don't accidentally overwrite
    // an existing user's data (like their saved profile settings) if they log in again.
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': email,
      'displayName': displayName ?? '',
      'photoUrl': photoUrl ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
      'createdAt':
          FieldValue.serverTimestamp(), // Optional: Good to know when they joined
    }, SetOptions(merge: true));
  }

  Future<void> _updateLastLogin(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // We don't want to crash the login process if just the timestamp update fails
      debugPrint("Failed to update last login timestamp: $e");
    }
  }
}
