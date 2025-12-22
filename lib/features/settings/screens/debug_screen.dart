// lib/features/settings/screens/debug_screen.dart
/// DEBUG SCREEN - System Diagnostics Interface
/// 
/// ⚠️ IMPORTANT: Remove this screen before production deployment
/// This screen provides UI access to system diagnostics

import 'package:flutter/material.dart';
import '../../../core/utils/system_diagnostics.dart';
import '../../../core/theme/color_system.dart';
import '../../../core/theme/app_theme.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  bool _isRunning = false;
  String _lastRunTime = 'Never';
  bool? _healthCheckResult;

  Future<void> _runDiagnostics() async {
    setState(() => _isRunning = true);

    await SystemDiagnostics.run();

    setState(() {
      _isRunning = false;
      _lastRunTime = DateTime.now().toString().substring(11, 19); // HH:MM:SS
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Diagnostics complete! Check debug console for results.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _runHealthCheck() async {
    final result = await SystemDiagnostics.healthCheck();
    setState(() => _healthCheckResult = result);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result 
            ? '✅ All systems operational!' 
            : '❌ System health check failed. Check debug console.'
          ),
          backgroundColor: result 
            ? ColorSystem.light.success 
            : ColorSystem.light.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: ColorSystem.light.background,
      appBar: AppBar(
        title: Text('System Diagnostics', style: AppTheme.subHeader()),
        backgroundColor: ColorSystem.light.surface,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Warning Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColorSystem.light.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: ColorSystem.light.warning,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: ColorSystem.light.warning,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Debug Mode',
                          style: AppTheme.body(
                            color: ColorSystem.light.warning,
                          ).copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'This screen is for development only. Remove before production.',
                          style: AppTheme.caption(
                            color: ColorSystem.light.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Health Check Section
            _buildCard(
              icon: Icons.health_and_safety,
              title: 'Quick Health Check',
              subtitle: 'Verify all critical systems are operational',
              color: ColorSystem.light.primary,
              child: Column(
                children: [
                  if (_healthCheckResult != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (_healthCheckResult! 
                            ? ColorSystem.light.success 
                            : ColorSystem.light.error
                        ).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _healthCheckResult! 
                              ? Icons.check_circle 
                              : Icons.error,
                            color: _healthCheckResult! 
                              ? ColorSystem.light.success 
                              : ColorSystem.light.error,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _healthCheckResult!
                                ? 'All systems operational'
                                : 'System health check failed',
                              style: AppTheme.body(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _runHealthCheck,
                      icon: const Icon(Icons.play_arrow, color: Colors.white),
                      label: Text(
                        'Run Health Check',
                        style: AppTheme.body(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorSystem.light.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Full Diagnostics Section
            _buildCard(
              icon: Icons.bug_report,
              title: 'Full System Diagnostics',
              subtitle: 'Detailed report printed to debug console',
              color: ColorSystem.light.accent,
              child: Column(
                children: [
                  if (_lastRunTime != 'Never') ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ColorSystem.light.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            color: ColorSystem.light.textSecondary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Last run: $_lastRunTime',
                            style: AppTheme.caption(
                              color: ColorSystem.light.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isRunning ? null : _runDiagnostics,
                      icon: _isRunning
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Icon(Icons.play_arrow, color: Colors.white),
                      label: Text(
                        _isRunning ? 'Running...' : 'Run Full Diagnostics',
                        style: AppTheme.body(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isRunning 
                          ? ColorSystem.light.disabled 
                          : ColorSystem.light.accent,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColorSystem.light.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: ColorSystem.light.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'How to use',
                        style: AppTheme.body(
                          color: ColorSystem.light.textPrimary,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInstructionItem('1', 'Run "Quick Health Check" to verify all systems are working'),
                  const SizedBox(height: 8),
                  _buildInstructionItem('2', 'Run "Full Diagnostics" to see detailed report in debug console'),
                  const SizedBox(height: 8),
                  _buildInstructionItem('3', 'Check VS Code Debug Console or Android Studio Logcat for output'),
                  const SizedBox(height: 12),
                  Text(
                    'The full diagnostics report includes:',
                    style: AppTheme.caption(
                      color: ColorSystem.light.textSecondary,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  _buildCheckItem('Hive box item counts'),
                  _buildCheckItem('User profile data'),
                  _buildCheckItem('Auth session status'),
                  _buildCheckItem('Scheduled notifications'),
                  _buildCheckItem('Data consistency checks'),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorSystem.light.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.body(
                        color: ColorSystem.light.textPrimary,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTheme.caption(
                        color: ColorSystem.light.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: ColorSystem.light.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: AppTheme.caption(
                color: ColorSystem.light.primary,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTheme.caption(
              color: ColorSystem.light.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 4),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: ColorSystem.light.success,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTheme.caption(
              color: ColorSystem.light.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
