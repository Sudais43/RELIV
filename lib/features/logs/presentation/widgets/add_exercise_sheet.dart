import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:reliv/core/presentation/widgets/app_alert_box.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/data/services/analytics_service.dart';
import '../../../../core/data/services/exercise_service.dart';
import '../../../profile/presentation/provider/profile_provider.dart';
import '../../../exercise/data/models/exercise_model.dart';
import '../../../workout/data/models/workout_log_model.dart';
import '../provider/workout_provider.dart';

class AddExerciseSheet extends StatefulWidget {
  const AddExerciseSheet({super.key});

  @override
  State<AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<AddExerciseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _weightController = TextEditingController();

  List<Exercise> _filteredExercises = [];
  bool _isSearching = false;
  Exercise? _selectedExercise;
  bool _serviceReady = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    ExerciseService.instance.init().then((_) {
      if (mounted) {
        setState(() {
          _serviceReady = true;
        });
      }
    });
    _durationController.addListener(_updateCalories);
    _weightController.addListener(_updateCalories);
  }

  void _filterExercises(String query) {
    _debounceTimer?.cancel();

    final trimmed = query.trim();
    if (trimmed.isEmpty || !_serviceReady) {
      setState(() {
        _filteredExercises = [];
        _isSearching = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(() {
        _isSearching = true;
        _filteredExercises = ExerciseService.instance.search(
          trimmed,
          limit: 20,
        );
      });
    });
  }

  void _selectExercise(Exercise exercise) {
    _selectedExercise = exercise;
    _nameController.text = exercise.name;

    _updateCalories();

    setState(() {
      _isSearching = false;
      _filteredExercises = [];
    });
    FocusScope.of(context).unfocus();
  }

  void _updateCalories() {
    if (_durationController.text.isEmpty || _selectedExercise == null) {
      return;
    }

    final duration = int.tryParse(_durationController.text) ?? 0;
    if (duration <= 0) {
      return;
    }

    final profile = context.read<ProfileProvider>().profile;
    final overrideWeight = double.tryParse(_weightController.text);
    final calories = AnalyticsService.calculateCaloriesForExercise(
      _selectedExercise!,
      duration,
      profile: profile,
      overrideWeightKg: overrideWeight,
    ).round();

    _caloriesController.text = calories.toString();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveExercise() async {
    if (_formKey.currentState!.validate()) {
      final newLog = WorkoutLog(
        exerciseName: _nameController.text,
        timestamp: DateTime.now(),
        durationMinutes: int.tryParse(_durationController.text) ?? 0,
        caloriesBurned: int.tryParse(_caloriesController.text) ?? 0,
        sets: int.tryParse(_setsController.text),
        reps: int.tryParse(_repsController.text),
        weight: double.tryParse(_weightController.text),
      );

      try {
        await context.read<WorkoutProvider>().addWorkoutLog(newLog);

        if (mounted) {
          Navigator.pop(context);
          await AppAlertBox.showSuccessDialog(
            context,
            title: "Exercise logged",
            message:
                "Great job! Your exercise ${newLog.exerciseName} has been saved to your logs.",
          );
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(content: Text('Exercise logged successfully!')),
          // );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error logging exercise: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Log Exercise',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track your workout details',
                      style: TextStyle(
                        fontSize: 14,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _nameController,
                      onChanged: _filterExercises,
                      decoration: InputDecoration(
                        labelText: 'Exercise Name',
                        hintText: 'e.g., Push-ups',
                        prefixIcon: Icon(
                          Icons.fitness_center,
                          color: palette.textTertiary,
                        ),
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: _isSearching
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _nameController.clear();
                                  _filterExercises('');
                                },
                              )
                            : null,
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter an exercise name'
                          : null,
                    ),

                    if (_isSearching && _filteredExercises.isNotEmpty)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.surfaceVariant),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _filteredExercises.length,
                          separatorBuilder: (context, index) =>
                              Divider(height: 1, color: palette.surfaceVariant),
                          itemBuilder: (context, index) {
                            final exercise = _filteredExercises[index];
                            return ListTile(
                              title: Text(
                                exercise.name,
                                style: TextStyle(color: palette.textPrimary),
                              ),
                              subtitle: Text(
                                'MET: ${exercise.met}',
                                style: TextStyle(
                                  color: palette.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              onTap: () => _selectExercise(exercise),
                            );
                          },
                        ),
                      ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _durationController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Duration (min)',
                              prefixIcon: Icon(
                                Icons.timer,
                                color: palette.textTertiary,
                              ),
                              filled: true,
                              fillColor: palette.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _caloriesController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Calories',
                              prefixIcon: Icon(
                                Icons.local_fire_department,
                                color: palette.textTertiary,
                              ),
                              filled: true,
                              fillColor: palette.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _setsController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Sets',
                              filled: true,
                              fillColor: palette.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _repsController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Reps',
                              filled: true,
                              fillColor: palette.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Weight (kg)',
                              filled: true,
                              fillColor: palette.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveExercise,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2962FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Log Exercise',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
