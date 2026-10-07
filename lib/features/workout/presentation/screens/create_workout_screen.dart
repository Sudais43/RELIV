import 'package:flutter/material.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../data/models/workout_model.dart';

class CreateWorkoutScreen extends StatefulWidget {
  const CreateWorkoutScreen({super.key});

  @override
  State<CreateWorkoutScreen> createState() => _CreateWorkoutScreenState();
}

class _CreateWorkoutScreenState extends State<CreateWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  String _difficulty = 'Beginner';
  
  final List<Exercise> _exercises = [];

  void _addExercise() {
    showDialog(
      context: context,
      builder: (context) => _AddExerciseDialog(
        onAdd: (exercise) {
          setState(() {
            _exercises.add(exercise);
          });
        },
      ),
    );
  }

  void _saveWorkout() {
    if (_formKey.currentState!.validate()) {
      if (_exercises.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one exercise')),
        );
        return;
      }

      final newPlan = WorkoutPlan(
        id: const Uuid().v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        difficulty: _difficulty,
        durationMinutes: int.tryParse(_durationController.text) ?? 30,
        caloriesBurned: int.tryParse(_caloriesController.text) ?? 200,
        exercises: _exercises,
      );

      final box = UserHive.box<WorkoutPlan>('workout_plans');
      box.add(newPlan);

      Navigator.pop(context);
    }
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
          icon: Icon(Icons.close, color: palette.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Create Workout', style: AppTheme.header(context: context).copyWith(fontSize: 18)),
        actions: [
          TextButton(
            onPressed: _saveWorkout,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Workout Title',
                filled: true,
                fillColor: palette.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              validator: (value) => value!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                filled: true,
                fillColor: palette.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              maxLines: 2,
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
                      filled: true,
                      fillColor: palette.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _caloriesController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Calories',
                      filled: true,
                      fillColor: palette.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _difficulty,
              decoration: InputDecoration(
                labelText: 'Difficulty',
                filled: true,
                fillColor: palette.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              items: ['Beginner', 'Intermediate', 'Advanced']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _difficulty = v!),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Exercises', style: AppTheme.subHeader(context: context)),
                IconButton(
                  onPressed: _addExercise,
                  icon: Icon(Icons.add_circle, color: palette.primary),
                ),
              ],
            ),
            if (_exercises.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Center(child: Text('No exercises added', style: TextStyle(color: palette.textTertiary))),
              )
            else
              ..._exercises.map((e) => ListTile(
                title: Text(e.name),
                subtitle: Text('${e.sets} sets x ${e.reps} reps'),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: palette.error),
                  onPressed: () {
                    setState(() {
                      _exercises.remove(e);
                    });
                  },
                ),
              )),
          ],
        ),
        ),
      ),
    );
  }
}

class _AddExerciseDialog extends StatefulWidget {
  final Function(Exercise) onAdd;

  const _AddExerciseDialog({required this.onAdd});

  @override
  State<_AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<_AddExerciseDialog> {
  final _nameController = TextEditingController();
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '10');
  final _restController = TextEditingController(text: '30');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Exercise'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Exercise Name'),
          ),
          Row(
            children: [
              Expanded(child: TextField(controller: _setsController, decoration: const InputDecoration(labelText: 'Sets'), keyboardType: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _repsController, decoration: const InputDecoration(labelText: 'Reps'), keyboardType: TextInputType.number)),
            ],
          ),
          TextField(controller: _restController, decoration: const InputDecoration(labelText: 'Rest (sec)'), keyboardType: TextInputType.number),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isNotEmpty) {
              widget.onAdd(Exercise(
                name: _nameController.text,
                sets: int.tryParse(_setsController.text) ?? 3,
                reps: int.tryParse(_repsController.text) ?? 10,
                restSeconds: int.tryParse(_restController.text) ?? 30,
              ));
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
