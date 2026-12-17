// lib/features/onboarding/widgets/onboarding_content.dart
import 'package:material_ui/material_ui.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../core/presentation/theme/app_theme.dart';

class OnboardingContent extends StatelessWidget {
  final dynamic slide;
  final int pageIndex;

  const OnboardingContent({
    super.key,
    required this.slide,
    required this.pageIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            slide.gradientColors[0].withValues(alpha: 0.05),
            slide.gradientColors[1].withValues(alpha: 0.05),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 60.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),

            // Animated Icon
            FadeInDown(
              duration: const Duration(milliseconds: 600),
              delay: const Duration(milliseconds: 100),
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: slide.gradientColors,
                  ),
                ),
                child: Icon(
                  slide.icon,
                  size: 80,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 60),

            // Animated Title
            FadeInUp(
              duration: const Duration(milliseconds: 600),
              delay: const Duration(milliseconds: 200),
              child: Text(
                slide.title,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 24),

            // Animated Subtitle
            FadeInUp(
              duration: const Duration(milliseconds: 600),
              delay: const Duration(milliseconds: 300),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  slide.subtitle,
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.textLight,
                    height: 1.5,
                    letterSpacing: 0.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const Spacer(),

            // Decorative element at bottom
            FadeIn(
              duration: const Duration(milliseconds: 800),
              delay: const Duration(milliseconds: 400),
              child: Container(
                height: 4,
                width: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: slide.gradientColors,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
