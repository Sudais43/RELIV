import 'package:material_ui/material_ui.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../../nutrition/data/models/food_model.dart';
import '../../../workout/data/models/workout_log_model.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress & Goals"),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Weekly Overview", style: AppTheme.header()),
              const SizedBox(height: 20),
            
            // Calorie Chart
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text("Calories This Week", style: AppTheme.subHeader()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: ValueListenableBuilder<Box<FoodLog>>(
                        valueListenable: UserHive.box<FoodLog>('food_logs').listenable(),
                        builder: (context, box, _) {
                          return _buildCalorieChart(box);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Activity Duration Chart
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.directions_run, color: Colors.red),
                        const SizedBox(width: 8),
                        Text("Activity Minutes", style: AppTheme.subHeader()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 200,
                      child: ValueListenableBuilder<Box<WorkoutLog>>(
                        valueListenable: UserHive.box<WorkoutLog>('workout_logs').listenable(),
                        builder: (context, box, _) {
                          return _buildActivityChart(box);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Weekly Stats Summary
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    ValueListenableBuilder<Box<FoodLog>>(
                      valueListenable: UserHive.box<FoodLog>('food_logs').listenable(),
                      builder: (context, box, _) {
                        final totalCals = _getTotalCalories(box);
                        return _StatRow(
                          icon: Icons.restaurant,
                          label: "Total Meals",
                          value: "${box.length}",
                          color: Colors.blue,
                          subtitle: "$totalCals cal",
                        );
                      },
                    ),
                    const Divider(height: 32),
                    ValueListenableBuilder<Box<WorkoutLog>>(
                      valueListenable: UserHive.box<WorkoutLog>('workout_logs').listenable(),
                      builder: (context, box, _) {
                        final totalMins = _getTotalMinutes(box);
                        final totalBurned = _getTotalBurned(box);
                        return _StatRow(
                          icon: Icons.fitness_center,
                          label: "Total Workouts",
                          value: "${box.length}",
                          color: Colors.red,
                          subtitle: "$totalMins mins • $totalBurned cal burned",
                        );
                      },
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

  Widget _buildCalorieChart(Box<FoodLog> box) {
    if (box.isEmpty) {
      return const Center(child: Text("No data yet. Start logging meals!"));
    }

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    
    // Get last 7 days of data
    final weeklyData = <String, int>{};
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = "${date.month}/${date.day}";
      weeklyData[key] = 0;
    }

    for (var log in box.values) {
      if (log.timestamp.isAfter(weekAgo)) {
        final key = "${log.timestamp.month}/${log.timestamp.day}";
        if (weeklyData.containsKey(key) && log.calories != null) {
          weeklyData[key] = weeklyData[key]! + log.calories!;
        }
      }
    }

    final spots = weeklyData.entries.map((e) {
      final index = weeklyData.keys.toList().indexOf(e.key);
      return FlSpot(index.toDouble(), e.value.toDouble());
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < weeklyData.length) {
                  return Text(
                    weeklyData.keys.toList()[value.toInt()].split('/')[1],
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.orange,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.orange.withValues(alpha: 0.2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityChart(Box<WorkoutLog> box) {
    if (box.isEmpty) {
      return const Center(child: Text("No data yet. Start logging workouts!"));
    }

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    
    final weeklyData = <String, int>{};
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = "${date.month}/${date.day}";
      weeklyData[key] = 0;
    }

    for (var log in box.values) {
      if (log.timestamp.isAfter(weekAgo)) {
        final key = "${log.timestamp.month}/${log.timestamp.day}";
        if (weeklyData.containsKey(key)) {
          weeklyData[key] = weeklyData[key]! + log.durationMinutes;
        }
      }
    }

    final barGroups = weeklyData.entries.map((e) {
      final index = weeklyData.keys.toList().indexOf(e.key);
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: e.value.toDouble(),
            color: Colors.red,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
        ],
      );
    }).toList();

    return BarChart(
      BarChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < weeklyData.length) {
                  return Text(
                    weeklyData.keys.toList()[value.toInt()].split('/')[1],
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
    );
  }

  int _getTotalCalories(Box<FoodLog> box) {
    return box.values.fold(0, (sum, log) => sum + (log.calories ?? 0));
  }

  int _getTotalMinutes(Box<WorkoutLog> box) {
    return box.values.fold(0, (sum, log) => sum + log.durationMinutes);
  }

  int _getTotalBurned(Box<WorkoutLog> box) {
    return box.values.fold(0, (sum, log) => sum + log.caloriesBurned);
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? subtitle;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTheme.body().copyWith(color: Colors.grey)),
              const SizedBox(height: 4),
              Text(value, style: AppTheme.subHeader()),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: AppTheme.body().copyWith(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
