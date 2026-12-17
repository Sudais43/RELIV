import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/theme/color_system.dart';

class ResonanceOrb extends StatefulWidget {
  final double dietProgress; // 0.0 to 2.0 (1.0 is target)
  final double exerciseProgress; // 0.0 to 1.0
  final bool? isMedsTaken; // null = no meds, true = taken, false = missed
  final double size;

  const ResonanceOrb({
    super.key,
    required this.dietProgress,
    required this.exerciseProgress,
    this.isMedsTaken,
    this.size = 300,
  });

  @override
  State<ResonanceOrb> createState() => _ResonanceOrbState();
}

class _ResonanceOrbState extends State<ResonanceOrb> with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    
    // Breathing Animation (Continuous)
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Pulse Animation (For Meds)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _updateAnimationState();
  }

  @override
  void didUpdateWidget(ResonanceOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateAnimationState();
  }

  void _updateAnimationState() {
    // 1. Handle Pulse (Meds)
    if (widget.isMedsTaken == true) {
      if (!_pulseController.isAnimating) _pulseController.repeat();
    } else {
      _pulseController.stop();
      _pulseController.reset();
    }

    // 2. Handle Breathing Speed (Health State)
    // Healthy = Smooth, Slow (4s)
    // Unhealthy = Erratic, Fast (1.5s)
    bool isHealthy = widget.dietProgress >= 0.8 && 
                     widget.dietProgress <= 1.2 && 
                     widget.exerciseProgress > 0.5;
    
    final targetDuration = isHealthy 
        ? const Duration(seconds: 4) 
        : const Duration(milliseconds: 1500);

    if (_breathingController.duration != targetDuration) {
      _breathingController.duration = targetDuration;
      if (_breathingController.isAnimating) {
        _breathingController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        final effectiveSize = size > 0 ? size : widget.size;

        return SizedBox(
          width: effectiveSize,
          height: effectiveSize,
          child: AnimatedBuilder(
            animation: Listenable.merge([_breathingController, _pulseController]),
            builder: (context, child) {
              return CustomPaint(
                painter: _OrbPainter(
                  dietProgress: widget.dietProgress,
                  exerciseProgress: widget.exerciseProgress,
                  isMedsTaken: widget.isMedsTaken,
                  breathingValue: _breathingController.value,
                  pulseValue: _pulseController.value,
                  palette: palette,
                  isDark: isDark,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double dietProgress;
  final double exerciseProgress;
  final bool? isMedsTaken;
  final double breathingValue;
  final double pulseValue;
  final ColorPalette palette;
  final bool isDark;

  _OrbPainter({
    required this.dietProgress,
    required this.exerciseProgress,
    required this.isMedsTaken,
    required this.breathingValue,
    required this.pulseValue,
    required this.palette,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width * 0.35; // Base size of the orb

    // ════════════════════════════════════════════════════════════════════════════
    // 1. STATE CALCULATIONS
    // ════════════════════════════════════════════════════════════════════════════
    final bool isOvereating = dietProgress > 1.1;
    final bool isUndereating = dietProgress < 0.5;
    final bool isSedentary = exerciseProgress < 0.3;
    final bool isStagnant = dietProgress < 0.1 && exerciseProgress < 0.1;
    final bool isPerfectDay = !isOvereating && !isUndereating && !isSedentary && !isStagnant;

    // ════════════════════════════════════════════════════════════════════════════
    // 2. PULSE RING (Medicine Confirmation)
    // ════════════════════════════════════════════════════════════════════════════
    if (isMedsTaken == true) {
      final pulseRadius = baseRadius + (pulseValue * 60);
      final pulseOpacity = (1.0 - pulseValue).clamp(0.0, 0.4);
      
      final pulsePaint = Paint()
        ..color = palette.success.withValues(alpha: pulseOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = isDark ? const MaskFilter.blur(BlurStyle.normal, 12) : null;

      canvas.drawCircle(center, pulseRadius, pulsePaint);
    }

    // ════════════════════════════════════════════════════════════════════════════
    // 3. OUTER GLOW (Health Resonance)
    // ════════════════════════════════════════════════════════════════════════════
    if (isPerfectDay && !isStagnant) {
      final glowRadius = baseRadius + (breathingValue * 10);
      final glowPaint = Paint()
        ..color = isDark 
            ? palette.primary.withValues(alpha: 0.75) 
            : palette.primary.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, isDark ? 22 : 10);

      canvas.drawCircle(center, glowRadius, glowPaint);
    }

    // ════════════════════════════════════════════════════════════════════════════
    // 4. HEMISPHERES (Main Body)
    // ════════════════════════════════════════════════════════════════════════════
    final path = Path();
    final points = <Offset>[];
    final int segments = 100;

    for (int i = 0; i <= segments; i++) {
      final double theta = (i / segments) * 2 * math.pi; // 0 to 2*PI
      
      // Determine Hemisphere
      // Right: -PI/2 to PI/2 (approx 0 to PI in loop if shifted, but let's use cos)
      // cos(theta) > 0 is Right (Exercise), cos(theta) < 0 is Left (Diet)
      final bool isRightSide = math.cos(theta) > 0;
      
      double r = baseRadius;

      // Apply Breathing
      // Healthy = Smooth sine, Unhealthy = Jittery
      if (isPerfectDay) {
        r += math.sin(breathingValue * math.pi) * 5;
      } else {
        // Erratic breathing
        r += (math.sin(breathingValue * math.pi * 3) + math.sin(breathingValue * math.pi * 7)) * 2;
      }

      if (isStagnant) {
        r *= 0.8; // Shrink if doing nothing
      } else {
        if (isRightSide) {
          // 🏃 RIGHT — Exercise Hemisphere
          if (isSedentary) {
            // Atrophy: Flatten the curve
            r *= 0.85; 
            // Flattening effect: reduce radius more as we get closer to the edge (cos(theta) near 1)
            r -= (math.cos(theta).abs() * 10); 
          } else {
            // Healthy Exercise: Slight expansion based on progress
            r *= (0.9 + (0.2 * exerciseProgress.clamp(0.0, 1.0)));
          }
        } else {
          // 🥗 LEFT — Diet Hemisphere
          if (isOvereating) {
            // Bloated: Bulge out significantly
            // Max bulge at PI (180 degrees)
            final bulge = math.pow(math.sin(theta), 2).toDouble(); 
            r *= (1.0 + (0.3 * (dietProgress - 1.0).clamp(0.0, 1.0)) + (0.1 * bulge));
          } else if (isUndereating) {
            // Undereating: Shrink and Ripple
            r *= 0.85;
            // Ripple effect
            r += math.sin(theta * 20 + breathingValue * 10) * 3;
          } else {
            // Healthy Diet
            r *= 1.0;
          }
        }
      }

      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
      points.add(Offset(x, y));
    }

    path.addPolygon(points, true);

    // Paint the Hemispheres
    // We use a LinearGradient to blend Left (Diet) and Right (Exercise)
    Color leftColor;
    if (isStagnant) {
      leftColor = palette.textTertiary;
    } else if (isOvereating) {
      leftColor = palette.warning;
    } else if (isUndereating) {
      leftColor = palette.textTertiary; // Desaturated
    } else {
      leftColor = isDark ? palette.primary : palette.primary; // Electric Cyan / Honolulu Blue
    }

    Color rightColor;
    if (isStagnant) {
      rightColor = palette.textTertiary;
    } else if (isSedentary) {
      rightColor = palette.textTertiary;
    } else {
      rightColor = palette.info;
    }

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [leftColor, rightColor],
        stops: const [0.2, 0.8], // Smooth blend in the middle
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius));

    canvas.drawPath(path, paint);

    // ════════════════════════════════════════════════════════════════════════════
    // 5. MEMBRANE / BLEND LAYER (Organic Feel)
    // ════════════════════════════════════════════════════════════════════════════
    final membranePaint = Paint()
      ..color = isDark 
          ? palette.primary.withValues(alpha: 0.15) 
          : palette.surfaceVariant.withValues(alpha: 0.4)
      ..blendMode = isDark ? BlendMode.softLight : BlendMode.srcOver; // Subtle overlay

    canvas.drawPath(path, membranePaint);

    // ════════════════════════════════════════════════════════════════════════════
    // 6. CORE / NUCLEUS (Medicine State)
    // ════════════════════════════════════════════════════════════════════════════
    if (isMedsTaken != null) {
      final coreRadius = baseRadius * 0.25;
      
      if (isMedsTaken!) {
        // 🟢 Medicine Taken: Solid Nucleus
        final corePaint = Paint()
          ..color = palette.success
          ..style = PaintingStyle.fill;
        
        // Inner glow for dark mode
        if (isDark) {
          corePaint.maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);
        }

        canvas.drawCircle(center, coreRadius, corePaint);
        
        // Inner highlight
        canvas.drawCircle(
          center - const Offset(4, 4), 
          coreRadius * 0.3, 
          Paint()..color = Colors.white.withValues(alpha: 0.4)
        );

      } else {
        // 🔴 Medicine Missed: Hollow/Cracked Ring
        final ringPaint = Paint()
          ..color = palette.error
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4;

        canvas.drawCircle(center, coreRadius, ringPaint);
        
        // "Cracked" effect (Cross line)
        canvas.drawLine(
          center + Offset(-coreRadius * 0.6, -coreRadius * 0.6),
          center + Offset(coreRadius * 0.6, coreRadius * 0.6),
          ringPaint..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) {
    return oldDelegate.breathingValue != breathingValue ||
           oldDelegate.pulseValue != pulseValue ||
           oldDelegate.dietProgress != dietProgress ||
           oldDelegate.exerciseProgress != exerciseProgress ||
           oldDelegate.isMedsTaken != isMedsTaken ||
           oldDelegate.isDark != isDark;
  }
}
