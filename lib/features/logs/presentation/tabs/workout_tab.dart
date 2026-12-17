import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:reliv/features/logs/presentation/provider/workout_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../workout/data/models/workout_model.dart';
import '../../../workout/data/models/workout_log_model.dart';
import '../../../workout/presentation/widgets/workout_card.dart';
import '../../../workout/presentation/screens/active_workout_screen.dart';
import '../../../workout/presentation/screens/create_workout_screen.dart';
import '../widgets/add_exercise_sheet.dart';

class WorkoutTab extends StatefulWidget {
  const WorkoutTab({super.key});

  @override
  State<WorkoutTab> createState() => _WorkoutTabState();
}

class _WorkoutTabState extends State<WorkoutTab> {
  int _selectedIndex = 0; // 0 = Today, 1 = Plans

  void _startWorkout(WorkoutPlan plan) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ActiveWorkoutScreen(plan: plan)),
    );
  }

  void _deleteWorkoutPlan(WorkoutPlan plan) {
    final palette = AppTheme.colors(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        title: Text('Delete Workout Plan?', style: TextStyle(color: palette.textPrimary)),
        content: Text('Are you sure you want to delete "${plan.title}"?', style: TextStyle(color: palette.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: palette.textSecondary))),
          TextButton(
            onPressed: () async {
              await plan.delete();
              if (mounted) Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: palette.error)),
          ),
        ],
      ),
    );
  }

  void _showAddExerciseSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExerciseSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF2962FF),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          if (_selectedIndex == 0) {
            _showAddExerciseSheet();
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CreateWorkoutScreen()),
            );
          }
        },
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Workouts & Activity',
                    style: AppTheme.header(context: context).copyWith(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track your fitness journey',
                    style: AppTheme.body(context: context).copyWith(color: palette.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.textTertiary.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildToggleButton(
                            context,
                            label: 'Today',
                            isSelected: _selectedIndex == 0,
                            onTap: () => setState(() => _selectedIndex = 0),
                          ),
                        ),
                        Expanded(
                          child: _buildToggleButton(
                            context,
                            label: 'Plans',
                            isSelected: _selectedIndex == 1,
                            onTap: () => setState(() => _selectedIndex = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_selectedIndex == 0)
            _buildTodayView(context, palette)
          else
            _buildPlansView(context, palette),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }

  Widget _buildToggleButton(BuildContext context, {required String label, required bool isSelected, required VoidCallback onTap}) {
    final palette = AppTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? palette.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : palette.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTodayView(BuildContext context, dynamic palette) {
    return SliverToBoxAdapter(
      child: Consumer<WorkoutProvider>(
        builder: (context, provider, _) {
          final today = DateTime.now();
          // FIXED: Use provider.workoutLogs instead of activityLogs
          final logs = provider.workoutLogs
              .where((log) => log.timestamp.year == today.year && log.timestamp.month == today.month && log.timestamp.day == today.day)
              .toList();

          int totalDuration = 0;
          int totalCalories = 0;

          for (var log in logs) {
            totalDuration += log.durationMinutes;
            totalCalories += log.caloriesBurned;
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildSummaryCard(context, Icons.timer, 'Duration', '${totalDuration}m', Colors.blue)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildSummaryCard(context, Icons.local_fire_department, 'Calories', '$totalCalories', Colors.orange)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildSummaryCard(context, Icons.fitness_center, 'Exercises', '${logs.length}', Colors.green)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Today\'s Activity', style: AppTheme.header(context: context).copyWith(fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              if (logs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(Icons.fitness_center, size: 48, color: palette.textTertiary.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text('No exercises logged today', style: TextStyle(color: palette.textSecondary)),
                          TextButton(onPressed: _showAddExerciseSheet, child: const Text('Log your first exercise')),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...logs.map((log) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.fitness_center, color: Colors.blue),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(log.exerciseName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text('${log.durationMinutes} min • ${log.caloriesBurned} kcal', style: TextStyle(color: palette.textSecondary, fontSize: 13)),
                                  const SizedBox(width: 8),
                                  if (log.isSynced)
                                    Icon(Icons.cloud_done, size: 14, color: palette.success)
                                  else
                                    Icon(Icons.cloud_off, size: 14, color: palette.warning),
                                ],
                              ),
                              if (log.sets != null && log.reps != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('${log.sets} sets x ${log.reps} reps ${log.weight != null ? '@ ${log.weight}kg' : ''}', style: TextStyle(color: palette.textTertiary, fontSize: 12)),
                                ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert, color: palette.textSecondary, size: 20),
                          onSelected: (value) {
                            if (value == 'delete') {
                              _deleteExercise(log);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(children: [Icon(Icons.delete, size: 18, color: palette.error), const SizedBox(width: 8), const Text('Delete')]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPlansView(BuildContext context, dynamic palette) {
    return SliverToBoxAdapter(
      child: FutureBuilder(
        future: Hive.openBox<WorkoutPlan>('workout_plans'),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          return ValueListenableBuilder(
            valueListenable: snapshot.data!.listenable(),
            builder: (context, Box<WorkoutPlan> box, _) {
              final plans = box.values.toList();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: plans.map((plan) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: WorkoutCard(
                      plan: plan,
                      onTap: () => _startWorkout(plan),
                      onStart: () => _startWorkout(plan),
                      onEdit: () {}, 
                      onDelete: () => _deleteWorkoutPlan(plan),
                    ),
                  )).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, IconData icon, String label, String value, Color color) {
    final palette = AppTheme.colors(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: palette.textSecondary)),
        ],
      ),
    );
  }

  void _deleteExercise(WorkoutLog log) {
    final palette = AppTheme.colors(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        title: Text('Delete Exercise', style: TextStyle(color: palette.textPrimary)),
        content: Text('Are you sure you want to delete "${log.exerciseName}"?', style: TextStyle(color: palette.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: palette.textSecondary))),
          TextButton(
            onPressed: () async {
              // FIXED: Changed deleteActivityLog to deleteWorkoutLog
              await context.read<WorkoutProvider>().deleteWorkoutLog(log);
              if (mounted) Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: palette.error)),
          ),
        ],
      ),
    );
  }
}
