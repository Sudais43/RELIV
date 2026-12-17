/// PRODUCTION-QUALITY REGISTER SCREEN
/// 
/// UX Intent: Guide users, build confidence, prevent errors
/// Features:
/// - Real-time validation for email/password
/// - Password strength indicator
/// - Confirm password field
/// - Show/hide password toggles
/// - Clear success/error feedback
/// - Smooth animations
library;

import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/presentation/theme/color_system.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../domain/utils/validators.dart';
import '../../domain/utils/auth_error_handler.dart';

class EnhancedRegisterScreen extends StatefulWidget {
  const EnhancedRegisterScreen({super.key});

  @override
  State<EnhancedRegisterScreen> createState() => _EnhancedRegisterScreenState();
}

class _EnhancedRegisterScreenState extends State<EnhancedRegisterScreen> {
  // ════════════════════════════════════════════════════════════════════════════════
  // STATE MANAGEMENT
  // ════════════════════════════════════════════════════════════════════════════════
  
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _confirmPasswordTouched = false;

  // ════════════════════════════════════════════════════════════════════════════════
  // VALIDATION STATE
  // ════════════════════════════════════════════════════════════════════════════════
  
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  late final StreamSubscription<User?> _authSubscription;

  ColorPalette get palette => AppTheme.colors(context);

  @override
  void initState() {
    super.initState();
    
    // Real-time validation listeners
    _emailController.addListener(_validateEmailRealtime);
    _passwordController.addListener(_validatePasswordRealtime);
    _confirmPasswordController.addListener(_validateConfirmPasswordRealtime);

    // Listen for verified auth state changes (Google login or verified email sessions).
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null && user.emailVerified && mounted) {
        // User is logged in. Pop everything to go back to AuthGate (which will show MainScaffold)
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // REAL-TIME VALIDATION
  // ════════════════════════════════════════════════════════════════════════════════
  
  void _validateEmailRealtime() {
    if (!_emailTouched) return;
    
    setState(() {
      _emailError = AuthValidators.validateEmail(_emailController.text.trim());
    });
  }

  void _validatePasswordRealtime() {
    if (!_passwordTouched) return;
    
    setState(() {
      _passwordError = AuthValidators.validatePassword(_passwordController.text);
    });
    
    // Also revalidate confirm password if it's been touched
    if (_confirmPasswordTouched) {
      _validateConfirmPasswordRealtime();
    }
  }

  void _validateConfirmPasswordRealtime() {
    if (!_confirmPasswordTouched) return;
    
    setState(() {
      _confirmPasswordError = AuthValidators.validatePasswordMatch(
        _passwordController.text,
        _confirmPasswordController.text,
      );
    });
  }

  void _markEmailTouched() {
    if (!_emailTouched) {
      setState(() => _emailTouched = true);
      _validateEmailRealtime();
    }
  }

  void _markPasswordTouched() {
    if (!_passwordTouched) {
      setState(() => _passwordTouched = true);
      _validatePasswordRealtime();
    }
  }

  void _markConfirmPasswordTouched() {
    if (!_confirmPasswordTouched) {
      setState(() => _confirmPasswordTouched = true);
      _validateConfirmPasswordRealtime();
    }
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // CHECK IF FORM IS VALID
  // ════════════════════════════════════════════════════════════════════════════════
  
  bool get _canSubmit {
    return _emailError == null &&
        _passwordError == null &&
        _confirmPasswordError == null &&
        _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        !_isLoading;
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // REGISTER ACTION
  // ════════════════════════════════════════════════════════════════════════════════
  
  Future<void> _register() async {
    // Final validation check
    setState(() {
      _emailTouched = true;
      _passwordTouched = true;
      _confirmPasswordTouched = true;
    });
    _validateEmailRealtime();
    _validatePasswordRealtime();
    _validateConfirmPasswordRealtime();

    if (!_canSubmit) return;

    setState(() => _isLoading = true);

    try {
      final response = await _authService.signUp(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (!mounted) return;
      
      // Firebase can sign users in immediately; if not verified, guide user to verify email.
      if (response.user != null && !response.user!.emailVerified) {
        _showSuccessDialog();
      } else {
        // Verified session will be handled by auth listener.
      }
      
    } on Exception catch (e) {
      if (!mounted) return;
      
      final errorMessage = AuthErrorHandler.getErrorMessage(e);
      _showErrorSnackbar(errorMessage);
      
    } catch (e) {
      if (!mounted) return;
      
      final errorMessage = AuthErrorHandler.getErrorMessage(e);
      _showErrorSnackbar(errorMessage);
      
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // GOOGLE LOGIN ACTION
  // ════════════════════════════════════════════════════════════════════════════════
  
  Future<void> _loginWithGoogle() async {
    setState(() => _isLoading = true);

    try {
      await _authService.signInWithGoogle();
      // Success! AuthGate will handle navigation
    } on Exception catch (e) {
      if (!mounted) return;
      _showErrorSnackbar(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      if (!mounted) return;
      _showErrorSnackbar(AuthErrorHandler.getErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // UI HELPERS
  // ════════════════════════════════════════════════════════════════════════════════
  
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: palette.success, size: 32),
            const SizedBox(width: 12),
            Text('Account Created!', style: AppTheme.subHeader(color: palette.textPrimary)),
          ],
        ),
        content: Text(
          'We\'ve sent a confirmation email to ${_emailController.text.trim()}. Please check your inbox and click the link to activate your account.',
          style: AppTheme.body(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to login
            },
            child: Text(
              'Got it',
              style: AppTheme.body(color: palette.primary).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: palette.surface),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: TextStyle(color: palette.surface))),
          ],
        ),
        backgroundColor: palette.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // BUILD UI
  // ════════════════════════════════════════════════════════════════════════════════
  
  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ════ HEADER ════
                _buildHeader(),
                
                const SizedBox(height: 40),
                
                // ════ EMAIL INPUT ════
                _buildEmailInput(),
                
                const SizedBox(height: 20),
                
                // ════ PASSWORD INPUT ════
                _buildPasswordInput(),
                
                const SizedBox(height: 20),
                
                // ════ CONFIRM PASSWORD INPUT ════
                _buildConfirmPasswordInput(),
                
                const SizedBox(height: 32),
                
                // ════ REGISTER BUTTON ════
                _buildRegisterButton(),
                
                const SizedBox(height: 24),

                // ════ DIVIDER ════
                _buildDivider(),

                const SizedBox(height: 24),

                // ════ GOOGLE BUTTON ════
                _buildGoogleButton(),

                const SizedBox(height: 24),
                
                // ════ TERMS & PRIVACY ════
                _buildTermsText(),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // HEADER
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Account',
          style: AppTheme.header(color: palette.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'Start your journey to better health',
          style: AppTheme.body(color: palette.textSecondary),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // EMAIL INPUT
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildEmailInput() {
    final hasError = _emailError != null && _emailTouched;
    final isValid = _emailTouched && _emailError == null && _emailController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email Address',
          style: AppTheme.body(color: palette.textPrimary).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError
                  ? palette.error
                  : isValid
                      ? palette.success
                      : palette.surfaceVariant,
              width: hasError || isValid ? 2 : 1,
            ),
          ),
          child: TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _markEmailTouched(),
            decoration: InputDecoration(
              hintText: 'you@example.com',
              hintStyle: AppTheme.body(color: palette.textTertiary),
              prefixIcon: Icon(
                Icons.email_outlined,
                color: hasError
                    ? palette.error
                    : isValid
                        ? palette.success
                        : palette.textSecondary,
              ),
              suffixIcon: isValid
                  ? Icon(Icons.check_circle, color: palette.success)
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
        
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, size: 16, color: palette.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _emailError!,
                          style: AppTheme.caption(color: palette.error),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // PASSWORD INPUT
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildPasswordInput() {
    final hasError = _passwordError != null && _passwordTouched;
    final isValid = _passwordTouched && _passwordError == null && _passwordController.text.isNotEmpty;
    final strength = AuthValidators.getPasswordStrength(_passwordController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Password',
          style: AppTheme.body(color: palette.textPrimary).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError
                  ? palette.error
                  : isValid
                      ? palette.success
                      : palette.surfaceVariant,
              width: hasError || isValid ? 2 : 1,
            ),
          ),
          child: TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _markPasswordTouched(),
            decoration: InputDecoration(
              hintText: 'At least 6 characters',
              hintStyle: AppTheme.body(color: palette.textTertiary),
              prefixIcon: Icon(
                Icons.lock_outline,
                color: hasError
                    ? palette.error
                    : isValid
                        ? palette.success
                        : palette.textSecondary,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: palette.textSecondary,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
        
        // Password Strength Indicator
        if (_passwordTouched && _passwordController.text.isNotEmpty && !hasError)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _buildStrengthBar(strength, 'weak'),
                      const SizedBox(width: 4),
                      _buildStrengthBar(strength, 'medium'),
                      const SizedBox(width: 4),
                      _buildStrengthBar(strength, 'strong'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  AuthValidators.getPasswordStrengthHint(_passwordController.text),
                  style: AppTheme.caption(
                    color: strength == 'strong'
                        ? palette.success
                        : strength == 'medium'
                            ? palette.warning
                            : palette.error,
                  ),
                ),
              ],
            ),
          ),
        
        // Error Text
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, size: 16, color: palette.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _passwordError!,
                          style: AppTheme.caption(color: palette.error),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildStrengthBar(String currentStrength, String level) {
    bool isActive = false;
    Color color = palette.surfaceVariant;

    if (currentStrength == 'weak' && level == 'weak') {
      isActive = true;
      color = palette.error;
    } else if (currentStrength == 'medium' && (level == 'weak' || level == 'medium')) {
      isActive = true;
      color = palette.warning;
    } else if (currentStrength == 'strong') {
      isActive = true;
      color = palette.success;
    }

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 4,
        decoration: BoxDecoration(
          color: isActive ? color : palette.surfaceVariant,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // CONFIRM PASSWORD INPUT
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildConfirmPasswordInput() {
    final hasError = _confirmPasswordError != null && _confirmPasswordTouched;
    final isValid = _confirmPasswordTouched && _confirmPasswordError == null && _confirmPasswordController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Confirm Password',
          style: AppTheme.body(color: palette.textPrimary).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError
                  ? palette.error
                  : isValid
                      ? palette.success
                      : palette.surfaceVariant,
              width: hasError || isValid ? 2 : 1,
            ),
          ),
          child: TextField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _markConfirmPasswordTouched(),
            onSubmitted: (_) => _register(),
            decoration: InputDecoration(
              hintText: 'Re-enter your password',
              hintStyle: AppTheme.body(color: palette.textTertiary),
              prefixIcon: Icon(
                Icons.lock_outline,
                color: hasError
                    ? palette.error
                    : isValid
                        ? palette.success
                        : palette.textSecondary,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isValid)
                    Icon(Icons.check_circle, color: palette.success),
                  IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: palette.textSecondary,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                ],
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
        
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, size: 16, color: palette.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _confirmPasswordError!,
                          style: AppTheme.caption(color: palette.error),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // REGISTER BUTTON
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildRegisterButton() {
    return AnimatedScale(
      scale: _isLoading ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: _canSubmit ? _register : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _canSubmit
                ? palette.primary
                : palette.surfaceVariant,
            disabledBackgroundColor: palette.surfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: _canSubmit ? 2 : 0,
          ),
          child: _isLoading
              ? SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(palette.surface),
                  ),
                )
              : Text(
                  'Create Account',
                  style: AppTheme.body(color: palette.surface).copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // DIVIDER
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: palette.surfaceVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'OR',
            style: AppTheme.caption(color: palette.textTertiary),
          ),
        ),
        Expanded(child: Divider(color: palette.surfaceVariant)),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // GOOGLE BUTTON
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildGoogleButton() {
    return OutlinedButton(
      onPressed: _isLoading ? null : _loginWithGoogle,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(color: palette.surfaceVariant, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.login, size: 20, color: palette.textPrimary), // Placeholder for Google Icon
          const SizedBox(width: 12),
          Text(
            "Continue with Google",
            style: AppTheme.body(color: palette.textPrimary).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // TERMS TEXT
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildTermsText() {
    return Text(
      'By signing up, you agree to our Terms of Service and Privacy Policy',
      style: AppTheme.caption(color: palette.textTertiary),
      textAlign: TextAlign.center,
    );
  }
}
