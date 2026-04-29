// lib/features/auth/utils/auth_error_handler.dart
/// Human-readable error message mapper
/// Converts Supabase/technical errors into user-friendly messages
/// Following principle: NEVER expose raw error messages to users

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

    if (error is AuthException) {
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
    final code = e.code.toLowerCase();

    if (code == 'account-exists-with-different-credential') {
      return 'An account already exists with this email using a different sign-in method.';
    }

    if (code == 'network-request-failed') {
      return 'Check your internet connection and try again';
    }

    if (code == 'invalid-credential' || code == 'invalid-verification-code') {
      return 'Google sign-in credentials are invalid. Please try again.';
    }

    return e.message ?? 'Authentication failed. Please try again.';
  }

  /// Maps specific AuthException to friendly message
  static String _mapAuthException(AuthException e) {
    final message = e.message.toLowerCase();
    final statusCode = e.statusCode;

    // ════════════════════════════════════════════════════════════════════════════
    // SIGN UP ERRORS
    // ════════════════════════════════════════════════════════════════════════════
    
    if (message.contains('user already registered') ||
        message.contains('email already in use') ||
        statusCode == '23505') {
      return 'This email already has an account. Try logging in instead.';
    }

    if (message.contains('email') && message.contains('confirm')) {
      return 'Please check your email to confirm your account first';
    }

    if (message.contains('password') && message.contains('short')) {
      return 'Password must be at least 6 characters';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // LOGIN ERRORS
    // ════════════════════════════════════════════════════════════════════════════
    
    if (message.contains('invalid login credentials') ||
        message.contains('invalid email or password') ||
        message.contains('email not confirmed')) {
      return 'Email or password is incorrect';
    }

    if (message.contains('email not found') ||
        message.contains('user not found')) {
      return 'No account found with this email. Try signing up instead.';
    }

    if (message.contains('too many requests') ||
        message.contains('rate limit')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // PASSWORD RESET ERRORS
    // ════════════════════════════════════════════════════════════════════════════
    
    if (message.contains('password') && message.contains('reset')) {
      return 'Password reset email sent! Check your inbox.';
    }

    if (message.contains('email') && message.contains('not found')) {
      return 'No account found with this email address';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // NETWORK/SERVER ERRORS
    // ════════════════════════════════════════════════════════════════════════════
    
    if (message.contains('network') ||
        message.contains('fetch failed') ||
        statusCode == null) {
      return 'Check your internet connection and try again';
    }

    if (statusCode == '500' || statusCode == '503') {
      return 'Server is temporarily unavailable. Try again in a moment.';
    }

    // ════════════════════════════════════════════════════════════════════════════
    // FALLBACK
    // ════════════════════════════════════════════════════════════════════════════
    
    // Return the original message if we can't map it (better than generic error)
    // But sanitize it first
    if (message.length < 100 && !message.contains('stack') && !message.contains('error')) {
      return e.message;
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
