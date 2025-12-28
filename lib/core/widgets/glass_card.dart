import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;

  const GlassCard({
    super.key, 
    required this.child, 
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: BorderRadius.circular(24), // Softer corners
        border: Border.all(
          color: palette.surfaceVariant.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          splashColor: palette.primary.withValues(alpha: 0.1), // Custom splash
          highlightColor: palette.primary.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(20.0), // Generous padding = Luxury
            child: child,
          ),
        ),
      ),
    );
  }
}
