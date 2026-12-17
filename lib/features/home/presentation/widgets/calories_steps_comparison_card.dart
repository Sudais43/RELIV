import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';

List<String> weekDayLabels({DateTime? anchor}) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final now = anchor ?? DateTime.now();
  return List.generate(7, (i) {
    final day = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: 6 - i));
    return names[day.weekday - 1];
  });
}

/// Calories vs Steps weekly comparison with goal completion ring.
class CaloriesStepsComparisonCard extends StatelessWidget {
  final List<int> weeklySteps;
  final List<int> weeklyCalories;
  final int stepsGoal;
  final int caloriesGoal;
  final List<String>? dayLabels;

  const CaloriesStepsComparisonCard({
    super.key,
    required this.weeklySteps,
    required this.weeklyCalories,
    required this.stepsGoal,
    required this.caloriesGoal,
    this.dayLabels,
  });

  static const _stepsColor = Color(0xFF10B981);
  static const _caloriesColor = Color(0xFFF59E0B);

  double get _weeklyCompletion {
    if (weeklySteps.isEmpty) return 0;
    var total = 0.0;
    for (var i = 0; i < weeklySteps.length; i++) {
      final stepPct = stepsGoal > 0 ? weeklySteps[i] / stepsGoal : 0;
      final calPct =
          caloriesGoal > 0 ? weeklyCalories[i] / caloriesGoal : 0;
      total += ((stepPct + calPct) / 2).clamp(0.0, 1.0);
    }
    return total / weeklySteps.length;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final labels = dayLabels ?? weekDayLabels();
    final steps = weeklySteps.length >= 7
        ? weeklySteps
        : [...weeklySteps, ...List.filled(7 - weeklySteps.length, 0)];
    final calories = weeklyCalories.length >= 7
        ? weeklyCalories
        : [...weeklyCalories, ...List.filled(7 - weeklyCalories.length, 0)];
    final completion = _weeklyCompletion;
    final completionPct = (completion * 100).round();

    final maxSteps = steps.fold<int>(0, (a, b) => a > b ? a : b);
    final maxCals = calories.fold<int>(0, (a, b) => a > b ? a : b);
    final stepsCap = (maxSteps > stepsGoal ? maxSteps : stepsGoal).toDouble();
    final calsCap =
        (maxCals > caloriesGoal ? maxCals : caloriesGoal).toDouble();

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.surface,
              palette.primary.withValues(alpha: 0.04),
            ],
          ),
          border: Border.all(color: palette.surfaceVariant.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      'Calories vs Steps',
                      style: AppTheme.subHeader(context: context).copyWith(
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.end,
                      children: const [
                        _LegendDot(color: _stepsColor, label: 'Steps'),
                        _LegendDot(color: _caloriesColor, label: 'Calories'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stacked = constraints.maxWidth < 340;
                  final chart = SizedBox(
                    height: stacked ? 200 : 190,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 100,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, _) {
                                final i = value.toInt();
                                if (i < 0 || i >= labels.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    labels[i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: palette.textSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: List.generate(7, (i) {
                          final stepsNorm = stepsCap > 0
                              ? (steps[i] / stepsCap * 100).clamp(4.0, 100.0)
                              : 4.0;
                          final calsNorm = calsCap > 0
                              ? (calories[i] / calsCap * 100).clamp(4.0, 100.0)
                              : 4.0;
                          return BarChartGroupData(
                            x: i,
                            barsSpace: 4,
                            barRods: [
                              BarChartRodData(
                                toY: stepsNorm,
                                color: _stepsColor,
                                width: stacked ? 8 : 10,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                              BarChartRodData(
                                toY: calsNorm,
                                color: _caloriesColor,
                                width: stacked ? 8 : 10,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  );

                  final ring = _WeeklyGoalRing(
                    completion: completion,
                    completionPct: completionPct,
                    palette: palette,
                  );

                  if (stacked) {
                    return Column(
                      children: [
                        chart,
                        const SizedBox(height: 20),
                        ring,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: ring),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyGoalRing extends StatelessWidget {
  final double completion;
  final int completionPct;
  final dynamic palette;

  const _WeeklyGoalRing({
    required this.completion,
    required this.completionPct,
    required this.palette,
  });

  static const _stepsColor = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Weekly Goal\nCompletion',
          textAlign: TextAlign.center,
          style: AppTheme.body(context: context).copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 108,
          height: 108,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 108,
                height: 108,
                child: CircularProgressIndicator(
                  value: completion.clamp(0.0, 1.0),
                  strokeWidth: 11,
                  backgroundColor: _stepsColor.withValues(alpha: 0.15),
                  valueColor: const AlwaysStoppedAnimation(_stepsColor),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$completionPct%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _stepsColor,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Goal Completed',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          color: palette.textSecondary,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.colors(context).textSecondary,
          ),
        ),
      ],
    );
  }
}

class HealthGoalMetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String subtitle;
  final double? progress;

  const HealthGoalMetricCard({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.subtitle,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.08),
              palette.surface,
            ],
          ),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: AppTheme.subHeader(context: context).copyWith(
                    fontSize: 17,
                    color: color,
                  ),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, color: palette.textTertiary),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (progress != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress!.clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: color.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation(color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
