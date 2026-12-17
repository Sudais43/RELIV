import 'package:material_ui/material_ui.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/theme/color_system.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../../workout/data/models/workout_log_model.dart';
import '../../../nutrition/data/models/food_model.dart';
import '../../../../core/presentation/theme/anim.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final foodBox = UserHive.box<FoodLog>('food_logs');
    final workoutBox = UserHive.box<WorkoutLog>('workout_logs');

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ValueListenableBuilder(
        valueListenable: foodBox.listenable(),
        builder: (context, foodListenable, _) {
          final foods = foodBox.values.toList();

          return ValueListenableBuilder(
            valueListenable: workoutBox.listenable(),
            builder: (context, workoutListenable, child) {
              final workouts = workoutBox.values.toList();

              final weeklyData = _buildWeeklySeries(foods, workouts);
              final macroData = _estimateMacros(foods);

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInDown(
                      duration: Anim.normal,
                      child: Text('Insights', style: AppTheme.header()),
                    ),
                    const SizedBox(height: 16),
                    FadeInUp(
                      delay: Anim.fast,
                      child: GlassCard(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Weekly Calories', style: AppTheme.subHeader()),
                              const SizedBox(height: 12),
                              Text(
                                'Intake vs burn for the last 7 days. Keep logging those biryani plates and walks to see the trends.',
                                style: AppTheme.body(color: ColorSystem.light.textSecondary),
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                height: 280,
                                child: AnimatedSwitcher(
                                  duration: Anim.normal,
                                  switchInCurve: Anim.curve,
                                  switchOutCurve: Anim.curve,
                                  child: BarChart(
                                    BarChartData(
                                      gridData: FlGridData(show: false),
                                      borderData: FlBorderData(show: false),
                                      barGroups: weeklyData.groups,
                                      titlesData: FlTitlesData(
                                        leftTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            reservedSize: 38,
                                            getTitlesWidget: (value, _) => Text(
                                              value.toInt().toString(),
                                              style: AppTheme.body().copyWith(fontSize: 11),
                                            ),
                                          ),
                                        ),
                                        bottomTitles: AxisTitles(
                                          sideTitles: SideTitles(
                                            showTitles: true,
                                            getTitlesWidget: (value, meta) {
                                              final index = value.toInt();
                                              if (index < 0 || index >= weeklyData.labels.length) {
                                                return const SizedBox.shrink();
                                              }
                                              return Padding(
                                                padding: const EdgeInsets.only(top: 6.0),
                                                child: Text(
                                                  weeklyData.labels[index],
                                                  style: AppTheme.body().copyWith(fontSize: 12),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      ),
                                      maxY: weeklyData.maxY == 0 ? 200 : weeklyData.maxY * 1.2,
                                    ),
                                    key: ValueKey('bar-${weeklyData.maxY}-${weeklyData.groups.length}'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      delay: Anim.normal,
                      child: GlassCard(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Macronutrient Estimate', style: AppTheme.subHeader()),
                              const SizedBox(height: 12),
                              Text(
                                'Estimated split based on meal type (breakfast chai vs dinner biryani). Add calories for better accuracy.',
                                style: AppTheme.body(color: ColorSystem.light.textSecondary),
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                height: 250,
                                child: AnimatedSwitcher(
                                  duration: Anim.normal,
                                  switchInCurve: Anim.curve,
                                  switchOutCurve: Anim.curve,
                                  child: PieChart(
                                    PieChartData(
                                      sectionsSpace: 6,
                                      centerSpaceRadius: 48,
                                      sections: _macroSections(macroData),
                                    ),
                                    key: ValueKey('pie-${macroData.values.fold<double>(0, (p, e) => p + e).round()}'),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _legendDot('Carbs', ColorSystem.light.warning),
                                  _legendDot('Protein', ColorSystem.light.primary),
                                  _legendDot('Fats', ColorSystem.light.error),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  _WeeklySeries _buildWeeklySeries(List<FoodLog> foods, List<WorkoutLog> workouts) {
    final now = DateTime.now();
    final labels = <String>[];
    final groups = <BarChartGroupData>[];
    double maxY = 0;

    for (int i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      labels.add(_weekdayLabel(day.weekday));

      final intake = foods
          .where((f) => _isSameDay(f.timestamp, day))
          .fold<double>(0, (prev, f) => prev + (f.calories ?? 0));
      final burn = workouts
          .where((a) => _isSameDay(a.timestamp, day))
          .fold<double>(0, (prev, a) => prev + a.caloriesBurned);

      maxY = [maxY, intake, burn].reduce((a, b) => a > b ? a : b);

      groups.add(
        BarChartGroupData(
          x: i,
          barsSpace: 8,
          barRods: [
            BarChartRodData(toY: intake, width: 10, color: AppTheme.primary, borderRadius: BorderRadius.circular(6)),
            BarChartRodData(toY: burn, width: 10, color: Colors.red, borderRadius: BorderRadius.circular(6)),
          ],
        ),
      );
    }

    return _WeeklySeries(labels: labels, groups: groups, maxY: maxY);
  }

  Map<String, double> _estimateMacros(List<FoodLog> foods) {
    double carbs = 0;
    double protein = 0;
    double fats = 0;

    for (final food in foods) {
      final cals = (food.calories ?? 200).toDouble();
      switch (food.mealType.toLowerCase()) {
        case 'breakfast':
          carbs += cals * 0.5;
          protein += cals * 0.2;
          fats += cals * 0.3;
          break;
        case 'lunch':
          carbs += cals * 0.45;
          protein += cals * 0.3;
          fats += cals * 0.25;
          break;
        case 'dinner':
          carbs += cals * 0.35;
          protein += cals * 0.4;
          fats += cals * 0.25;
          break;
        case 'snack':
          carbs += cals * 0.4;
          protein += cals * 0.2;
          fats += cals * 0.4;
          break;
        default:
          carbs += cals * 0.4;
          protein += cals * 0.3;
          fats += cals * 0.3;
      }
    }

    if (carbs + protein + fats == 0) {
      carbs = 1;
      protein = 1;
      fats = 1;
    }

    return {
      'carbs': carbs,
      'protein': protein,
      'fats': fats,
    };
  }

  List<PieChartSectionData> _macroSections(Map<String, double> macros) {
    final total = macros.values.reduce((a, b) => a + b);
    return [
      PieChartSectionData(
        value: macros['carbs']!,
        color: ColorSystem.light.warning, // Orange/Amber for carbs
        radius: 40,
        title: '${((macros['carbs']! / total) * 100).round()}%',
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
      PieChartSectionData(
        value: macros['protein']!,
        color: ColorSystem.light.primary, // Blue for protein
        radius: 42,
        title: '${((macros['protein']! / total) * 100).round()}%',
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
      PieChartSectionData(
        value: macros['fats']!,
        color: ColorSystem.light.error, // Red for fats
        radius: 38,
        title: '${((macros['fats']! / total) * 100).round()}%',
        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    ];
  }

  Widget _legendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 10, width: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: AppTheme.body()),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _weekdayLabel(int weekday) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return labels[(weekday - 1) % 7];
  }
}

class _WeeklySeries {
  final List<String> labels;
  final List<BarChartGroupData> groups;
  final double maxY;

  _WeeklySeries({required this.labels, required this.groups, required this.maxY});
}
