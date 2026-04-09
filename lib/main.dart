// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reliv/auth_gate.dart';
import 'package:reliv/firebase_options.dart';
import 'package:provider/provider.dart';
import 'features/logs/provider/meds_provider.dart';
import 'features/logs/provider/nutrition_provider.dart';
import 'features/logs/provider/workout_provider.dart';
import 'features/profile/provider/profile_provider.dart';
import 'features/medication/models/medication_model.dart';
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

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseAppCheck.instance.activate(androidProvider: AndroidProvider.debug);

    await GoogleSignIn.instance.initialize().catchError((e) {
      debugPrint("GoogleSignIn init error: $e");
    });

    await NotificationService().init();

    await Hive.initFlutter();

    Hive.registerAdapter(MedicationAdapter());
    Hive.registerAdapter(FoodLogAdapter());
    Hive.registerAdapter(ActivityLogAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(WorkoutPlanAdapter());
    Hive.registerAdapter(ExerciseAdapter());
    Hive.registerAdapter(MealPlanAdapter());
    Hive.registerAdapter(WorkoutLogAdapter());

    await Hive.openBox<UserProfile>('user_profile');
    await Hive.openBox('settings');
    await Hive.openBox<Medication>('medications');
    await Hive.openBox<FoodLog>('food_logs');
    await Hive.openBox<ActivityLog>('activity_logs');
    await Hive.openBox<WorkoutPlan>('workout_plans');
    await Hive.openBox<MealPlan>('meal_plans');
    await Hive.openBox<WorkoutLog>('workout_logs');

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MedsProvider()),
          ChangeNotifierProvider(create: (_) => NutritionProvider()),
          ChangeNotifierProvider(create: (_) => WorkoutProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e, stackTrace) {
    debugPrint('Initialization error: $e');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Text(
                'App Initialization Failed:\n\n$e\n\n$stackTrace',
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}
