// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/widgets.dart';
// import 'package:google_sign_in/google_sign_in.dart';

// class AuthService {
//   final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
//   final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

//   // Sign Up
//   Future<UserCredential> signUp(String email, String password) async {
//     return await _firebaseAuth.createUserWithEmailAndPassword(
//       email: email,
//       password: password,
//     );
//   }

//   // Sign In
//   Future<UserCredential> signIn(String email, String password) async {
//     return await _firebaseAuth.signInWithEmailAndPassword(
//       email: email,
//       password: password,
//     );
//   }

//   // Sign Out
//   Future<void> signOut() async {
//     await _googleSignIn.signOut();
//     await _firebaseAuth.signOut();
//   }

//   // Google Sign In
//   Future<UserCredential?> signInWithGoogle() async {
//     try {
//       final GoogleSignIn googleSignIn = GoogleSignIn.instance;

//       final GoogleSignInAccount? googleUser = await googleSignIn.authenticate();

//       if (googleUser == null) {
//         // The user canceled the sign-in
//         return null;
//       }
//       final List<String> scopes = ['email', 'openid', 'profile'];

//       final clientAuth = await googleUser.authorizationClient.authorizeScopes(
//         scopes,
//       );

//       // final GoogleSignInAuthentication googleAuth =
//       //     await googleUser.authentication;
//       final AuthCredential credential = GoogleAuthProvider.credential(
//         accessToken: clientAuth.accessToken,
//         idToken: (googleUser.authentication).idToken,
//       );

//       return await _firebaseAuth.signInWithCredential(credential);
//     } catch (e) {
//       debugPrint('Google Sign-In failed: $e');
//       rethrow;
//     }
//   }

//   // Password Recovery
//   Future<void> resetPassword(String email) async {
//     await _firebaseAuth.sendPasswordResetEmail(email: email);
//   }

//   // Get current user email (for display later)
//   String? get currentUserEmail => _firebaseAuth.currentUser?.email;
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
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
    UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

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
    UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Update lastLogin when they sign in
    if (userCredential.user != null) {
      await _updateLastLogin(userCredential.user!.uid);
    }

    return userCredential;
  }

  // ════════════════════════════════════════════════════════════════════════════
  // Google Sign In
  // ════════════════════════════════════════════════════════════════════════════
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
      if (googleUser == null) return null; // User canceled the sign-in

      final List<String> scopes = ['email', 'openid', 'profile'];
      final clientAuth = await googleUser.authorizationClient.authorizeScopes(scopes);

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: clientAuth.accessToken,
        idToken: (await googleUser.authentication).idToken,
      );

      // 1. Sign in to Firebase Auth
      UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);

      // 2. Create/Update user in Firestore (Using Google details)
      if (userCredential.user != null) {
        await _createUserInFirestore(
          userCredential.user!,
          email: googleUser.email,
          displayName: googleUser.displayName,
          photoUrl: googleUser.photoUrl,
        );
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
      'createdAt': FieldValue.serverTimestamp(), // Optional: Good to know when they joined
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