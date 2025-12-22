import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/theme/app_theme.dart';
import '../models/workout_model.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  final WorkoutPlan plan;

  const ActiveWorkoutScreen({super.key, required this.plan});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  late List<bool> _completedStatus;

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

  void _finishWorkout() {
    if (_completedCount < widget.plan.exercises.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You haven\'t completed all exercises yet!')),
      );
      return;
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZoomIn(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.emoji_events_rounded, color: Colors.green, size: 64),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: const Text(
                      'Workout Complete!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      'Great job! You\'ve completed all exercises.\n${widget.plan.caloriesBurned} kcal burned.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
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
                          backgroundColor: const Color(0xFF00A86B),
                          foregroundColor: Colors.white,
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
                child: const Icon(Icons.star, color: Colors.amber, size: 40),
              ),
            ),
            Positioned(
              top: -20,
              right: 40,
              child: ElasticIn(
                delay: const Duration(milliseconds: 300),
                child: const Icon(Icons.celebration, color: Colors.blue, size: 40),
              ),
            ),
            Positioned(
              bottom: -20,
              left: 40,
              child: ElasticIn(
                delay: const Duration(milliseconds: 500),
                child: const Icon(Icons.favorite, color: Colors.red, size: 30),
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
      appBar: AppBar(
        backgroundColor: palette.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: palette.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Back to Workouts',
          style: TextStyle(color: const Color(0xFF2962FF), fontSize: 14),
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
                Icon(Icons.local_fire_department, size: 16, color: Colors.orange),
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
                        style: TextStyle(color: const Color(0xFF2962FF), fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.grey.withValues(alpha: 0.1),
                    color: const Color(0xFF2962FF),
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
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFF00A86B)),
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      'Workout Complete! 🎉',
                                      style: TextStyle(
                                        color: Color(0xFF00A86B),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Great job! You\'ve completed all exercises.',
                                      style: TextStyle(color: Color(0xFF2E7D32)),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: _finishWorkout,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF00A86B),
                                          foregroundColor: Colors.white,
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
                            ? Border.all(color: const Color(0xFF00A86B), width: 1.5)
                            : Border.all(color: Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted ? const Color(0xFF00A86B) : Colors.transparent,
                              border: Border.all(
                                color: isCompleted ? const Color(0xFF00A86B) : Colors.grey.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: isCompleted
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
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
                                    color: isCompleted ? Colors.grey : palette.textPrimary,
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
