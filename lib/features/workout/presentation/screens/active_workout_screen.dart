import 'package:flutter/material.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:animate_do/animate_do.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../data/models/workout_log_model.dart';
import '../../data/models/workout_model.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  final WorkoutPlan plan;

  const ActiveWorkoutScreen({super.key, required this.plan});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  late List<bool> _completedStatus;
  bool _logsSaved = false;

  @override
  void initState() {
    super.initState();
    _completedStatus = List.generate(widget.plan.exercises.length, (index) => false);
  }

  int get _completedCount => _completedStatus.where((c) => c).length;
  double get _progress => _completedCount / widget.plan.exercises.length;

  void _toggleExercise(int index) {
    setState(() {
      _completedStatus[index] = !_completedStatus[index];
    });
  }

  Future<void> _logCompletedExercises() async {
    final box = UserHive.box<WorkoutLog>('workout_logs');
    final now = DateTime.now();
    final exerciseCount = widget.plan.exercises.length;

    if (exerciseCount == 0) return;

    final perExerciseDuration = (widget.plan.durationMinutes / exerciseCount).ceil();
    final perExerciseCalories = (widget.plan.caloriesBurned / exerciseCount).ceil();

    for (final exercise in widget.plan.exercises) {
      final log = WorkoutLog(
        id: const Uuid().v4(),
        exerciseName: exercise.name,
        timestamp: now,
        durationMinutes: perExerciseDuration,
        caloriesBurned: perExerciseCalories,
        sets: exercise.sets,
        reps: exercise.reps,
        weight: null,
      );

      await box.add(log);
    }
  }

  Future<void> _finishWorkout() async {
    if (_completedCount < widget.plan.exercises.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You haven\'t completed all exercises yet!')),
      );
      return;
    }

    if (!_logsSaved) {
      await _logCompletedExercises();
      _logsSaved = true;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.colors(context).surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.colors(context).surfaceVariant),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZoomIn(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.colors(context).success.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.emoji_events_rounded,
                        color: AppTheme.colors(context).success,
                        size: 64,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      'Workout Complete!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.colors(context).textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      'Great job! You\'ve completed all exercises.\n${widget.plan.caloriesBurned} kcal burned.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.colors(context).textSecondary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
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
                          backgroundColor: AppTheme.colors(context).primary,
                          foregroundColor: AppTheme.colors(context).surface,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Finish Workout',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Confetti effects
            Positioned(
              top: -40,
              left: 20,
              child: ElasticIn(
                delay: const Duration(milliseconds: 100),
                child: Icon(Icons.star, color: AppTheme.colors(context).warning, size: 40),
              ),
            ),
            Positioned(
              top: -20,
              right: 40,
              child: ElasticIn(
                delay: const Duration(milliseconds: 300),
                child: Icon(Icons.celebration, color: AppTheme.colors(context).primary, size: 40),
              ),
            ),
            Positioned(
              bottom: -20,
              left: 40,
              child: ElasticIn(
                delay: const Duration(milliseconds: 500),
                child: Icon(Icons.favorite, color: AppTheme.colors(context).error, size: 30),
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

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Back to Workouts',
          style: TextStyle(color: palette.primary, fontSize: 14),
        ),
        titleSpacing: 0,
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.plan.title,
              style: AppTheme.header(context: context).copyWith(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: palette.textTertiary),
                const SizedBox(width: 4),
                Text('${widget.plan.durationMinutes} min', style: AppTheme.caption(context: context)),
                const SizedBox(width: 16),
                Icon(Icons.local_fire_department, size: 16, color: palette.warning),
                const SizedBox(width: 4),
                Text('${widget.plan.caloriesBurned} kcal', style: AppTheme.caption(context: context)),
              ],
            ),
            const SizedBox(height: 24),
            
            // Progress Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progress', style: AppTheme.subHeader(context: context)),
                      Text(
                        '$_completedCount / ${widget.plan.exercises.length}',
                        style: TextStyle(color: AppTheme.colors(context).primary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: AppTheme.colors(context).surfaceVariant,
                    color: AppTheme.colors(context).primary,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Exercises List
            Expanded(
              child: ListView.builder(
                itemCount: widget.plan.exercises.length + 1, // +1 for Finish button space
                itemBuilder: (context, index) {
                  if (index == widget.plan.exercises.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 40),
                      child: _completedCount == widget.plan.exercises.length
                          ? FadeInUp(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppTheme.colors(context).success.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.colors(context).success),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'Workout Complete! 🎉',
                                      style: TextStyle(
                                        color: AppTheme.colors(context).success,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Great job! You\'ve completed all exercises.',
                                      style: TextStyle(color: AppTheme.colors(context).textSecondary),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _finishWorkout,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.colors(context).success,
                                          foregroundColor: AppTheme.colors(context).surface,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text('Finish Workout'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    );
                  }

                  final exercise = widget.plan.exercises[index];
                  final isCompleted = _completedStatus[index];

                  return GestureDetector(
                    onTap: () => _toggleExercise(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: isCompleted
                            ? Border.all(color: palette.success, width: 1.5)
                            : Border.all(color: Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted ? palette.success : Colors.transparent,
                              border: Border.all(
                                color: isCompleted ? palette.success : palette.surfaceVariant,
                                width: 2,
                              ),
                            ),
                            child: isCompleted
                                ? Icon(Icons.check, size: 16, color: palette.surface)
                                : null,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exercise.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                                    color: isCompleted ? palette.textSecondary : palette.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Sets: ${exercise.sets}   Reps: ${exercise.reps}   Rest: ${exercise.restSeconds}s',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: palette.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
