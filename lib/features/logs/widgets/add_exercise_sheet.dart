import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../workout/models/workout_log_model.dart';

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

  List<dynamic> _allExercises = [];
  List<dynamic> _filteredExercises = [];
  bool _isSearching = false;
  int _caloriesPerMinute = 0;

  @override
  void initState() {
    super.initState();
    _loadExercisesData();
    _durationController.addListener(_updateCalories);
  }

  Future<void> _loadExercisesData() async {
    try {
      final String response = await rootBundle.loadString('lib/sample_data/exercises.json');
      final data = json.decode(response);
      setState(() {
        _allExercises = data;
      });
    } catch (e) {
      debugPrint('Error loading exercises.json: $e');
    }
  }

  void _filterExercises(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredExercises = [];
        _isSearching = false;
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _filteredExercises = _allExercises.where((exercise) {
        final name = exercise['name'].toString().toLowerCase();
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _selectExercise(dynamic exercise) {
    _nameController.text = exercise['name'];
    _caloriesPerMinute = exercise['calories_per_minute'] ?? 5;
    
    // Reset other fields
    _durationController.clear();
    _caloriesController.clear();
    _setsController.clear();
    _repsController.clear();
    _weightController.clear();
    
    setState(() {
      _isSearching = false;
      _filteredExercises = [];
    });
    FocusScope.of(context).unfocus();
  }

  void _updateCalories() {
    if (_durationController.text.isNotEmpty && _caloriesPerMinute > 0) {
      final duration = int.tryParse(_durationController.text) ?? 0;
      final calories = duration * _caloriesPerMinute;
      _caloriesController.text = calories.toString();
    }
  }

  @override
  void dispose() {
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
        id: const Uuid().v4(),
        exerciseName: _nameController.text,
        timestamp: DateTime.now(),
        durationMinutes: int.tryParse(_durationController.text) ?? 0,
        caloriesBurned: int.tryParse(_caloriesController.text) ?? 0,
        sets: int.tryParse(_setsController.text),
        reps: int.tryParse(_repsController.text),
        weight: double.tryParse(_weightController.text),
      );

      final box = Hive.box<WorkoutLog>('workout_logs');
      await box.add(newLog);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exercise logged successfully!')),
        );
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
          // Handle bar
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
                    // Title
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

                    // Exercise Name Input with Search
                    TextFormField(
                      controller: _nameController,
                      onChanged: _filterExercises,
                      decoration: InputDecoration(
                        labelText: 'Exercise Name',
                        hintText: 'e.g., Push-ups',
                        prefixIcon: Icon(Icons.fitness_center, color: palette.textTertiary),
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
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter an exercise name' : null,
                    ),
                    
                    // Search Results List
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
                          separatorBuilder: (context, index) => Divider(height: 1, color: palette.surfaceVariant),
                          itemBuilder: (context, index) {
                            final exercise = _filteredExercises[index];
                            return ListTile(
                              title: Text(exercise['name'], style: TextStyle(color: palette.textPrimary)),
                              subtitle: Text(
                                '${exercise['category']} • ${exercise['muscle_group']}',
                                style: TextStyle(color: palette.textSecondary, fontSize: 12),
                              ),
                              onTap: () => _selectExercise(exercise),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 16),

                    // Duration and Calories Row
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _durationController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Duration (min)',
                              prefixIcon: Icon(Icons.timer, color: palette.textTertiary),
                              filled: true,
                              fillColor: palette.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) =>
                                value == null || value.isEmpty ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _caloriesController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Calories',
                              prefixIcon: Icon(Icons.local_fire_department, color: palette.textTertiary),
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

                    // Sets, Reps, Weight Row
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

                    // Save Button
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
