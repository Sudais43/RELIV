import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/data/services/user_hive_scope.dart';

import '../models/health_assistant_response.dart';
import '../../../nutrition/data/models/meal_plan_model.dart';
import '../../../workout/data/models/workout_model.dart';

export '../models/health_assistant_response.dart';

class HealthAssistantService {
  HealthAssistantService._();

  static final HealthAssistantService instance = HealthAssistantService._();

  final FirebaseFunctions _functions =
      FirebaseFunctions.instanceFor(region: 'us-central1');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<HealthAssistantResponse> callHealthAssistant({
    required String query,
    String? imageDataUri,
    String? imageMimeType,
    bool forceRefresh = false,
  }) async {
    if (_auth.currentUser == null) {
      throw StateError('Please sign in before using the health assistant.');
    }

    final callable = _functions.httpsCallable('healthAssistant', options: HttpsCallableOptions(
      timeout: const Duration(seconds: 60))
    );
    final payload = <String, dynamic>{
      'query': query,
      'clientCurrentTime': DateTime.now().toIso8601String(),
      'clientTimeZone': DateTime.now().timeZoneName,
      'forceRefresh': forceRefresh,
    };
    if (imageDataUri != null) {
      payload['imageDataUri'] = imageDataUri;
    }
    if (imageMimeType != null) {
      payload['imageMimeType'] = imageMimeType;
    }

    final result = await callable.call(payload);

    final raw = result.data;
    return raw is Map<String, dynamic>
        ? HealthAssistantResponse.fromMap(raw)
        : raw is Map
            ? HealthAssistantResponse.fromMap(
                Map<String, dynamic>.from(raw),
              )
            : throw StateError(
                'Unexpected response from healthAssistant callable.',
              );
  }

  Future<HealthAssistantResponse> fetchDailyInsights({
    bool forceRefresh = false,
    String? localHealthSummary,
    String? previousSummary,
  }) {
    final today = DateTime.now();
    final dateLabel =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final buffer = StringBuffer()
      ..writeln(
        'Generate my comprehensive DAILY health summary for $dateLabel.',
      )
      ..writeln(
        'This must be ONE integrated summary for the whole day — not a reaction to a single latest log.',
      )
      ..writeln(
        'Include these sections in chatResponse (use clear headings):',
      )
      ..writeln('1) Overall day assessment and greeting')
      ..writeln('2) Activity recap — workouts, steps, calories burned (last 3 days with numbers)')
      ..writeln('3) Hydration recap — water intake ml per day (last 3 days)')
      ..writeln('4) Nutrition and meal logging summary')
      ..writeln('5) Medication notes if relevant')
      ..writeln('6) Diet-drug interaction warnings (also populate interaction_0_* metrics)');

    if (localHealthSummary != null && localHealthSummary.isNotEmpty) {
      buffer.writeln('\n$localHealthSummary');
      buffer.writeln(
        '\nTreat the local snapshot above as authoritative for activity and hydration figures.',
      );
    }

    if (!forceRefresh &&
        previousSummary != null &&
        previousSummary.trim().isNotEmpty) {
      buffer.writeln(
        '\nPrevious summary for today (merge new data into this narrative, do not discard prior insights):\n$previousSummary',
      );
    }

    if (forceRefresh) {
      buffer.writeln(
        '\nForce refresh: re-analyze all logs and update diet-drug interaction metrics.',
      );
    }

    return callHealthAssistant(
      query: buffer.toString(),
      forceRefresh: forceRefresh,
    );
  }

  Future<HealthAssistantResponse> reviewPrescriptionImage({
    required String imageDataUri,
    String imageMimeType = 'image/jpeg',
  }) {
    return callHealthAssistant(
      query:
          'Can you review this prescription and summarize any medicine guidance?',
      imageDataUri: imageDataUri,
      imageMimeType: imageMimeType,
    );
  }

  Future<MealPlan> saveMealPlanSuggestion(
    HealthAssistantSuggestionData suggestion,
  ) async {
    final box = UserHive.box<MealPlan>('meal_plans');
    final plan = MealPlan(
      id: 'ai_meal_${const Uuid().v4()}',
      title: suggestion.title,
      description: suggestion.description.isNotEmpty
          ? suggestion.description
          : 'AI-generated nutrition plan',
      tag: suggestion.metricValue(['tag']) ?? 'AI',
      calories: suggestion.metricValue(['calories', 'targetCalories']) ?? '2000',
      mealsCount: suggestion.items.isEmpty ? 3 : suggestion.items.length,
      iconKey: suggestion.metricValue(['iconKey']) ?? 'restaurant',
      colorValue: const Color(0xFF2962FF).toARGB32(),
      sampleMeals: suggestion.items,
    );

    await box.put(plan.id, plan);
    return plan;
  }

  Future<WorkoutPlan> saveExercisePlanSuggestion(
    HealthAssistantSuggestionData suggestion,
  ) async {
    final box = UserHive.box<WorkoutPlan>('workout_plans');
    final difficulty = (suggestion.metricValue(['difficulty']) ?? 'personalized')
        .trim()
        .toLowerCase();
    final exercises = suggestion.items.isNotEmpty
        ? suggestion.items
            .map(
              (item) => Exercise(
                name: item,
                sets: 3,
                reps: 10,
                restSeconds: 45,
              ),
            )
            .toList(growable: false)
        : _buildFallbackExercises(difficulty);

    final duration = int.tryParse(
          _firstNumericValue(
            suggestion.metricValue(['duration', 'minutes', 'targetMinutes']),
          ),
        ) ??
        switch (difficulty) {
          'beginner' => 25,
          'intermediate' => 35,
          'advanced' => 45,
          _ => 30,
        };
    final calories = int.tryParse(
          _firstNumericValue(
            suggestion.metricValue(['calories', 'burn', 'kcal']),
          ),
        ) ??
        switch (difficulty) {
          'beginner' => 175,
          'intermediate' => 250,
          'advanced' => 325,
          _ => 225,
        };

    final plan = WorkoutPlan(
      id: 'ai_workout_${const Uuid().v4()}',
      title: suggestion.title,
      description: suggestion.description.isNotEmpty
          ? suggestion.description
          : 'AI-generated workout plan built from your recent activity and goals',
      difficulty: suggestion.metricValue(['difficulty']) ?? 'Personalized',
      durationMinutes: duration,
      caloriesBurned: calories,
      exercises: exercises,
    );

    await box.put(plan.id, plan);
    return plan;
  }

  static String _firstNumericValue(String? value) {
    if (value == null) return '';
    final match = RegExp(r'\d+').firstMatch(value);
    return match?.group(0) ?? '';
  }

  List<Exercise> _buildFallbackExercises(String difficulty) {
    final targetSets = switch (difficulty) {
      'beginner' => 2,
      'intermediate' => 3,
      'advanced' => 4,
      _ => 3,
    };

    final repTarget = switch (difficulty) {
      'beginner' => 8,
      'intermediate' => 12,
      'advanced' => 15,
      _ => 10,
    };

    return <Exercise>[
      Exercise(name: 'Brisk Walk', sets: 1, reps: 10, restSeconds: 30),
      Exercise(
        name: 'Bodyweight Squats',
        sets: targetSets,
        reps: repTarget,
        restSeconds: 45,
      ),
      Exercise(
        name: 'Incline Push-ups',
        sets: targetSets,
        reps: repTarget,
        restSeconds: 45,
      ),
      Exercise(name: 'Plank Hold', sets: targetSets, reps: 1, restSeconds: 45),
      Exercise(name: 'Standing Stretch', sets: 1, reps: 1, restSeconds: 30),
    ];
  }
}

String encodeImageDataUri(List<int> bytes, {String mimeType = 'image/jpeg'}) {
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}