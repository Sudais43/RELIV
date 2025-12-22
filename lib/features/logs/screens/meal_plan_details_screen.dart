import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/theme/app_theme.dart';

class MealPlanDetailsScreen extends StatelessWidget {
  final String title;
  final String description;
  final String tag;
  final String calories;
  final int meals;
  final IconData icon;
  final Color color;
  final List<String>? sampleMeals;

  const MealPlanDetailsScreen({
    super.key,
    required this.title,
    required this.description,
    required this.tag,
    required this.calories,
    required this.meals,
    required this.icon,
    required this.color,
    this.sampleMeals,
  });

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZoomIn(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: const Text(
                      'Plan Started!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: const Text(
                      'Good luck on your journey! We\'ll help you track your progress.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close dialog
                          Navigator.pop(context); // Close screen
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2962FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Let\'s Go!'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Simple confetti-like effect using AnimateDo
            Positioned(
              top: -50,
              child: ElasticIn(
                child: const Icon(Icons.star, color: Colors.amber, size: 40),
              ),
            ),
            Positioned(
              top: -20,
              left: 20,
              child: ElasticIn(
                delay: const Duration(milliseconds: 100),
                child: const Icon(Icons.star, color: Colors.blue, size: 30),
              ),
            ),
            Positioned(
              top: -20,
              right: 20,
              child: ElasticIn(
                delay: const Duration(milliseconds: 200),
                child: const Icon(Icons.star, color: Colors.pink, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.background,
      body: Container(
        decoration: BoxDecoration(

        ),
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: color,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: color,
                child: Center(
                  child: Icon(icon, size: 80, color: Colors.white.withValues(alpha: 0.5)),
                ),
              ),
              title: Text(title, style: const TextStyle(color: Colors.white)),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.local_fire_department, size: 16, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text('$calories kcal', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    style: AppTheme.body(context: context).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'What\'s Included',
                    style: AppTheme.header(context: context).copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  if (sampleMeals != null && sampleMeals!.isNotEmpty)
                    ...sampleMeals!.map((meal) => _buildFeatureItem(context, Icons.restaurant, meal))
                  else ...[
                    _buildFeatureItem(context, Icons.restaurant_menu, '$meals balanced meals per day'),
                    _buildFeatureItem(context, Icons.shopping_basket, 'Weekly grocery list'),
                    _buildFeatureItem(context, Icons.analytics, 'Progress tracking'),
                    _buildFeatureItem(context, Icons.chat_bubble_outline, 'Nutritionist support'),
                  ],
                  
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _showSuccessDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: color.withValues(alpha: 0.4),
                      ),
                      child: const Text(
                        'Start This Plan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: Colors.grey[700]),
          ),
          const SizedBox(width: 16),
          Text(text, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}
