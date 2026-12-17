import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:animate_do/animate_do.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../../../core/data/services/data_reference_service.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/models/activity_model.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _repository = ActivityRepository();
  final _nameController = TextEditingController();
  double _duration = 30; // Default 30 mins
  int _estimatedCalories = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _updateCalorieEstimate();
  }

  void _updateCalorieEstimate() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (_estimatedCalories != 0) {
        setState(() {
          _estimatedCalories = 0;
        });
      }
      return;
    }

    final nextCalories = DataReferenceService.calculateCaloriesBurned(
      activityName: name,
      durationMinutes: _duration.toInt(),
    );
    if (nextCalories != _estimatedCalories) {
      setState(() {
        _estimatedCalories = nextCalories;
      });
    }
  }

  void _scheduleCalorieEstimate() {
    _debounceTimer?.cancel();
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      if (_estimatedCalories != 0) {
        setState(() {
          _estimatedCalories = 0;
        });
      }
      return;
    }
    _debounceTimer = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      _updateCalorieEstimate();
    });
  }

  void _onNameChanged(String value) {
    _nameController.text = value;
    _scheduleCalorieEstimate();
  }

  void _onActivitySelected(Map<String, dynamic> activity) {
    setState(() {
      _nameController.text = activity['name'] as String;
    });
    _scheduleCalorieEstimate();
  }

  void _save() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter activity name"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // Calculate final calories
    final caloriesBurned = DataReferenceService.calculateCaloriesBurned(
      activityName: _nameController.text,
      durationMinutes: _duration.toInt(),
    );

    final log = ActivityLog(
      activityName: _nameController.text,
      durationMinutes: _duration.toInt(),
      timestamp: DateTime.now(),
      caloriesBurned: caloriesBurned,
    );

    await _repository.saveActivityLogLocally(log);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _repository.syncActivityLog(log, user.uid);
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Activity logged: $caloriesBurned kcal burned'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Log Activity"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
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
                    "What activity did you do?",
                    style: AppTheme.subHeader().copyWith(
                      fontSize: 20,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Track your movement and calories burned",
                    style: AppTheme.body().copyWith(
                      color: palette.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Autocomplete Activity Name
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 100),
              child: Autocomplete<Map<String, dynamic>>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.trim().length < 2) {
                    return const Iterable<Map<String, dynamic>>.empty();
                  }
                  return DataReferenceService.searchActivities(
                    textEditingValue.text,
                  );
                },
                displayStringForOption: (Map<String, dynamic> option) =>
                    option['name'] as String,
                onSelected: _onActivitySelected,
                fieldViewBuilder:
                    (
                      BuildContext context,
                      TextEditingController fieldController,
                      FocusNode focusNode,
                      VoidCallback onFieldSubmitted,
                    ) {
                      // Sync with main controller
                      if (fieldController.text != _nameController.text) {
                        fieldController.text = _nameController.text;
                        fieldController.selection = TextSelection.fromPosition(
                          TextPosition(offset: fieldController.text.length),
                        );
                      }

                      return GlassCard(
                        child: TextField(
                          controller: fieldController,
                          focusNode: focusNode,
                          autofocus: true,
                          onChanged: _onNameChanged,
                          decoration: InputDecoration(
                            hintText: "e.g., Running, Cricket, Yoga...",
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.directions_run,
                              color: palette.error,
                            ),
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          style: AppTheme.body().copyWith(
                            fontSize: 16,
                            color: palette.textPrimary,
                          ),
                        ),
                      );
                    },
                optionsViewBuilder:
                    (
                      BuildContext context,
                      AutocompleteOnSelected<Map<String, dynamic>> onSelected,
                      Iterable<Map<String, dynamic>> options,
                    ) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 8,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: MediaQuery.of(context).size.width - 48,
                            constraints: const BoxConstraints(maxHeight: 300),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (BuildContext context, int index) {
                                final activity = options.elementAt(index);
                                return InkWell(
                                  onTap: () => onSelected(activity),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: palette.error.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.fitness_center,
                                            color: palette.error,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            activity['name'] as String,
                                            style: AppTheme.body().copyWith(
                                              fontWeight: FontWeight.w500,
                                              color: palette.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: palette.primary.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            'MET ${activity['met']}',
                                            style: TextStyle(
                                              color: palette.primary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
              ),
            ),

            const SizedBox(height: 32),

            // Duration Slider in GlassCard
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 200),
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Duration',
                        style: AppTheme.subHeader().copyWith(
                          fontSize: 18,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        'minutes',
                        style: AppTheme.body().copyWith(
                          fontSize: 18,
                          color: palette.textSecondary,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Slider
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: palette.primary,
                          inactiveTrackColor: palette.surfaceVariant,
                          thumbColor: palette.primary,
                          overlayColor: palette.primary.withValues(alpha: 0.2),
                          trackHeight: 8,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 14,
                          ),
                        ),
                        child: Slider(
                          value: _duration,
                          min: 5,
                          max: 120,
                          divisions: 23, // 5 minute steps
                          label: '${_duration.toInt()} min',
                          onChanged: (val) {
                            setState(() {
                              _duration = val;
                            });
                            _scheduleCalorieEstimate();
                          },
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Min and Max labels
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '5 min',
                            style: AppTheme.body().copyWith(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                          Text(
                            '120 min',
                            style: AppTheme.body().copyWith(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Calorie Estimate Display
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 300),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      palette.primary.withValues(alpha: 0.1),
                      palette.error.withValues(alpha: 0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: palette.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.primary.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_fire_department,
                        color: palette.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Approx. Burn',
                            style: AppTheme.body().copyWith(
                              fontSize: 14,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$_estimatedCalories kcal',
                            style: AppTheme.header().copyWith(
                              fontSize: 26,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 400),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.error,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Log Activity',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }
}
