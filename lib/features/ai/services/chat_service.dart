import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class ChatService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ⚠️ REPLACE WITH YOUR NEW KEY AFTER REVOKING THE OLD ONE
  static const String _apiKey = 'AIzaSyAncpo9IS2ZIcQuc1kCCC0jK6GVKLIMdZU';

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
    final userId = _auth.currentUser?.uid;
    if (userId == null) return "No longer logged in.";

    StringBuffer contextBuilder = StringBuffer();

    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        contextBuilder.writeln("--- USER DEMOGRAPHICS & BIOMETRICS ---");

        // Use the standardized field names from UserProfile model
        if (data.containsKey('age')) {
          contextBuilder.writeln("Age: ${data['age']}");
        }
        if (data.containsKey('gender')) {
          contextBuilder.writeln("Gender: ${data['gender']}");
        }
        if (data.containsKey('heightCm')) {
          contextBuilder.writeln("Height: ${data['heightCm']} cm");
        } else if (data.containsKey('height')) {
          contextBuilder.writeln("Height: ${data['height']} cm");
        }
        
        if (data.containsKey('weightKg')) {
          contextBuilder.writeln("Weight: ${data['weightKg']} kg");
        } else if (data.containsKey('weight')) {
          contextBuilder.writeln("Weight: ${data['weight']} kg");
        }

        if (data.containsKey('goal')) {
          contextBuilder.writeln("Primary Goal: ${data['goal']}");
        }
        if (data.containsKey('conditions')) {
          contextBuilder.writeln(
            "Known Conditions: ${data['conditions']}",
          );
        } else if (data.containsKey('medicalConditions')) {
           contextBuilder.writeln(
            "Known Conditions: ${data['medicalConditions']}",
          );
        }
        contextBuilder.writeln(""); 
      }

      final medsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('medication_logs') // Updated to match standardized collection name
          .get();

      if (medsSnapshot.docs.isNotEmpty) {
        contextBuilder.writeln("USER'S CURRENT MEDICATIONS:");
        for (var doc in medsSnapshot.docs) {
          contextBuilder.writeln(
            "- ${doc['name']} (${doc['dosage']}) at ${doc['time']}",
          );
        }
      }

      final foodSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('food_logs')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      contextBuilder.writeln("--- RECENT NUTRITION LOGS ---");
      if (foodSnapshot.docs.isNotEmpty) {
        for (var doc in foodSnapshot.docs) {
          contextBuilder.writeln(
            "- ${doc['mealName']} (${doc['mealType']}): ${doc['calories']} kcal "
            "(P: ${doc['protein']}g, C: ${doc['carbs']}g, F: ${doc['fat']}g)",
          );
        }
      }

      final workoutSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workout_logs')
          .orderBy('timestamp', descending: true)
          .limit(5)
          .get();

      contextBuilder.writeln("--- RECENT WORKOUT ACTIVITY ---");
      if (workoutSnapshot.docs.isNotEmpty) {
        for (var doc in workoutSnapshot.docs) {
          contextBuilder.writeln(
            "- ${doc['exerciseName']}: ${doc['durationMinutes']} mins, "
            "burned ${doc['caloriesBurned']} kcal.",
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error fetching user health context: $e");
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
