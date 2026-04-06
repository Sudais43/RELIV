// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reliv/auth_gate.dart';
import 'package:reliv/firebase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/medication/models/medication_model.dart'; // Import the model
import 'features/nutrition/models/food_model.dart';
import 'features/activity/models/activity_model.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/profile/models/user_profile_model.dart';
import 'features/workout/models/workout_model.dart';
import 'features/nutrition/models/meal_plan_model.dart';
import 'features/workout/models/workout_log_model.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
  );

  await GoogleSignIn.instance.initialize();
  
  // Initialize Notification Service
  await NotificationService().init();
  
  await Hive.initFlutter();

  // 1. Register the Adapter (BEFORE opening the box)
  Hive.registerAdapter(MedicationAdapter());
  Hive.registerAdapter(FoodLogAdapter());
  Hive.registerAdapter(ActivityLogAdapter());
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(WorkoutPlanAdapter());
  Hive.registerAdapter(ExerciseAdapter());
  Hive.registerAdapter(MealPlanAdapter());
  Hive.registerAdapter(WorkoutLogAdapter());

  // 2. Open the boxes
  await Hive.openBox<UserProfile>('user_profile');
  await Hive.openBox('settings');
  await Hive.openBox<Medication>('medications'); // Typed box
  await Hive.openBox<FoodLog>('food_logs'); // Typed box for food logs
  await Hive.openBox<ActivityLog>('activity_logs'); // Typed box for activity logs
  await Hive.openBox<WorkoutPlan>('workout_plans'); // Typed box for workout plans
  await Hive.openBox<MealPlan>('meal_plans'); // Typed box for meal plans
  await Hive.openBox<WorkoutLog>('workout_logs'); // Typed box for workout logs

  // Initialize Supabase (replace with your actual URL and anon key)
  await Supabase.initialize(
    url: 'https://urtssfqhrzpfezrfpwnr.supabase.co',
    anonKey: 'sb_publishable_Kg6ZaoccWDW2BEealbciBQ_MfNNWyLR',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Reliv — AI Health Companion',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Respects device brightness setting
      home: const AuthGate(),
    );
  }
}
