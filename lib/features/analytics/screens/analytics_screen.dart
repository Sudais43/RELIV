import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../activity/models/activity_model.dart';
import '../../nutrition/models/food_model.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Calculate total food calories for today
  double _calculateTodayFoodCalories(List<FoodLog> foods) {
    final now = DateTime.now();
    return foods
        .where((f) => _isSameDay(f.timestamp, now))
        .fold<double>(0, (sum, f) => sum + (f.calories ?? 0));
  }

  /// Calculate total activity burn for today
  double _calculateTodayActivityBurn(List<ActivityLog> activities) {
    final now = DateTime.now();
    return activities
        .where((a) => _isSameDay(a.timestamp, now))
        .fold<double>(0, (sum, a) => sum + (a.caloriesBurned ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final foodBox = Hive.box<FoodLog>('food_logs');
    final activityBox = Hive.box<ActivityLog>('activity_logs');
    final palette = AppTheme.colors(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Health Insights',
                    style: AppTheme.header(context: context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AI-driven analysis of your health patterns',
                    style: AppTheme.body(context: context).copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Health Score Card
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 100),
              child: const _HealthScoreCard(),
            ),

            const SizedBox(height: 32),

            // Chart 1: Calorie Balance (Bar Chart)
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 200),
              child: ValueListenableBuilder(
                valueListenable: foodBox.listenable(),
                builder: (context, Box<FoodLog> fBox, _) {
                  return ValueListenableBuilder(
                    valueListenable: activityBox.listenable(),
                    builder: (context, Box<ActivityLog> aBox, __) {
                      final foods = fBox.values.toList();
                      final activities = aBox.values.toList();

                      final totalFood = _calculateTodayFoodCalories(foods);
                      final totalBurn = _calculateTodayActivityBurn(activities);

                      final hasData = totalFood > 0 || totalBurn > 0;
                      final maxY = [totalFood, totalBurn, 100.0].reduce((a, b) => a > b ? a : b);

                      return _InsightCard(
                        title: 'Fuel vs. Burn',
                        subtitle: 'Today\'s calorie balance',
                        icon: Icons.local_fire_department,
                        iconColor: palette.foodColor,
                        explanation: 'Maintaining a balance between intake and activity is key to metabolic health.',
                        child: Column(
                          children: [
                            if (!hasData)
                              _buildNoData(palette)
                            else
                              SizedBox(
                                height: 200,
                                child: BarChart(
                                  BarChartData(
                                    alignment: BarChartAlignment.center,
                                    maxY: maxY * 1.2,
                                    barGroups: [
                                      BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: totalFood, color: palette.foodColor, width: 30, borderRadius: BorderRadius.circular(6))]),
                                      BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: totalBurn, color: palette.activityColor, width: 30, borderRadius: BorderRadius.circular(6))]),
                                    ],
                                    titlesData: FlTitlesData(
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, _) => Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: Text(value == 0 ? 'Intake' : 'Burn', style: TextStyle(fontSize: 12, color: palette.textSecondary)),
                                          ),
                                        ),
                                      ),
                                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                    ),
                                    gridData: const FlGridData(show: false),
                                    borderData: FlBorderData(show: false),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _StatCard(
                                  label: 'Food',
                                  value: '${totalFood.toInt()} kcal',
                                  color: palette.foodColor,
                                  icon: Icons.restaurant,
                                ),
                                _StatCard(
                                  label: 'Burn',
                                  value: '${totalBurn.toInt()} kcal',
                                  color: palette.activityColor,
                                  icon: Icons.local_fire_department,
                                ),
                                _StatCard(
                                  label: 'Net',
                                  value: '${(totalFood - totalBurn).toInt()} kcal',
                                  color: palette.primary,
                                  icon: Icons.analytics,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(label, style: AppTheme.body(context: context).copyWith(fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: AppTheme.body(context: context).copyWith(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
        ],
      ),
    );
  }
}

class _HealthScoreCard extends StatelessWidget {
  const _HealthScoreCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: 0.82,
                    strokeWidth: 8,
                    backgroundColor: palette.primary.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                  ),
                ),
                Text(
                  '82',
                  style: AppTheme.header(context: context).copyWith(
                    color: palette.primary,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Health Score', style: AppTheme.subHeader(context: context)),
                  const SizedBox(height: 4),
                  Text(
                    'Your health is in excellent shape today! Your consistency is paying off.',
                    style: AppTheme.body(context: context).copyWith(
                      color: palette.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final String explanation;
  final Widget child;

  const _InsightCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.explanation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
                    Text(subtitle, style: AppTheme.body(context: context).copyWith(
                      color: palette.textSecondary,
                      fontSize: 12,
                    )),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            child,
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline, size: 16, color: palette.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      explanation,
                      style: AppTheme.body(context: context).copyWith(
                        color: palette.textSecondary,
                        fontStyle: FontStyle.italic,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildNoData(palette) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.bar_chart, size: 48, color: palette.textTertiary.withValues(alpha: 0.3)),
          const SizedBox(height: 8),
          Text('No data yet', style: TextStyle(color: palette.textTertiary)),
        ],
      ),
    ),
  );
}
