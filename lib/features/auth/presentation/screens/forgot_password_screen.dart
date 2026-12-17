/// PRODUCTION-QUALITY FORGOT PASSWORD SCREEN
/// 
/// UX Intent: Reassure users, make password reset simple and clear
/// Features:
/// - Simple email input with validation
/// - Clear instructions
/// - Success feedback
/// - Error handling
/// - Back to login navigation
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/presentation/theme/color_system.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../domain/utils/validators.dart';
import '../../domain/utils/auth_error_handler.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // ════════════════════════════════════════════════════════════════════════════════
  // STATE MANAGEMENT
  // ════════════════════════════════════════════════════════════════════════════════
  
  final _emailController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _emailTouched = false;
  bool _emailSent = false;

  // ════════════════════════════════════════════════════════════════════════════════
  // VALIDATION STATE
  // ════════════════════════════════════════════════════════════════════════════════
  
  String? _emailError;

  ColorPalette get palette => AppTheme.colors(context);

  @override
  void initState() {
    super.initState();
    
    // Real-time validation listener
    _emailController.addListener(_validateEmailRealtime);
  }

  @override
  void dispose() {
    _emailController.dispose();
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

  void _markEmailTouched() {
    if (!_emailTouched) {
      setState(() => _emailTouched = true);
      _validateEmailRealtime();
    }
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // CHECK IF FORM IS VALID
  // ════════════════════════════════════════════════════════════════════════════════
  
  bool get _canSubmit {
    return _emailError == null &&
        _emailController.text.trim().isNotEmpty &&
        !_isLoading;
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // SEND RESET LINK ACTION
  // ════════════════════════════════════════════════════════════════════════════════
  
  Future<void> _sendResetLink() async {
    // Final validation check
    setState(() => _emailTouched = true);
    _validateEmailRealtime();

    if (!_canSubmit) return;

    setState(() => _isLoading = true);

    try {
      await _authService.resetPassword(_emailController.text.trim());
      
      if (!mounted) return;
      
      // Success! Show confirmation
      setState(() => _emailSent = true);
      
    } on FirebaseAuthException catch (e) {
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
  // UI HELPERS
  // ════════════════════════════════════════════════════════════════════════════════
  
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
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: palette.surface,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Show different UI based on whether email was sent
              if (_emailSent) ..._buildSuccessView() else ..._buildFormView(),
            ],
          ),
        ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // FORM VIEW (Before sending email)
  // ════════════════════════════════════════════════════════════════════════════════
  
  List<Widget> _buildFormView() {
    return [
      // ════ HEADER ════
      _buildHeader(),
      
      const SizedBox(height: 40),
      
      // ════ EMAIL INPUT ════
      _buildEmailInput(),
      
      const SizedBox(height: 32),
      
      // ════ SEND BUTTON ════
      _buildSendButton(),
      
      const SizedBox(height: 24),
      
      // ════ BACK TO LOGIN ════
      _buildBackToLoginButton(),
    ];
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // SUCCESS VIEW (After email sent)
  // ════════════════════════════════════════════════════════════════════════════════
  
  List<Widget> _buildSuccessView() {
    return [
      const SizedBox(height: 40),
      
      // Success Icon
      Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: palette.success.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.mark_email_read,
          size: 48,
          color: palette.success,
        ),
      ),
      
      const SizedBox(height: 32),
      
      // Success Title
      Text(
        'Check Your Email',
        style: AppTheme.header(color: palette.textPrimary),
        textAlign: TextAlign.center,
      ),
      
      const SizedBox(height: 16),
      
      // Success Message
      Text(
        'We\'ve sent a password reset link to ${_emailController.text.trim()}',
        style: AppTheme.body(color: palette.textSecondary),
        textAlign: TextAlign.center,
      ),
      
      const SizedBox(height: 12),
      
      Text(
        'Click the link in the email to reset your password. If you don\'t see it, check your spam folder.',
        style: AppTheme.caption(color: palette.textTertiary),
        textAlign: TextAlign.center,
      ),
      
      const SizedBox(height: 48),
      
      // Resend Button
      OutlinedButton.icon(
        onPressed: _isLoading ? null : _sendResetLink,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: palette.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        icon: Icon(Icons.refresh, color: palette.primary),
        label: Text(
          'Resend Email',
          style: AppTheme.body(color: palette.primary).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      const SizedBox(height: 16),
      
      // Back to Login
      _buildBackToLoginButton(),
    ];
  }

  // ════════════════════════════════════════════════════════════════════════════════
  // HEADER
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: palette.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_reset,
            size: 32,
            color: palette.primary,
          ),
        ),
        
        const SizedBox(height: 24),
        
        Text(
          'Forgot Password?',
          style: AppTheme.header(color: palette.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'No worries! Enter your email address and we\'ll send you a link to reset your password.',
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
            textInputAction: TextInputAction.done,
            onChanged: (_) => _markEmailTouched(),
            onSubmitted: (_) => _sendResetLink(),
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
  // SEND BUTTON
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildSendButton() {
    return AnimatedScale(
      scale: _isLoading ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: _canSubmit ? _sendResetLink : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _canSubmit
                ? palette.primary
                : palette.textTertiary.withValues(alpha: 0.5),
            disabledBackgroundColor: palette.textTertiary.withValues(alpha: 0.5),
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
                  'Send Reset Link',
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
  // BACK TO LOGIN BUTTON
  // ════════════════════════════════════════════════════════════════════════════════
  
  Widget _buildBackToLoginButton() {
    return Center(
      child: TextButton.icon(
        onPressed: () => Navigator.pop(context),
        icon: Icon(Icons.arrow_back, color: palette.textSecondary, size: 20),
        label: Text(
          'Back to Login',
          style: AppTheme.body(color: palette.textSecondary).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
