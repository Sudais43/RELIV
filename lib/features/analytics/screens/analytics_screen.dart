import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:reliv/features/ai/services/chat_service.dart';
import 'package:reliv/features/analytics/widgets/ai_assistant_card.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_system.dart';
import '../../../core/widgets/glass_card.dart';
import '../../activity/models/activity_model.dart';
import '../../medication/models/medication_model.dart';
import '../../nutrition/models/food_model.dart';
import '../../workout/models/workout_log_model.dart';
import '../../profile/provider/profile_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late Future<String> _analyticsFuture;

  @override
  initState() {
    super.initState();
    _analyticsFuture = ChatService().getDailyAnalytics();
  }
 
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Calculate total food calories for today
  double _calculateTodayFoodCalories(List<FoodLog> foods) {
    final now = DateTime.now();
    return foods
        .where((f) => _isSameDay(f.timestamp, now))
        .fold<double>(0, (sum, f) => sum + (f.calories ?? 0));
  }

  /// Calculate total burn (Activity + Workout) for today
  double _calculateTodayBurn(
    List<ActivityLog> activities,
    List<WorkoutLog> workouts,
  ) {
    final now = DateTime.now();
    final activityBurn = activities
        .where((a) => _isSameDay(a.timestamp, now))
        .fold<double>(0, (sum, a) => sum + (a.caloriesBurned ?? 0));

    final workoutBurn = workouts
        .where((w) => _isSameDay(w.timestamp, now))
        .fold<double>(0, (sum, w) => sum + (w.caloriesBurned));

    return activityBurn + workoutBurn;
  }

  /// Calculate medication adherence (mock for now, should check logs)
  double _calculateMedicationAdherence(List<Medication> medications) {
    if (medications.isEmpty) return 1.0;
    // For MVP: if they have medications, assume 85% adherence unless we have a 'taken' log
    return 0.85;
  }

  @override
  Widget build(BuildContext context) {
    final foodBox = Hive.box<FoodLog>('food_logs');
    final activityBox = Hive.box<ActivityLog>('activity_logs');
    final workoutBox = Hive.box<WorkoutLog>('workout_logs');
    final medBox = Hive.box<Medication>('medications');
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(),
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
                      style: AppTheme.body(
                        context: context,
                      ).copyWith(color: palette.textSecondary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Resonance Orb (Sentient Health Visualization)
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 100),
                child: _HealthScoreCard(
                  todayFood: _calculateTodayFoodCalories(
                    foodBox.values.toList(),
                  ),
                  todayBurn: _calculateTodayBurn(
                    activityBox.values.toList(),
                    workoutBox.values.toList(),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 200),
                child: AIAssistantCard(analyticsFuture: _analyticsFuture),
              ),

              // Chart 1: Calorie Balance (Bar Chart)
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 200),
                child: ValueListenableBuilder(
                  valueListenable: foodBox.listenable(),
                  builder: (context, Box<FoodLog> fBox, _) {
                    return ValueListenableBuilder(
                      valueListenable: activityBox.listenable(),
                      builder: (context, Box<ActivityLog> aBox, _) {
                        return ValueListenableBuilder(
                          valueListenable: workoutBox.listenable(),
                          builder: (context, Box<WorkoutLog> wBox, _) {
                            final foods = fBox.values.toList();
                            final activities = aBox.values.toList();
                            final workouts = wBox.values.toList();

                            final totalFood = _calculateTodayFoodCalories(
                              foods,
                            );
                            final totalBurn = _calculateTodayBurn(
                              activities,
                              workouts,
                            );

                            final hasData = totalFood > 0 || totalBurn > 0;
                            final maxY = [
                              totalFood,
                              totalBurn,
                              100.0,
                            ].reduce((a, b) => a > b ? a : b);

                            return _InsightCard(
                              title: 'Fuel vs. Burn',
                              subtitle: 'Today\'s calorie balance',
                              icon: Icons.local_fire_department,
                              iconColor: palette.foodColor,
                              explanation:
                                  'Maintaining a balance between intake and activity is key to metabolic health.',
                              child: Column(
                                children: [
                                  if (!hasData)
                                    _buildNoData(palette)
                                  else
                                    SizedBox(
                                      height: 200,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // 1. The Circular Chart (Donut Style)
                                          PieChart(
                                            PieChartData(
                                              sectionsSpace:
                                                  4, // Gap between sections
                                              centerSpaceRadius:
                                                  60, // Size of the inner hole
                                              startDegreeOffset:
                                                  270, // Starts drawing from the top
                                              sections: [
                                                PieChartSectionData(
                                                  value: totalFood,
                                                  color: palette.foodColor,
                                                  // Show percentage inside the slice
                                                  title:
                                                      '${(totalFood / (totalFood + totalBurn) * 100).toInt()}%',
                                                  radius:
                                                      25, // Thickness of the ring
                                                  titleStyle: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                PieChartSectionData(
                                                  value: totalBurn,
                                                  color: palette.activityColor,
                                                  title:
                                                      '${(totalBurn / (totalFood + totalBurn) * 100).toInt()}%',
                                                  radius: 25,
                                                  titleStyle: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // 2. The Central Value Indicator
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Net Fuel',
                                                style:
                                                    AppTheme.body(
                                                      context: context,
                                                    ).copyWith(
                                                      color:
                                                          palette.textSecondary,
                                                      fontSize: 12,
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${(totalFood - totalBurn).toInt()}',
                                                style:
                                                    AppTheme.header(
                                                      context: context,
                                                    ).copyWith(
                                                      color: palette.primary,
                                                      fontSize: 24,
                                                    ),
                                              ),
                                              Text(
                                                'kcal',
                                                style:
                                                    AppTheme.body(
                                                      context: context,
                                                    ).copyWith(
                                                      color:
                                                          palette.textTertiary,
                                                      fontSize: 12,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  // SizedBox(
                                  //   height: 200,
                                  //   child: BarChart(
                                  //     BarChartData(
                                  //       alignment: BarChartAlignment.center,
                                  //       maxY: maxY * 1.2,
                                  //       barGroups: [
                                  //         BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: totalFood, color: palette.foodColor, width: 30, borderRadius: BorderRadius.circular(6))]),
                                  //         BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: totalBurn, color: palette.activityColor, width: 30, borderRadius: BorderRadius.circular(6))]),
                                  //       ],
                                  //       titlesData: FlTitlesData(
                                  //         bottomTitles: AxisTitles(
                                  //           sideTitles: SideTitles(
                                  //             showTitles: true,
                                  //             getTitlesWidget: (value, _) => Padding(
                                  //               padding: const EdgeInsets.only(top: 8),
                                  //               child: Text(value == 0 ? 'Intake' : 'Burn', style: TextStyle(fontSize: 12, color: palette.textSecondary)),
                                  //             ),
                                  //           ),
                                  //         ),
                                  //         leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  //         topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  //         rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  //       ),
                                  //       gridData: const FlGridData(show: false),
                                  //       borderData: FlBorderData(show: false),
                                  //     ),
                                  //   ),
                                  // ),
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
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
                                        value:
                                            '${(totalFood - totalBurn).toInt()} kcal',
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
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Exercise Consistency Section (7-day view)
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 300),
                child: ValueListenableBuilder(
                  valueListenable: workoutBox.listenable(),
                  builder: (context, Box<WorkoutLog> box, _) {
                    final last7Days = List.generate(
                      7,
                      (i) => DateTime.now().subtract(Duration(days: 6 - i)),
                    );
                    final workoutCounts = last7Days.map((date) {
                      return box.values
                          .where((w) => _isSameDay(w.timestamp, date))
                          .length;
                    }).toList();

                    return _InsightCard(
                      title: 'Exercise Consistency',
                      subtitle: 'Workouts over the last 7 days',
                      icon: Icons.fitness_center,
                      iconColor: palette.primary,
                      explanation:
                          'Consistency is more important than intensity for long-term health gains.',
                      child: SizedBox(
                        height: 150,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 1,
                                  getTitlesWidget: (value, meta) {
                                    if (value < 0 || value >= 7)
                                      return const SizedBox();
                                    final date = last7Days[value.toInt()];
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        [
                                          'M',
                                          'T',
                                          'W',
                                          'T',
                                          'F',
                                          'S',
                                          'S',
                                        ][date.weekday - 1],
                                        style: TextStyle(
                                          color: palette.textSecondary,
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: List.generate(
                                  7,
                                  (i) => FlSpot(
                                    i.toDouble(),
                                    workoutCounts[i].toDouble(),
                                  ),
                                ),
                                isCurved: true,
                                color: palette.primary,
                                barWidth: 4,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: true),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: palette.primary.withValues(alpha: 0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Medication Adherence Card (Mock data for now)
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 400),
                child: ValueListenableBuilder(
                  valueListenable: medBox.listenable(),
                  builder: (context, Box<Medication> box, _) {
                    final medications = box.values.toList();
                    final adherence = _calculateMedicationAdherence(
                      medications,
                    );

                    return _InsightCard(
                      title: 'Medication Adherence',
                      subtitle: 'Consistency in your treatment plan',
                      icon: Icons.medication,
                      iconColor: Colors.blue,
                      explanation:
                          'Taking medications as prescribed is vital for effective management of health conditions.',
                      child: Column(
                        children: [
                          if (medications.isEmpty)
                            _buildNoData(palette)
                          else ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${(adherence * 100).toInt()}% Adherence',
                                  style: AppTheme.subHeader(
                                    context: context,
                                  ).copyWith(color: Colors.blue),
                                ),
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: adherence,
                              backgroundColor: Colors.blue.withValues(
                                alpha: 0.1,
                              ),
                              color: Colors.blue,
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'You have ${medications.length} active medications tracked.',
                              style: AppTheme.body(context: context).copyWith(
                                color: palette.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            style: AppTheme.body(context: context).copyWith(fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.body(
              context: context,
            ).copyWith(fontWeight: FontWeight.bold, color: color, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _HealthScoreCard extends StatelessWidget {
  final double todayFood;
  final double todayBurn;

  const _HealthScoreCard({required this.todayFood, required this.todayBurn});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final profile = context.watch<ProfileProvider>().profile;

    double score = 60;
    if (todayFood > 0) score += 10;
    if (todayBurn > 0) score += 15;
    if (profile != null) score += 10;
    if (todayFood > 1500 && todayFood < 2500) score += 5;

    score = score.clamp(0, 100);

    String message =
        "Keep logging your activities to get a more accurate score!";
    if (score > 90) {
      message = "Outstanding! Your health habits are exemplary today.";
    } else if (score > 80) {
      message = "Great job! You're staying consistent with your goals.";
    } else if (score > 70) {
      message = "Good progress. Try to log all your meals for better insights.";
    }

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
                    value: score / 100,
                    strokeWidth: 8,
                    backgroundColor: palette.primary.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                  ),
                ),
                Text(
                  score.toInt().toString(),
                  style: AppTheme.header(
                    context: context,
                  ).copyWith(color: palette.primary, fontSize: 24),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Health Score',
                    style: AppTheme.subHeader(context: context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: AppTheme.body(
                      context: context,
                    ).copyWith(color: palette.textSecondary, fontSize: 13),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.subHeader(
                          context: context,
                        ).copyWith(fontSize: 16),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(
                          context: context,
                        ).copyWith(color: palette.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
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
                  Icon(
                    Icons.lightbulb_outline,
                    size: 16,
                    color: palette.primary,
                  ),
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

class _FuelBurnInsightCard extends StatelessWidget {
  final double totalFood;
  final double totalBurn;
  final int protein;
  final int carbs;
  final int fat;

  const _FuelBurnInsightCard({
    required this.totalFood,
    required this.totalBurn,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    const fuelColor = Color(0xFFFF7A59);
    const burnColor = Color(0xFF2EC5FF);
    final total = totalFood + totalBurn;
    final fuelRatio = total <= 0 ? 0.0 : (totalFood / total).clamp(0.0, 1.0);
    final burnRatio = total <= 0 ? 0.0 : (totalBurn / total).clamp(0.0, 1.0);
    final net = (totalFood - totalBurn).round();
    final netColor = net >= 0 ? fuelColor : burnColor;
    final hasData = total > 0;

    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: fuelColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_fire_department, color: fuelColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fuel vs. Burn',
                        style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
                      ),
                      Text(
                        'Today\'s calorie balance',
                        style: AppTheme.body(context: context).copyWith(
                          color: palette.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _NetBalanceChip(net: net, color: netColor),
              ],
            ),
            const SizedBox(height: 20),
            if (!hasData)
              _buildNoData(palette)
            else
              Row(
                children: [
                  _FuelBurnRings(
                    fuelRatio: fuelRatio,
                    burnRatio: burnRatio,
                    fuelColor: fuelColor,
                    burnColor: burnColor,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Fuel', style: AppTheme.caption(context: context).copyWith(color: palette.textSecondary)),
                        const SizedBox(height: 4),
                        Text(
                          '${totalFood.toInt()} kcal',
                          style: AppTheme.header(context: context).copyWith(
                            fontSize: 22,
                            color: fuelColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Burn', style: AppTheme.caption(context: context).copyWith(color: palette.textSecondary)),
                        const SizedBox(height: 4),
                        Text(
                          '${totalBurn.toInt()} kcal',
                          style: AppTheme.header(context: context).copyWith(
                            fontSize: 22,
                            color: burnColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Net Balance',
                          style: AppTheme.caption(context: context).copyWith(color: palette.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${net >= 0 ? '+' : ''}$net kcal',
                          style: AppTheme.subHeader(context: context).copyWith(
                            color: netColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MacroMiniBar(
                    label: 'Protein',
                    value: protein,
                    goal: 150,
                    color: fuelColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MacroMiniBar(
                    label: 'Carbs',
                    value: carbs,
                    goal: 200,
                    color: const Color(0xFF6FD29D),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MacroMiniBar(
                    label: 'Fat',
                    value: fat,
                    goal: 65,
                    color: const Color(0xFFFFC56E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FuelBurnRings extends StatelessWidget {
  final double fuelRatio;
  final double burnRatio;
  final Color fuelColor;
  final Color burnColor;

  const _FuelBurnRings({
    required this.fuelRatio,
    required this.burnRatio,
    required this.fuelColor,
    required this.burnColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fuelRatio),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return CircularProgressIndicator(
                value: value,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                backgroundColor: fuelColor.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(fuelColor),
              );
            },
          ),
          SizedBox(
            width: 96,
            height: 96,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: burnRatio),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return CircularProgressIndicator(
                  value: value,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  backgroundColor: burnColor.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(burnColor),
                );
              },
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Fuel', style: AppTheme.caption(context: context)),
              const SizedBox(height: 4),
              Text(
                '${(fuelRatio * 100).round()}%',
                style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroMiniBar extends StatelessWidget {
  final String label;
  final int value;
  final int goal;
  final Color color;

  const _MacroMiniBar({
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final progress = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.caption(context: context).copyWith(color: palette.textSecondary)),
        const SizedBox(height: 6),
        Text(
          '${value}g',
          style: AppTheme.subHeader(context: context).copyWith(fontSize: 14, color: color),
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return LinearProgressIndicator(
              value: value,
              backgroundColor: color.withValues(alpha: 0.12),
              color: color,
              minHeight: 5,
              borderRadius: BorderRadius.circular(4),
            );
          },
        ),
      ],
    );
  }
}

class _NetBalanceChip extends StatelessWidget {
  final int net;
  final Color color;

  const _NetBalanceChip({
    required this.net,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final sign = net >= 0 ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        '$sign$net',
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

Widget _buildNoData(ColorPalette palette) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.bar_chart,
            size: 48,
            color: palette.textTertiary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 8),
          Text('No data yet', style: TextStyle(color: palette.textTertiary)),
        ],
      ),
    ),
  );
}
