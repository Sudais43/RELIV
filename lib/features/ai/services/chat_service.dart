// import 'package:flutter/material.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import '../../profile/models/user_profile_model.dart';
// import '../../nutrition/models/food_model.dart';
// import '../../workout/models/workout_log_model.dart';
// import '../../medication/models/medication_model.dart';
// import '../../logs/models/medication.dart' as log_model;

// class ChatService {
//   late final GenerativeModel _model;
//   late final ChatSession _chatSession;

//   // ⚠️ REPLACE WITH YOUR NEW KEY AFTER REVOKING THE OLD ONE
//   static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'AIzaSyAncpo9IS2ZIcQuc1kCCC0jK6GVKLIMdZU');

//   ChatService() {
//     _model = GenerativeModel(
//       model:
//           'gemini-1.5-pro', // Updated to a more stable version name
//       apiKey: _apiKey,
//       systemInstruction: Content.system(
//         "You are the Reliv AI medical assistant. "
//             "Answer health queries clearly and politely. "
//             "You will receive the user's background health data in the prompt. Use it to personalize your advice. "
//             "If a user mentions severe symptoms, tell them to go to the ER immediately."
//             "Do not answer non-healthcare related questions.",
//       ),
//     );
//     _chatSession = _model.startChat();
//   }

//   Future<String> _getUserHealthContext() async {
//     StringBuffer contextBuilder = StringBuffer();

//     try {
//       // 1. User Profile
//       final profileBox = Hive.box<UserProfile>('user_profile');
//       if (profileBox.isNotEmpty) {
//         final profile = profileBox.values.first;
//         contextBuilder.writeln("--- USER DEMOGRAPHICS & BIOMETRICS ---");
//         contextBuilder.writeln("Age: ${profile.age}");
//         contextBuilder.writeln("Gender: ${profile.gender}");
//         contextBuilder.writeln("Height: ${profile.heightCm} cm");
//         contextBuilder.writeln("Weight: ${profile.weightKg} kg");
//         contextBuilder.writeln("Activity Level: ${profile.activityLevel}");

//         if (profile.conditions.isNotEmpty) {
//           contextBuilder.writeln("Known Conditions: ${profile.conditions.join(', ')}");
//         }
//         if (profile.allergies.isNotEmpty) {
//           contextBuilder.writeln("Allergies: ${profile.allergies.join(', ')}");
//         }
//         contextBuilder.writeln("");
//       }

//       // 2. Current Medications
//       final medBox = Hive.box<Medication>('medications');
//       if (medBox.isNotEmpty) {
//         contextBuilder.writeln("USER'S CURRENT MEDICATIONS:");
//         for (var med in medBox.values) {
//           contextBuilder.writeln("- ${med.name} (${med.dosage}) at ${med.time}");
//         }
//         contextBuilder.writeln("");
//       }

//       // 3. Recent Nutrition Logs
//       final foodBox = Hive.box<FoodLog>('food_logs');
//       if (foodBox.isNotEmpty) {
//         final recentFoods = foodBox.values.toList()
//           ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

//         contextBuilder.writeln("--- RECENT NUTRITION LOGS ---");
//         for (var food in recentFoods.take(10)) {
//           contextBuilder.writeln(
//             "- ${food.mealName} (${food.mealType}): ${food.calories} kcal "
//             "(P: ${food.protein}g, C: ${food.carbs}g, F: ${food.fat}g)",
//           );
//         }
//         contextBuilder.writeln("");
//       }

//       // 4. Recent Workout Logs
//       final workoutBox = Hive.box<WorkoutLog>('workout_logs');
//       if (workoutBox.isNotEmpty) {
//         final recentWorkouts = workoutBox.values.toList()
//           ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

//         contextBuilder.writeln("--- RECENT WORKOUT ACTIVITY ---");
//         for (var workout in recentWorkouts.take(5)) {
//           contextBuilder.writeln(
//             "- ${workout.exerciseName}: ${workout.durationMinutes} mins, "
//             "burned ${workout.caloriesBurned} kcal.",
//           );
//         }
//         contextBuilder.writeln("");
//       }

//       // 5. Recent Medication Intake Logs
//       final logBox = Hive.box<log_model.Medication>('medication_logs');
//       if (logBox.isNotEmpty) {
//         final recentLogs = logBox.values.toList()
//           ..sort((a, b) => b.timeTaken.compareTo(a.timeTaken));

//         contextBuilder.writeln("--- RECENT MEDICATION INTAKE ---");
//         for (var log in recentLogs.take(5)) {
//           contextBuilder.writeln("- Taken ${log.name} (${log.dosage}) at ${log.timeTaken}");
//         }
//       }
//     } catch (e) {
//       debugPrint("❌ Error fetching user health context from Hive: $e");
//     }
//     return contextBuilder.toString();
//   }

//   Future<String> sendMessage(String message) async {
//     try {
//       final contextData = await _getUserHealthContext();

//       final augmentedPrompt = '''
// [BACKGROUND DATA - DO NOT READ THIS OUT LOUD]
// $contextData
// -----------------------------------------
// [USER'S MESSAGE]
// $message
// ''';

//       final response = await _chatSession.sendMessage(
//         Content.text(augmentedPrompt),
//       );
//       return response.text ??
//           "I'm having trouble understanding. Please try again.";
//     } catch (e) {
//       debugPrint("❌ Chat Service Error: $e");
//       return "Error: Unable to connect. Please check your internet or API Key.";
//     }
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';

class ChatService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _apiKey = 'AIzaSyARQetW2GlR6Ej-pI7dxfMGOSe3_Xwxjgo';

  ChatService() {
    _model = GenerativeModel(
      model:
          'gemini-3-flash-preview', // Removed "models/" prefix as it's cleaner
      apiKey: _apiKey,
      systemInstruction: Content.system(
        "You are the Reliv AI medical assistant."
        "if someone ask for your model or ask who are you, tell them you are Reliv AI medical assistant."
        "Answer health queries clearly and politely. "
        "You will receive the user's background health data in the prompt. Use it to personalize your advice. "
        "If a user mentions severe symptoms, tell them to go to the ER immediately."
        "Do not answer non-healthcare related questions."
        "if the user ask for detail give the details answer, otherwise give the answer in short to the point only",
      ),
    );
    _chatSession = _model.startChat();
  }

  DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _fetchRecentLogs({
    required String userId,
    required String collectionName,
    required DateTime windowStart,
    required int limit,
  }) async {
    final collectionRef = _firestore
        .collection('users')
        .doc(userId)
        .collection(collectionName);

    final windowStartIso = windowStart.toIso8601String();
    final stringSnapshot = await collectionRef
        .where('timestamp', isGreaterThanOrEqualTo: windowStartIso)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    if (stringSnapshot.docs.isNotEmpty) {
      return stringSnapshot.docs;
    }

    final timestampSnapshot = await collectionRef
        .where(
          'timestamp',
          isGreaterThanOrEqualTo: Timestamp.fromDate(windowStart),
        )
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return timestampSnapshot.docs;
  }

  Future<String> getDailyAnalytics() async {
    try {
      final String contextData = await _getUserHealthContext();

      final augmentedPrompt =
          '''
      You are expert health AI for the REliv app.
      Analyze the following user data (meals, workouts, and medications) and generate a concise health plan.

      Structure your response exactly like this, using markdown:
      ### 🥗 Nutrition plan
      [your analysis of their diet and recommendations]

      ### 🏃‍♂️ Action & Recovery
      [Your analysis of their workouts/meds and recommendations]

      [USER DATA]
      $contextData
      ''';

      final response = await _chatSession.sendMessage(
        Content.text(augmentedPrompt),
      );
      return response.text ?? "I'm having trouble generating your daily insights. Please try again.";
    } catch (e) {
      debugPrint("❌ Daily Analytics Error: $e");
      return "I'm having trouble generating your daily insights. Please try again.";
    }
  }

  Future<String> _getUserHealthContext() async {
    final DateTime now = DateTime.now();
    final DateTime oneMonthAgo = now.subtract(const Duration(days: 30));

    final DateTime windowStart = DateTime(
      oneMonthAgo.year,
      oneMonthAgo.month,
      oneMonthAgo.day,
    );
    final Timestamp windowStartTimeStamp = Timestamp.fromDate(windowStart);
    final userId = _auth.currentUser?.uid;
    if (userId == null) return "No longer logged in.";

    StringBuffer contextBuilder = StringBuffer();

    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        contextBuilder.writeln("--- USER DEMOGRAPHICS & BIOMETRICS ---");

        // Explicitly ONLY pulling health-related metrics.
        // Ignoring email, password, uid, and photoUrl.
        if (data.containsKey('age')) {
          contextBuilder.writeln("Age: ${data['age']}");
        }
        if (data.containsKey('gender')) {
          contextBuilder.writeln("Gender: ${data['gender']}");
        }
        if (data.containsKey('height')) {
          contextBuilder.writeln("Height: ${data['height']} cm");
        }
        if (data.containsKey('weight')) {
          contextBuilder.writeln("Weight: ${data['weight']} kg");
        }
        if (data.containsKey('goal')) {
          contextBuilder.writeln("Primary Goal: ${data['goal']}");
        }
        if (data.containsKey('medicalConditions')) {
          contextBuilder.writeln(
            "Known Conditions: ${data['medicalConditions']}",
          );
        }
        contextBuilder.writeln(""); // Blank line for readability
      }

      final medsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .get();

      if (medsSnapshot.docs.isNotEmpty) {
        contextBuilder.writeln("USER'S CURRENT MEDICATIONS:");
        for (var doc in medsSnapshot.docs) {
          contextBuilder.writeln(
            "- ${doc['name']} (${doc['dosage']}) at ${doc['time']}",
          );
        }
      } else {
        contextBuilder.writeln("USER HAS NO CURRENT MEDICATIONS.");
      }
      contextBuilder.writeln("");

      // ════════════════════════════════════════════════════════════════════════
      // 3. FETCH RECENT NUTRITION (Last 10 meals to save tokens)
      // ════════════════════════════════════════════════════════════════════════
      final foodDocs = await _fetchRecentLogs(
        userId: userId,
        collectionName: 'food_logs',
        windowStart: windowStart,
        limit: 10,
      );

      contextBuilder.writeln("--- RECENT NUTRITION LOGS ---");
      if (foodDocs.isNotEmpty) {
        for (var doc in foodDocs) {
          final mealTime = _parseTimestamp(doc['timestamp']);
          final dateString = mealTime == null
              ? 'Unknown date'
              : DateFormat('MMMM d, yyyy').format(mealTime);
          // Format the date if you have one, or just list the macros
          contextBuilder.writeln(
            "- [$dateString] ${doc['mealName']} (${doc['mealType']}): ${doc['calories']} kcal "
            "(P: ${doc['protein']}g, C: ${doc['carbs']}g, F: ${doc['fat']}g)",
          );
        }
      } else {
        contextBuilder.writeln("No recent meals logged.");
      }
      contextBuilder.writeln("");

      // ════════════════════════════════════════════════════════════════════════
      // 4. FETCH RECENT WORKOUTS (Last 5 workouts)
      // ════════════════════════════════════════════════════════════════════════
      final workoutDocs = await _fetchRecentLogs(
        userId: userId,
        collectionName: 'workout_logs',
        windowStart: windowStart,
        limit: 5,
      );

      contextBuilder.writeln("--- RECENT WORKOUT ACTIVITY ---");
      if (workoutDocs.isNotEmpty) {
        for (var doc in workoutDocs) {
          final workoutTime = _parseTimestamp(doc['timestamp']);
          final dateString = workoutTime == null
              ? 'Unknown date'
              : DateFormat('MMMM d, yyyy').format(workoutTime);
          // Format the date if you have one, or just list the macros
          contextBuilder.writeln(
            "- [$dateString] ${doc['exerciseName']}: ${doc['durationMinutes']} mins, "
            "burned ${doc['caloriesBurned']} kcal.",
          );
        }
      } else {
        contextBuilder.writeln("No recent workouts logged.");
      }
    } catch (e) {
      debugPrint("❌ Error fetching user medications: $e");
    }
    return contextBuilder.toString();
  }

  Future<String> sendMessage(String message) async {
    try {
      final contextData = await _getUserHealthContext();
      final String todayDate = DateFormat(
        'MMMM d, yyyy',
      ).format(DateTime.now());

      final augmentedPrompt =
          '''
      [SYSTEM DIRECTIVE - DO NOT READ THIS OUT LOUD]
      Today's current date is: $todayDate. 
      Use this to calculate "today", "yesterday", or specific days of the week.
      If the user asks for a specific date, ONLY summarize data from that specific date.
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
      // Print the error to console so you can debug it (e.g., API Key issues)
      debugPrint("❌ Chat Service Error: $e");
      return "Error: Unable to connect. Please check your internet or API Key.";
    }
  }
}
