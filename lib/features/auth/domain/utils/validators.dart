// lib/features/auth/utils/validators.dart
/// Production-quality input validation utilities
/// Following WYSIWYG principle: clear, immediate, actionable feedback
library;


class AuthValidators {
  // ════════════════════════════════════════════════════════════════════════════════
  // EMAIL VALIDATION
  // ════════════════════════════════════════════════════════════════════════════════
  
  /// Validates email format
  /// Returns null if valid, error message if invalid
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email address is required';
    }

    final trimmed = email.trim();
    
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }

    // Basic email regex pattern (RFC 5322 simplified)
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address';
    }

    return null; // Valid
  }

  /// Quick email format check (for real-time feedback)
  /// Returns true if email looks valid
  static bool isEmailValid(String email) {
    return validateEmail(email) == null;
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // PASSWORD VALIDATION
  // ════════════════════════════════════════════════════════════════════════════════
  
  /// Validates password strength
  /// Returns null if valid, error message if invalid
  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null; // Valid
  }

  /// Quick password check (for real-time feedback)
  static bool isPasswordValid(String password) {
    return validatePassword(password) == null;
  }

  /// Get password strength level (for visual indicator)
  /// Returns: 'weak', 'medium', 'strong'
  static String getPasswordStrength(String password) {
    if (password.isEmpty) return 'none';
    if (password.length < 6) return 'weak';
    if (password.length < 8) return 'medium';

    // Check for complexity
    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    bool hasDigits = password.contains(RegExp(r'[0-9]'));
    bool hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    int strengthScore = 0;
    if (hasUppercase) strengthScore++;
    if (hasLowercase) strengthScore++;
    if (hasDigits) strengthScore++;
    if (hasSpecialCharacters) strengthScore++;

    if (password.length >= 12 && strengthScore >= 3) return 'strong';
    if (password.length >= 8 && strengthScore >= 2) return 'medium';
    
    return 'weak';
  }

  /// Get password strength hint
  static String getPasswordStrengthHint(String password) {
    final strength = getPasswordStrength(password);
    switch (strength) {
      case 'none':
        return 'Enter at least 6 characters';
      case 'weak':
        return 'Password is too short';
      case 'medium':
        return 'Password is okay';
      case 'strong':
        return 'Strong password!';
      default:
        return '';
    }
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // CONFIRMATION PASSWORD VALIDATION
  // ════════════════════════════════════════════════════════════════════════════════
  
  /// Validates that passwords match
  static String? validatePasswordMatch(String password, String confirmPassword) {
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match';
    }

    return null; // Valid
  }
}
