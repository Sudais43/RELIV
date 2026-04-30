import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../profile/models/user_profile_model.dart';
import '../../nutrition/models/food_model.dart';
import '../../workout/models/workout_log_model.dart';
import '../../medication/models/medication_model.dart';
import '../../logs/models/medication.dart' as log_model;

class ChatService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  // ⚠️ REPLACE WITH YOUR NEW KEY AFTER REVOKING THE OLD ONE
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'AIzaSyAncpo9IS2ZIcQuc1kCCC0jK6GVKLIMdZU');

  ChatService() {
    _model = GenerativeModel(
      model:
          'gemini-1.5-pro', // Updated to a more stable version name
      apiKey: _apiKey,
      systemInstruction: Content.system(
        "You are the Reliv AI medical assistant. "
            "Answer health queries clearly and politely. "
            "You will receive the user's background health data in the prompt. Use it to personalize your advice. "
            "If a user mentions severe symptoms, tell them to go to the ER immediately."
            "Do not answer non-healthcare related questions.",
      ),
    );
    _chatSession = _model.startChat();
  }

  Future<String> _getUserHealthContext() async {
    StringBuffer contextBuilder = StringBuffer();

    try {
      // 1. User Profile
      final profileBox = Hive.box<UserProfile>('user_profile');
      if (profileBox.isNotEmpty) {
        final profile = profileBox.values.first;
        contextBuilder.writeln("--- USER DEMOGRAPHICS & BIOMETRICS ---");
        contextBuilder.writeln("Age: ${profile.age}");
        contextBuilder.writeln("Gender: ${profile.gender}");
        contextBuilder.writeln("Height: ${profile.heightCm} cm");
        contextBuilder.writeln("Weight: ${profile.weightKg} kg");
        contextBuilder.writeln("Activity Level: ${profile.activityLevel}");
        
        if (profile.conditions.isNotEmpty) {
          contextBuilder.writeln("Known Conditions: ${profile.conditions.join(', ')}");
        }
        if (profile.allergies.isNotEmpty) {
          contextBuilder.writeln("Allergies: ${profile.allergies.join(', ')}");
        }
        contextBuilder.writeln("");
      }

      // 2. Current Medications
      final medBox = Hive.box<Medication>('medications');
      if (medBox.isNotEmpty) {
        contextBuilder.writeln("USER'S CURRENT MEDICATIONS:");
        for (var med in medBox.values) {
          contextBuilder.writeln("- ${med.name} (${med.dosage}) at ${med.time}");
        }
        contextBuilder.writeln("");
      }

      // 3. Recent Nutrition Logs
      final foodBox = Hive.box<FoodLog>('food_logs');
      if (foodBox.isNotEmpty) {
        final recentFoods = foodBox.values.toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
        
        contextBuilder.writeln("--- RECENT NUTRITION LOGS ---");
        for (var food in recentFoods.take(10)) {
          contextBuilder.writeln(
            "- ${food.mealName} (${food.mealType}): ${food.calories} kcal "
            "(P: ${food.protein}g, C: ${food.carbs}g, F: ${food.fat}g)",
          );
        }
        contextBuilder.writeln("");
      }

      // 4. Recent Workout Logs
      final workoutBox = Hive.box<WorkoutLog>('workout_logs');
      if (workoutBox.isNotEmpty) {
        final recentWorkouts = workoutBox.values.toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

        contextBuilder.writeln("--- RECENT WORKOUT ACTIVITY ---");
        for (var workout in recentWorkouts.take(5)) {
          contextBuilder.writeln(
            "- ${workout.exerciseName}: ${workout.durationMinutes} mins, "
            "burned ${workout.caloriesBurned} kcal.",
          );
        }
        contextBuilder.writeln("");
      }

      // 5. Recent Medication Intake Logs
      final logBox = Hive.box<log_model.Medication>('medication_logs');
      if (logBox.isNotEmpty) {
        final recentLogs = logBox.values.toList()
          ..sort((a, b) => b.timeTaken.compareTo(a.timeTaken));

        contextBuilder.writeln("--- RECENT MEDICATION INTAKE ---");
        for (var log in recentLogs.take(5)) {
          contextBuilder.writeln("- Taken ${log.name} (${log.dosage}) at ${log.timeTaken}");
        }
      }
    } catch (e) {
      debugPrint("❌ Error fetching user health context from Hive: $e");
    }
    return contextBuilder.toString();
  }

  Future<String> sendMessage(String message) async {
    try {
      final contextData = await _getUserHealthContext();

      final augmentedPrompt = '''
[BACKGROUND DATA - DO NOT READ THIS OUT LOUD]
$contextData
-----------------------------------------
[USER'S MESSAGE]
$message
''';

      final response = await _chatSession.sendMessage(
        Content.text(augmentedPrompt),
      );
      return response.text ??
          "I'm having trouble understanding. Please try again.";
    } catch (e) {
      debugPrint("❌ Chat Service Error: $e");
      return "Error: Unable to connect. Please check your internet or API Key.";
    }
  }
}
