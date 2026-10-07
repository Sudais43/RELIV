// lib/features/auth/utils/auth_error_handler.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Human-readable error message mapper
/// Converts Supabase/technical errors into user-friendly messages
/// Following principle: NEVER expose raw error messages to users

class AuthErrorHandler {
  /// Maps Supabase AuthException to user-friendly message
  static String getErrorMessage(dynamic error) {
    if (error == null) {
      return 'Google sign-in was canceled';
    }

    if (error is GoogleSignInException) {
      return _mapGoogleSignInException(error);
    }

    if (error is FirebaseAuthException) {
      return _mapFirebaseAuthException(error);
    }

    // Network/timeout errors
    if (error.toString().toLowerCase().contains('network') ||
        error.toString().toLowerCase().contains('timeout')) {
      return 'Check your internet connection and try again';
    }

    // Generic fallback (should rarely be seen)
    return 'Something went wrong. Please try again';
  }

  /// Maps GoogleSignInException to friendly message
  static String _mapGoogleSignInException(GoogleSignInException e) {
    final codeText = e.code.toString().toLowerCase();
    final message = (e.description ?? '').toLowerCase();

    // Some Android flows report enum code as "canceled" while description carries
    // the real root cause, e.g. "[16] Account reauth failed".
    if (message.contains('[16]') || message.contains('account reauth failed')) {
      return 'Google account needs re-verification. Open Google account settings and try again.';
    }

    if (codeText.contains('canceled') || codeText.contains('cancel')) {
      return 'Google sign-in was canceled';
    }

    if (message.contains('network') || message.contains('timeout')) {
      return 'Google sign-in failed due to network issues. Please try again.';
    }

    return 'Google sign-in failed. Please try again.';
  }

  /// Maps FirebaseAuthException to friendly message
  static String _mapFirebaseAuthException(FirebaseAuthException e) {
    final message = e.message?.toLowerCase() ?? '';
    final code = e.code.toLowerCase();

    // ════════════════════════════════════════════════════════════════════════════
    // SIGN UP ERRORS
    // ════════════════════════════════════════════════════════════════════════════

    if (code == 'email-already-in-use' ||
        message.contains('user already registered') ||
        message.contains('email already in use')) {
      return 'This email already has an account. Try logging in instead.';
    }

    if (code == 'weak-password' ||
        (message.contains('password') && message.contains('short'))) {
      return 'Password must be at least 6 characters';
    }

    if (code == 'invalid-email') {
      return 'Please enter a valid email address';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // LOGIN ERRORS
    // ════════════════════════════════════════════════════════════════════════════

    if (code == 'wrong-password' ||
        code == 'user-not-found' ||
        code == 'invalid-credential' ||
        message.contains('invalid login credentials') ||
        message.contains('invalid email or password')) {
      return 'Email or password is incorrect';
    }

    if (code == 'user-disabled') {
      return 'This account has been disabled. Please contact support.';
    }

    if (code == 'too-many-requests' || message.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }

    if (code == 'account-exists-with-different-credential') {
      return 'An account already exists with this email using a different sign-in method.';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // NETWORK/SERVER ERRORS
    // ════════════════════════════════════════════════════════════════════════════

    if (code == 'network-request-failed' || message.contains('network')) {
      return 'Check your internet connection and try again';
    }

    if (code == 'internal-error') {
      return 'Server is temporarily unavailable. Try again in a moment.';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // FALLBACK
    // ════════════════════════════════════════════════════════════════════════════

    return e.message ?? 'Authentication failed. Please try again.';
  }



  /// Success messages for different auth actions
  static String getSuccessMessage(AuthAction action) {
    switch (action) {
      case AuthAction.signUp:
        return '✓ Account created! Check your email to confirm.';
      case AuthAction.login:
        return '✓ Welcome back!';
      case AuthAction.logout:
        return 'Logged out successfully';
      case AuthAction.passwordReset:
        return '✓ Password reset email sent! Check your inbox.';
      case AuthAction.passwordUpdate:
        return '✓ Password updated successfully';
      case AuthAction.emailConfirm:
        return '✓ Email confirmed! You can now log in.';
    }
  }
}

/// Enum for auth action types
enum AuthAction {
  signUp,
  login,
  logout,
  passwordReset,
  passwordUpdate,
  emailConfirm,
}
