// lib/main.dart
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:reliv/auth_gate.dart';
import 'package:reliv/firebase_options.dart';
import 'package:provider/provider.dart';
import 'features/logs/presentation/provider/meds_provider.dart';
import 'features/logs/presentation/provider/nutrition_provider.dart';
import 'features/logs/presentation/provider/workout_provider.dart';
import 'features/profile/presentation/provider/profile_provider.dart';
import 'features/medication/data/models/medication_model.dart';
import 'features/nutrition/data/models/food_model.dart';
import 'features/activity/data/models/activity_model.dart';
import 'features/logs/data/models/medication.dart' as MedicationLog;
import 'core/data/services/notification_service.dart';
import 'core/data/services/medicine_notification_handler.dart';
import 'core/presentation/theme/app_theme.dart';
import 'features/profile/data/models/user_profile_model.dart';
import 'features/workout/data/models/workout_model.dart';
import 'features/nutrition/data/models/meal_plan_model.dart';
import 'features/workout/data/models/workout_log_model.dart';
import 'features/logs/data/models/water_intake_log.dart';
import 'features/settings/presentation/provider/theme_mode_provider.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'core/data/services/data_reference_service.dart';
import 'core/data/services/exercise_service.dart';
import 'core/data/services/sync_service.dart';
import 'core/data/services/hive_legacy_adapters.dart';
import 'features/logs/data/models/prescription_record_model.dart';
import 'features/analytics/data/models/cached_insights_model.dart';
import 'core/data/services/local_data_handler.dart';
import 'core/data/services/meal_search_handler.dart';
import 'features/exercise/data/models/exercise_model.dart' as exercise_catalog;
import 'features/exercise/data/models/exercise_log_model.dart' as exercise_log;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseAppCheck.instance.activate(androidProvider: AndroidProvider.debug);

    // Google Sign-In initialization is handled automatically when needed
    // or can be configured via GoogleSignIn() constructor options.

    final notificationService = NotificationService();
    await notificationService.init();

    // Initialize medicine notification handler
    MedicineNotificationHandler().init(notificationService);

    await Hive.initFlutter();

    Hive.registerAdapter(MedicationAdapter());
    Hive.registerAdapter(FoodLogAdapter());
    Hive.registerAdapter(ActivityLogAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(WorkoutPlanAdapter());
    Hive.registerAdapter(ExerciseAdapter());
    Hive.registerAdapter(MealPlanAdapter());
    Hive.registerAdapter(WorkoutLogAdapter());
    Hive.registerAdapter(exercise_catalog.ExerciseAdapter());
    Hive.registerAdapter(exercise_log.ExerciseLogAdapter());
    Hive.registerAdapter(LegacyExerciseAdapterV52());

    // Register medication log adapter
    Hive.registerAdapter(MedicationLog.MedicationAdapter());
    Hive.registerAdapter(WaterIntakeLogAdapter());
    Hive.registerAdapter(PrescriptionRecordAdapter());
    Hive.registerAdapter(CachedInsightsAdapter());
    Hive.registerAdapter(DietDrugInteractionAdapter());

    // Device-wide settings and reference catalogs only — user data boxes
    // are opened per-UID via UserHiveScope.activateUser() after sign-in.
    await Hive.openBox('settings');
    await Hive.openBox<exercise_catalog.Exercise>(
      ExerciseService.exercisesBoxName,
    );

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MedsProvider()),
          ChangeNotifierProvider(create: (_) => NutritionProvider()),
          ChangeNotifierProvider(create: (_) => WorkoutProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()),
        ],
        child: const MyApp(),
      ),
    );

    unawaited(_runDeferredStartup(notificationService));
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

Future<void> _runDeferredStartup(
  NotificationService notificationService,
) async {
  try {
    final settingsBox = Hive.box('settings');
    final notificationsEnabled =
        settingsBox.get('notifications_enabled', defaultValue: true) == true;
    if (notificationsEnabled) {
      await notificationService.cancelDailyCheckIn();
      await notificationService.scheduleDailyCheckIn(skipToday: true);
      await notificationService.scheduleWaterIntakeReminders();
    } else {
      await notificationService.cancelAllMedicineNotifications();
    }

    await Future.wait([
      DataReferenceService.preloadReferenceData(),
      ExerciseService.instance.init(),
      LocalDataHandler.instance.initialize(),
      MealSearchHandler.instance.initialize(),
    ]);

    SyncService.instance.start();
  } catch (e, stackTrace) {
    debugPrint('Deferred initialization error: $e');
    debugPrint('$stackTrace');
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // TODO: implement didChangeAppLifecycleState
    if (state == AppLifecycleState.resumed) {
      if (!Hive.isBoxOpen('settings')) {
        return;
      }
      final notificationsEnabled =
          Hive.box(
            'settings',
          ).get('notifications_enabled', defaultValue: true) ==
          true;
      if (!notificationsEnabled) {
        return;
      }
      NotificationService().cancelDailyCheckIn();
      NotificationService().scheduleDailyCheckIn(skipToday: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeMode themeMode = ThemeMode.system;
    try {
      themeMode = context.watch<ThemeModeProvider>().themeMode;
    } on ProviderNotFoundException {
      // Can happen right after adding a new provider and using hot reload.
      // A hot restart will mount the new provider tree.
      themeMode = ThemeMode.system;
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Reliv — AI Health Companion',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}
