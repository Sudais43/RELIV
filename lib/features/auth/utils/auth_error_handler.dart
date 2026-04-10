// lib/features/auth/utils/auth_error_handler.dart
import 'package:firebase_auth/firebase_auth.dart';

/// Human-readable error message mapper
/// Converts Supabase/technical errors into user-friendly messages
/// Following principle: NEVER expose raw error messages to users


class AuthErrorHandler {
  /// Maps Supabase AuthException to user-friendly message
  static String getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      return _mapAuthException(error);
    }

    // Network/timeout errors
    if (error.toString().toLowerCase().contains('network') ||
        error.toString().toLowerCase().contains('timeout')) {
      return 'Check your internet connection and try again';
    }

    // Generic fallback (should rarely be seen)
    return 'Something went wrong. Please try again';
  }

  /// Maps specific AuthException to friendly message
  static String _mapAuthException(FirebaseAuthException e) {
    final message = e.message?.toLowerCase() ?? '';
    final code = e.code;

    // ════════════════════════════════════════════════════════════════════════════
    // SIGN UP ERRORS
    // ════════════════════════════════════════════════════════════════════════════
    
    if (code == 'email-already-in-use' || 
        message.contains('user already registered') ||
        message.contains('email already in use')) {
      return 'This email already has an account. Try logging in instead.';
    }

    if (code == 'weak-password' || (message.contains('password') && message.contains('short'))) {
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

    // ════════════════════════════════════════════════════════════════════════════
    // PASSWORD RESET ERRORS
    // ════════════════════════════════════════════════════════════════════════════
    
    if (message.contains('password') && message.contains('reset')) {
      return 'Password reset email sent! Check your inbox.';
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
    
    // Return the original message if we can't map it (better than generic error)
    // But sanitize it first
    if (message.isNotEmpty && message.length < 100 && !message.contains('stack') && !message.contains('error')) {
      return e.message ?? 'Authentication failed';
    }

    return 'Unable to complete request. Please try again.';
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
