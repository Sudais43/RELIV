// lib/features/onboarding/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/onboarding_content.dart';
import '../../auth/screens/enhanced_login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  // Onboarding slides data
  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      icon: Icons.medication_liquid,
      title: "Track Medications",
      subtitle: "Never miss a dose with offline-first smart reminders.",
      gradientColors: [Color(0xFF027BCE), Color(0xFF1CCAD8)],
    ),
    _OnboardingSlide(
      icon: Icons.accessibility_new,
      title: "Meds, Meals, Movement",
      subtitle: "See how your food and activity affect your health.",
      gradientColors: [Color(0xFF1CCAD8), Color(0xFF027BCE)],
    ),
    _OnboardingSlide(
      icon: Icons.psychology,
      title: "AI Health Companion",
      subtitle: "Get personalized insights based on your medical profile.",
      gradientColors: [Color(0xFF027BCE), Color(0xFF6A11CB)],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SafeArea(
        child: Stack(
          children: [
            // PageView with slides
            PageView.builder(
              controller: _controller,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: _slides.length,
              itemBuilder: (context, index) {
                return OnboardingContent(
                  key: ValueKey(index),
                  slide: _slides[index],
                  pageIndex: index,
                );
              },
            ),

            // Bottom controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                decoration: BoxDecoration(
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Page indicators (dots)
                    FadeIn(
                      duration: const Duration(milliseconds: 400),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slides.length,
                          (index) => _buildIndicator(index),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Next/Get Started button
                    FadeInUp(
                      duration: const Duration(milliseconds: 500),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _onButtonPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            _currentPage == _slides.length - 1
                                ? "Get Started"
                                : "Next",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Skip button (only show on first 2 pages)
                    if (_currentPage < _slides.length - 1)
                      FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        child: TextButton(
                          onPressed: _finishOnboarding,
                          child: Text(
                            "Skip",
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.textLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildIndicator(int index) {
    final isActive = _currentPage == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  void _onButtonPressed() {
    if (_currentPage < _slides.length - 1) {
      // Go to next page
      _controller.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );

    } else {
      // Finish onboarding
      _finishOnboarding();
    }
  }

  void _finishOnboarding() async {
    // Save onboarding completion flag
    // This will trigger AuthGate to switch to EnhancedLoginScreen automatically
    final box = Hive.box('settings');
    await box.put('onboarding_complete', true);

    if(mounted){
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const EnhancedLoginScreen()),
      );
    }

    // No need to push EnhancedLoginScreen manually!
    // AuthGate is watching the 'settings' box or will rebuild when this flag changes.
    // Actually, AuthGate uses Hive.box('settings').get('onboarding_complete') in its build method.
    // To ensure a rebuild, we should ideally use a ValueListenableBuilder or just rely on the fact
    // that the parent will rebuild if we're using a state management solution that tracks Hive.
    // In our case, AuthGate is a StatefulWidget. We should make it reactive to Hive changes.
  }
}

// Data model for onboarding slides
class _OnboardingSlide {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;

  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
  });
}
