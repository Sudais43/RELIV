/// PRODUCTION-QUALITY LOGIN SCREEN
///
/// UX Intent: Build trust, guide users, prevent errors
/// Features:
/// - Real-time email/password validation
/// - Progressive feedback (validate as user types)
/// - Show/hide password toggle
/// - Smooth loading states
/// - Clear error messages
/// - Forgot password CTA
/// - Accessible, forgiving UX
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/presentation/theme/color_system.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../domain/utils/validators.dart';
import '../../domain/utils/auth_error_handler.dart';
import 'enhanced_register_screen.dart';
import 'forgot_password_screen.dart';

class EnhancedLoginScreen extends StatefulWidget {
  const EnhancedLoginScreen({super.key});

  @override
  State<EnhancedLoginScreen> createState() => _EnhancedLoginScreenState();
}

class _EnhancedLoginScreenState extends State<EnhancedLoginScreen> {
  // ════════════════════════════════════════════════════════════════════════════════
  // STATE MANAGEMENT
  // ════════════════════════════════════════════════════════════════════════════════

  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _emailTouched = false;
  bool _passwordTouched = false;

  ColorPalette get palette => AppTheme.colors(context);

  // ════════════════════════════════════════════════════════════════════════════════
  // VALIDATION STATE
  // ════════════════════════════════════════════════════════════════════════════════

  String? _emailError;
  String? _passwordError;
  late final StreamSubscription<User?> _authSubscription;

  @override
  void initState() {
    super.initState();

    // Real-time validation listeners
    _emailController.addListener(_validateEmailRealtime);
    _passwordController.addListener(_validatePasswordRealtime);

    // Listen for auth state changes to close this screen if login is successful
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null && mounted) {
        // If we were pushed manually, pop. If we are the root, AuthGate handles it.
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // REAL-TIME VALIDATION
  // ════════════════════════════════════════════════════════════════════════════════

  void _validateEmailRealtime() {
    if (!_emailTouched) return; // Don't validate until user interacts

    setState(() {
      _emailError = AuthValidators.validateEmail(_emailController.text.trim());
    });
  }

  void _validatePasswordRealtime() {
    if (!_passwordTouched) return;

    setState(() {
      _passwordError = AuthValidators.validatePassword(
        _passwordController.text,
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

  // ════════════════════════════════════════════════════════════════════════════════
  // CHECK IF FORM IS VALID
  // ════════════════════════════════════════════════════════════════════════════════

  bool get _canSubmit {
    return _emailError == null &&
        _passwordError == null &&
        _emailController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        !_isLoading;
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // LOGIN ACTION
  // ════════════════════════════════════════════════════════════════════════════════

  Future<void> _login() async {
    // Final validation check
    setState(() {
      _emailTouched = true;
      _passwordTouched = true;
    });
    _validateEmailRealtime();
    _validatePasswordRealtime();

    if (!_canSubmit) return;

    setState(() => _isLoading = true);

    try {
      await _authService.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );

      // Success! AuthGate will handle navigation automatically
      // No manual navigation needed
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

  void _showErrorSnackbar(String message) {
    final palette = AppTheme.colors(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: palette.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // BUILD UI
  // ════════════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.background,
      body: Container(
        decoration: BoxDecoration(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),

                  // ════ HEADER ════
                  _buildHeader(),

                  const SizedBox(height: 48),

                  // ════ EMAIL INPUT ════
                  _buildEmailInput(),

                  const SizedBox(height: 20),

                  // ════ PASSWORD INPUT ════
                  _buildPasswordInput(),

                  const SizedBox(height: 12),

                  // ════ FORGOT PASSWORD ════
                  _buildForgotPasswordButton(),

                  const SizedBox(height: 32),

                  // ════ LOGIN BUTTON ════
                  _buildLoginButton(),

                  const SizedBox(height: 24),

                  // ════ DIVIDER ════
                  _buildDivider(),

                  const SizedBox(height: 24),

                  // ════ GOOGLE BUTTON ════
                  _buildGoogleButton(),

                  const SizedBox(height: 24),

                  // ════ REGISTER CTA ════
                  _buildRegisterButton(),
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
      children: [
        // App Icon/Logo
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.lock_person, size: 64, color: palette.primary),
        ),

        const SizedBox(height: 24),

        // Welcome Text
        Text(
          'Welcome Back',
          style: AppTheme.header(color: palette.textPrimary),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 8),

        Text(
          'Sign in to continue tracking your health',
          style: AppTheme.body(color: palette.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // EMAIL INPUT
  // ════════════════════════════════════════════════════════════════════════════════

  Widget _buildEmailInput() {
    final hasError = _emailError != null && _emailTouched;
    final isValid =
        _emailTouched &&
        _emailError == null &&
        _emailController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email Address',
          style: AppTheme.body(
            color: palette.textPrimary,
          ).copyWith(fontWeight: FontWeight.w600),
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
                  : palette.border,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),

        // Error/Helper Text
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
    final isValid =
        _passwordTouched &&
        _passwordError == null &&
        _passwordController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Password',
          style: AppTheme.body(
            color: palette.textPrimary,
          ).copyWith(fontWeight: FontWeight.w600),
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
                  : palette.border,
              width: hasError || isValid ? 2 : 1,
            ),
          ),
          child: TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _markPasswordTouched(),
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
              hintText: 'Enter your password',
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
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

  // ════════════════════════════════════════════════════════════════════════════════
  // FORGOT PASSWORD BUTTON
  // ════════════════════════════════════════════════════════════════════════════════

  Widget _buildForgotPasswordButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
          );
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        ),
        child: Text(
          'Forgot password?',
          style: AppTheme.body(
            color: palette.primary,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // LOGIN BUTTON
  // ════════════════════════════════════════════════════════════════════════════════

  Widget _buildLoginButton() {
    return AnimatedScale(
      scale: _isLoading ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: _canSubmit ? _login : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _canSubmit ? palette.primary : palette.disabled,
            disabledBackgroundColor: palette.disabled,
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
                  'Sign In',
                  style: AppTheme.body(
                    color: palette.surface,
                  ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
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
        side: BorderSide(color: palette.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.login,
            size: 20,
            color: palette.textPrimary,
          ), // Placeholder for Google Icon
          const SizedBox(width: 12),
          Text(
            "Continue with Google",
            style: AppTheme.body(
              color: palette.textPrimary,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // REGISTER BUTTON
  // ════════════════════════════════════════════════════════════════════════════════

  Widget _buildRegisterButton() {
    return OutlinedButton(
      onPressed: _isLoading
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EnhancedRegisterScreen(),
                ),
              );
            },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: BorderSide(color: palette.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        "Don't have an account? Sign Up",
        style: AppTheme.body(
          color: palette.primary,
        ).copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
