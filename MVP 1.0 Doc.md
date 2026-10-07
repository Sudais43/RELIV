# MVP 1.0 Doc

## Purpose of this document
This document is designed as a high-context handoff for advanced code-review and product-improvement models (including Claude). It explains the app textually and semantically, including architecture, feature flows, data contracts, major widgets, state management, persistence, backend touch points, and implementation boundaries.

---

## 1. Product Summary
Reliv is an AI-assisted health companion built with Flutter. It combines local-first health logging, Firebase-backed authentication and optional cloud sync, medication reminders, OCR-assisted prescription entry, analytics dashboards, and a chat experience that uses model-generated responses with user health context.

Primary user goals:
- Track medications, nutrition, and workouts daily.
- View progress and trends.
- Receive reminders.
- Use AI chat for health guidance contextually tied to user data.
- Personalize the app via profile and appearance settings.

---

## 2. Runtime Platforms and Stack

### Frontend
- Flutter, Material 3 UI
- Provider for app state
- Animate_do for entrance animations
- FL Chart for analytics visualizations
- Google Fonts for typography

### Local persistence
- Hive (typed model boxes and plain settings box)

### Cloud/backend
- Firebase Auth for sign-in and session state
- Firestore for syncing profile and logs
- Firebase App Check enabled in debug mode in current build

### Device capabilities
- Local notifications for medication reminders
- Camera/gallery plus OCR via ML Kit for prescription extraction

### AI
- Google Generative AI client used in chat flow
- Chat context built from Firestore profile, meds, food, and workouts

---

## 3. High-Level Architecture

### Architectural style
Feature-first modular Flutter app with clear layering inside each feature:
- UI layer: screens, tabs, widgets, sheets
- State layer: ChangeNotifier providers
- Data layer: repositories
- Domain data: Hive models

Cross-cutting core modules:
- Theming system and color tokens
- Notification service
- Diagnostics helpers
- Auth gate and app bootstrap

### Navigation shell
Main app uses a non-scrollable PageView with bottom nav in MainScaffold:
1. Home
2. Logs
3. Insights
4. AI
5. Settings

### Auth gating sequence
AuthGate decides entry flow:
- If authenticated:
  - If profile exists: enter MainScaffold
  - Else: profile setup flow
- If unauthenticated:
  - If onboarding complete setting true: login screen
  - Else: onboarding flow

---

## 4. App Bootstrap and Dependency Graph

Entry: lib/main.dart

Boot steps:
1. WidgetsFlutterBinding.ensureInitialized
2. Firebase.initializeApp using generated firebase_options.dart
3. Firebase App Check activate (android debug provider currently)
4. GoogleSignIn.instance.initialize
5. NotificationService init
6. Hive init and adapters registration
7. Hive boxes opened
8. MultiProvider mounted
9. MaterialApp launched

Providers mounted at app root:
- MedsProvider
- NutritionProvider
- WorkoutProvider
- ProfileProvider
- ThemeModeProvider

Theme system:
- AppTheme.lightTheme and AppTheme.darkTheme
- MaterialApp.themeMode fed by ThemeModeProvider
- Theme preference persisted in Hive settings box under key theme_mode

---

## 5. Data Model Contracts (Hive + Sync)

### Medication
File: lib/features/medication/data/models/medication_model.dart
Fields:
- name
- dosage
- time
- medicineId optional
- instructions optional
- isSynced bool
- id optional (auto generated with MED_ prefix)

### FoodLog
File: lib/features/nutrition/data/models/food_model.dart
Fields:
- mealName
- timestamp
- mealType
- calories optional
- protein optional
- carbs optional
- fat optional
- isCompleted bool
- isSynced bool
- id string (NUT_ prefix)
- quantity double

### ActivityLog
File: lib/features/activity/data/models/activity_model.dart
Fields:
- activityName
- durationMinutes
- timestamp
- caloriesBurned optional
- isSynced bool
- id string

### WorkoutLog
File: lib/features/workout/data/models/workout_log_model.dart
Fields:
- id string (WRK_ prefix)
- exerciseName
- timestamp
- durationMinutes
- caloriesBurned
- sets optional
- reps optional
- weight optional
- isSynced bool

### WorkoutPlan and Exercise
File: lib/features/workout/data/models/workout_model.dart
WorkoutPlan fields:
- id, title, description, difficulty
- durationMinutes, caloriesBurned
- exercises list
Exercise fields:
- name, sets, reps, restSeconds, isCompleted

### MealPlan
File: lib/features/nutrition/data/models/meal_plan_model.dart
Fields:
- id, title, description, tag
- calories string
- mealsCount
- iconCode and colorValue
- sampleMeals optional list

### UserProfile
File: lib/features/profile/data/models/user_profile_model.dart
Fields:
- name, age, gender
- weightKg, heightCm
- allergies list
- conditions list
- ethnicity optional
- activityLevel
- sleepWindow optional
- mealTimings optional
- stressLevel optional

---

## 6. Local Storage and Box Map

Opened boxes in main.dart:
- user_profile
- settings
- medications
- food_logs
- activity_logs
- workout_plans
- meal_plans
- workout_logs

Extra box opened by AI chat feature at runtime:
- chat_history

Semantics:
- settings stores onboarding_complete and theme_mode (and potentially additional flags)
- user_profile stores current_user profile object
- domain logs are local-first and synced opportunistically to Firestore

---

## 7. State Management Semantics

Provider pattern is consistent:
- Providers load local data on init
- Providers optionally sync unsynced records if user exists
- Add operations write local first, notify UI, then attempt cloud sync
- Delete operations attempt cloud delete when user exists, then remove local

Providers:
- MedsProvider
- NutritionProvider
- WorkoutProvider
- ProfileProvider
- ThemeModeProvider

Important semantic behavior:
- Dashboard medicine count now reads from MedsProvider to stay in lockstep with Logs tab additions.

---

## 8. Backend and Sync Architecture

### Authentication
Current active auth implementation is Firebase Auth in:
- lib/features/auth/data/services/auth_service.dart

Supported flows:
- Email/password sign up
- Email/password sign in
- Google sign in
- Sign out
- Password reset

### Firestore sync namespaces
Per-user collections used by repositories/services:
- users/{uid}
- users/{uid}/medications
- users/{uid}/food_logs
- users/{uid}/workout_logs

AI chat service also reads these for context.

### Offline-first semantics
All main logging features operate without immediate network and use isSynced flags for delayed sync attempts.

---

## 9. Feature Deep Dive

## 9.1 Authentication and Session
Key files:
- lib/auth_gate.dart
- lib/features/auth/data/services/auth_service.dart
- lib/features/auth/domain/utils/auth_error_handler.dart
- lib/features/auth/domain/utils/validators.dart
- lib/features/auth/presentation/screens/enhanced_login_screen.dart
- lib/features/auth/presentation/screens/enhanced_register_screen.dart
- lib/features/auth/presentation/screens/forgot_password_screen.dart
- lib/features/auth/presentation/screens/reset_password_screen.dart

Behavior:
- AuthGate listens to Firebase authStateChanges.
- Login/Register screens include richer UI with validation.
- Error handler now maps Google sign-in canceled and account reauth failures separately.

## 9.2 Onboarding
Key files:
- lib/features/onboarding/presentation/screens/onboarding_screen.dart
- lib/features/onboarding/presentation/widgets/onboarding_content.dart

Behavior:
- Guided intro flow.
- Completion persisted in settings box onboarding_complete.

## 9.3 Profile
Key files:
- lib/features/profile/presentation/screens/profile_setup_screen.dart
- lib/features/profile/presentation/screens/edit_profile_screen.dart
- lib/features/profile/presentation/provider/profile_provider.dart
- lib/features/profile/data/repositories/profile_repository.dart

Behavior:
- Profile saved locally and synced to Firestore when authenticated.
- AuthGate routes users into setup if profile missing.

## 9.4 Home Dashboard
Key files:
- lib/features/home/presentation/screens/dashboard_screen.dart
- lib/features/home/presentation/screens/main_scaffold.dart
- lib/features/home/presentation/widgets/mood_summary_card.dart
- lib/features/home/presentation/widgets/medication_summary_card.dart

Behavior:
- Personalized greeting.
- Daily log summary sections.
- Progress cards for meds, exercise, nutrition.
- Quick route to Logs tabs and analytics.
- Add Prescription CTA opens OCR/camera flow.

## 9.5 Logs Hub
Key files:
- lib/features/logs/presentation/screens/logs_screen.dart
- lib/features/logs/presentation/tabs/meds_tab.dart
- lib/features/logs/presentation/tabs/nutrition_tab.dart
- lib/features/logs/presentation/tabs/workout_tab.dart

Behavior:
- Tabbed inner navigation for Meds/Nutrition/Workout.
- Each tab has add flows, list views, and summary cards.

### Meds details
Files:
- add_medicine_sheet.dart
- add_prescription_sheet.dart
- medication_card.dart
- reminder_setup_sheet.dart
- meds_provider.dart
- meds_repository.dart

Behavior:
- Manual add and OCR-based add.
- Local save + sync attempt.
- Reminder setup via notifications.

### Nutrition details
Files:
- add_meal_sheet.dart
- macro_summary_card.dart
- water_intake_widget.dart
- meal_plan_card.dart
- meal_plan_details_screen.dart
- nutrition_provider.dart
- nutrition_repository.dart

Behavior:
- Log meals with macros.
- Daily aggregation for calories/macros.
- Meal plan browsing and detail screens.

### Workout details
Files:
- add_exercise_sheet.dart
- create_workout_screen.dart
- active_workout_screen.dart
- workout_card.dart
- workout_provider.dart
- workout_repository.dart

Behavior:
- Log daily exercise entries.
- Create and run workout plans.
- Delete and sync handling.

## 9.6 Insights and Analytics
Primary file:
- lib/features/analytics/presentation/screens/analytics_screen.dart

Behavior:
- Daily intake vs burn analysis.
- Pie/line chart visualizations.
- Medication adherence card (currently heuristic/mocked percentage logic).
- Uses Hive listenables for near-real-time refresh.

## 9.7 AI Chat
Primary files:
- lib/features/ai/presentation/screens/ai_chat_screen.dart
- lib/features/ai/data/models/chat_message.dart
- lib/features/ai/presentation/widgets/date_divider.dart

Behavior:
- Local chat history persistence in chat_history box.
- Pulls user context from Firestore profile and logs before generating response.
- Includes typing indicator and staged UI updates.

Important note:
- AI key and model setup currently happen in code path; this should be reviewed for key management hardening.

## 9.8 OCR Prescription Scan
Primary file:
- lib/features/ocr/presentation/screens/camera_screen.dart

Behavior:
- Capture or gallery image.
- OCR extraction using ML Kit.
- Extracted text mapped to medication draft and then saved through MedsProvider.

## 9.9 Settings and Debug
Primary files:
- lib/features/settings/presentation/screens/settings_screen.dart
- lib/features/settings/presentation/screens/debug_screen.dart
- lib/features/settings/presentation/provider/theme_mode_provider.dart

Behavior:
- Medical profile edit route.
- Notification toggle UI.
- Appearance chooser (System/Light/Dark) with persistence.
- Clear local data action.
- Logout action.

---

## 10. Widget and UI Inventory by Feature

This section lists the main custom widgets/screens/sheets for semantic indexing.

### Home
- DashboardScreen
- MainScaffold
- HomeScreen
- ProgressScreen
- HomePage
- MoodSummaryCard
- MedicationSummaryCard
- Home AnalyticsScreen (legacy/alternate screen path)

### Logs
- LogsScreen
- MedsTab
- NutritionTab
- WorkoutTab
- AddMedicineSheet
- AddPrescriptionSheet
- AddMealSheet
- AddExerciseSheet
- MedicationCard
- MacroSummaryCard
- WaterIntakeWidget
- MealPlanCard
- MealPlanDetailsScreen
- ReminderSetupSheet

### Workout
- WorkoutCard
- CreateWorkoutScreen
- ActiveWorkoutScreen

### Nutrition
- FoodLogList
- AddFoodScreen

### Medication
- AddMedicationScreen
- MedicationListView
- MedicationList

### Analytics
- AnalyticsScreen
- ResonanceOrb widget module
- Internal helper widgets in analytics screen (InsightCard, StatCard, etc.)

### AI
- AIChatScreen
- DateDivider

### Auth
- EnhancedLoginScreen
- EnhancedRegisterScreen
- ForgotPasswordScreen
- ResetPasswordScreen
- LoginScreen (legacy)
- RegisterScreen (legacy)
- LoginPage (legacy)

### Profile
- ProfileSetupScreen
- EditProfileScreen

### Onboarding
- OnboardingScreen
- OnboardingContent

### Settings
- SettingsScreen
- DebugScreen

### Core reusable
- GlassCard

---

## 11. Data Flow Semantics (End-to-End)

### Medication add flow (manual)
1. User opens Logs > Meds > Add Medicine
2. Sheet builds Medication object
3. Calls MedsProvider.addMedication
4. Repository writes to Hive medications
5. UI updates via provider notifyListeners
6. If authenticated, sync to Firestore users/{uid}/medications
7. Dashboard reflects count via provider-backed med count

### Meal log flow
1. User opens add meal sheet
2. Creates FoodLog
3. NutritionProvider.addFoodLog local save
4. Optional Firestore sync
5. Nutrition tab and analytics update via provider/listenable data

### Workout log flow
1. User logs exercise in workout tab
2. WorkoutProvider.addWorkoutLog local save
3. Optional Firestore sync
4. Workout summaries and analytics update

### Theme mode flow
1. User selects mode in Settings > Appearance
2. ThemeModeProvider persists mode in settings box
3. notifyListeners triggers MaterialApp rebuild
4. App switches immediately irrespective of system when Light or Dark selected

---

## 12. Error Handling and Operational Notes

- Auth errors are normalized in auth_error_handler.dart.
- Google sign-in handling differentiates canceled vs account reauth failure by inspecting exception description.
- Providers guard cloud sync with current authenticated user checks.
- If cloud calls fail, local-first data remains intact.

---

## 13. Known Technical Risks and Refactor Opportunities

1. Legacy/duplicate screens and auth files exist and may confuse future routing consistency.
2. Mixed historical backend references (some docs mention Supabase while runtime auth uses Firebase).
3. AI key handling should move out of client code for production hardening.
4. Some analyzer infos/warnings remain in unrelated files and can be cleaned for maintenance quality.
5. Certain analytics assumptions are placeholder (for example medication adherence heuristic).

---

## 14. Semantic Knowledge Graph (Entity Map)

Entities:
- User
- UserProfile
- Medication
- FoodLog
- WorkoutLog
- ActivityLog
- WorkoutPlan
- MealPlan
- ChatMessage
- AppSetting

Relationships:
- User owns UserProfile
- User owns many Medication, FoodLog, WorkoutLog in Firestore subcollections
- Providers manage local collections and sync status of domain entities
- Dashboard aggregates Medication, FoodLog, WorkoutLog for same-day summaries
- Analytics aggregates FoodLog + ActivityLog + WorkoutLog for trends
- AIChat consumes profile + medication + nutrition + workout context
- Settings controls AppSetting including onboarding_complete and theme_mode

---

## 15. Full Source Index for Claude (Important Files)

### Entrypoints
- lib/main.dart
- lib/auth_gate.dart

### Core
- lib/core/presentation/theme/app_theme.dart
- lib/core/presentation/theme/color_system.dart
- lib/core/presentation/widgets/glass_card.dart
- lib/core/data/services/notification_service.dart
- lib/core/shared/utils/system_diagnostics.dart

### Providers
- lib/features/logs/presentation/provider/meds_provider.dart
- lib/features/logs/presentation/provider/nutrition_provider.dart
- lib/features/logs/presentation/provider/workout_provider.dart
- lib/features/profile/presentation/provider/profile_provider.dart
- lib/features/settings/presentation/provider/theme_mode_provider.dart

### Repositories
- lib/features/logs/data/repositories/meds_repository.dart
- lib/features/logs/data/repositories/nutrition_repository.dart
- lib/features/logs/data/repositories/workout_repository.dart
- lib/features/profile/data/repositories/profile_repository.dart

### Models
- lib/features/medication/data/models/medication_model.dart
- lib/features/nutrition/data/models/food_model.dart
- lib/features/activity/data/models/activity_model.dart
- lib/features/workout/data/models/workout_log_model.dart
- lib/features/workout/data/models/workout_model.dart
- lib/features/nutrition/data/models/meal_plan_model.dart
- lib/features/profile/data/models/user_profile_model.dart
- lib/features/ai/data/models/chat_message.dart

### Major screens
- lib/features/home/presentation/screens/dashboard_screen.dart
- lib/features/logs/presentation/screens/logs_screen.dart
- lib/features/analytics/presentation/screens/analytics_screen.dart
- lib/features/ai/presentation/screens/ai_chat_screen.dart
- lib/features/settings/presentation/screens/settings_screen.dart
- lib/features/profile/presentation/screens/profile_setup_screen.dart
- lib/features/auth/presentation/screens/enhanced_login_screen.dart
- lib/features/auth/presentation/screens/enhanced_register_screen.dart
- lib/features/onboarding/presentation/screens/onboarding_screen.dart

---

## 16. Recommended Claude Prompt Seed (copy into your analysis run)
Please analyze this Flutter app as an MVP health product with local-first data and optional cloud sync. Focus on architecture quality, state consistency, data-model hygiene, UX consistency across tabs, auth correctness, sync safety, AI chat safety and privacy, and scalability. Identify:
- highest-risk technical debt
- fastest UX wins
- correctness bugs in business logic
- refactor plan preserving behavior
- migration path from MVP to production-grade architecture

---

## 17. Current MVP Positioning
MVP 1.0 is feature-rich and functionally broad: onboarding, auth, profile, logs, analytics, AI chat, OCR, reminders, settings, and themed UX are all present. The core implementation pattern is understandable and extensible, with clear opportunities to harden security, rationalize legacy code paths, and standardize architecture conventions for scale.
