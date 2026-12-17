import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:reliv/firebase_options.dart';

class AuthService {
  static const String _webClientId =
      '684615191407-giu8h58fhvm11cqf8eu6ic8cimbhjlo4.apps.googleusercontent.com';
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _ensureGoogleSignInInitialized() {
    return _googleSignInInitialization ??= _googleSignIn.initialize(
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? DefaultFirebaseOptions.ios.iosClientId
          : null,
      serverClientId: _webClientId,
    );
  }

  Future<UserCredential> signUp(String email, String password) async {
    UserCredential userCredential = await _firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);

    if (userCredential.user != null) {
      await _createUserInFirestore(userCredential.user!, email: email);
    }

    return userCredential;
  }

  Future<UserCredential> signIn(String email, String password) async {
    UserCredential userCredential = await _firebaseAuth
        .signInWithEmailAndPassword(email: email, password: password);

    if (userCredential.user != null) {
      unawaited(_updateLastLogin(userCredential.user!.uid));
    }

    return userCredential;
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      await _ensureGoogleSignInInitialized();

      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      if (userCredential.user != null) {
        final docRef = _firestore
            .collection('users')
            .doc(userCredential.user!.uid);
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

        try {
          final settings = Hive.box('settings');
          await settings.put('needs_profile_onboarding', firstTime);
          await settings.put('profile_onboarding_required', firstTime);
        } catch (e) {
          debugPrint('Could not write onboarding flag to Hive: $e');
        }
      }

      return userCredential;
    } on GoogleSignInException catch (e) {
      debugPrint('Google Sign-In failed (${e.code}): ${e.description}');
      rethrow;
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      if (_googleSignInInitialization != null) {
        await _googleSignIn.signOut().timeout(
          const Duration(seconds: 3),
          onTimeout: () => debugPrint('Google signOut timed out'),
        );
      }
    } catch (e) {
      debugPrint("Google Sign Out Error: $e");
    }

    await _firebaseAuth.signOut().timeout(
      const Duration(seconds: 5),
      onTimeout: () => debugPrint('Firebase signOut timed out'),
    );
  }

  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  String? get currentUserEmail => _firebaseAuth.currentUser?.email;

  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  Future<void> _createUserInFirestore(
    User user, {
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': email,
      'displayName': displayName ?? '',
      'photoUrl': photoUrl ?? '',
      'lastLogin': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _updateLastLogin(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Failed to update last login timestamp: $e");
    }
  }
}
