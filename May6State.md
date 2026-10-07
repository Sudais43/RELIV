# May 6 State

## Purpose

This document is the working guide for the Reliv app refactor and ongoing analysis. It captures the current feature set, how the app is wired today, the main data flows, the recent fixes, known risks, and the next checks we should run before adding more features.

## Current Goal

The current direction is to keep Reliv offline-first and service-driven while reducing wiring mistakes in `main.dart` and improving the reliability of the exercise, workout, nutrition, medication, profile, and analytics flows.

That means the app should follow this structure:

- Hive stores the local source of truth.
- Services validate, normalize, and compute.
- Providers expose state to the UI.
- Screens render data and trigger actions, but do not duplicate business logic.
- Startup code in `main.dart` should only bootstrap adapters, boxes, services, and providers.

## App Architecture

### Stack

- Flutter UI
- Provider for state management
- Hive for offline persistence
- Firebase for auth, sync, and backend support
- Local notifications for reminders
- Health plugin access for step and heart-rate data
- Gemini / AI features for health chat

### Core Layers

1. **Models** define Hive objects, adapters, and serialized fields.
2. **Services** own validation, search, aggregation, notifications, and metrics.
3. **Providers** bridge storage and UI state.
4. **Screens** render the app experience.
5. **Repositories** handle local CRUD and sync where used.

## Feature Guide

### Authentication and App Entry

#### What it does

- Handles sign-in, sign-up, reset password, and logout.
- Routes users through onboarding and profile setup before the main app when needed.
- Uses Firebase auth state to decide which screen to show.

#### Main files and flow

- `auth_gate.dart` decides the first visible screen.
- `login_screen.dart`, `enhanced_login_screen.dart` handle sign-in.
- `register_screen.dart`, `enhanced_register_screen.dart` handle account creation.
- `forgot_password_screen.dart`, `reset_password_screen.dart` handle recovery.
- `main.dart` initializes Firebase, Hive, notifications, and providers before `AuthGate` runs.

#### Notes

- The auth layer is the entry point for everything else.
- Profile completion is part of the post-auth flow.

### Profile

#### What it does

- Stores personal health profile data in Hive.
- Makes profile values available to calorie calculations and onboarding.
- Syncs profile state through the provider/repository layer where configured.

#### Main files

- `features/profile/models/user_profile_model.dart`
- `features/profile/provider/profile_provider.dart`
- `features/profile/screens/profile_setup_screen.dart`
- `features/profile/screens/edit_profile_screen.dart`

#### Data use

- Weight is used in calorie estimates.
- Age, height, gender, activity level, and health notes help shape the user profile.
- Profile completion gates the main app flow.

### Exercise Logging

#### What it does

- Stores a seeded exercise catalog in Hive.
- Lets users search exercises offline.
- Creates exercise logs with calories computed from MET, duration, and weight.
- Prevents duplicate entries and cleans invalid logs.

#### Main files

- `features/exercise/models/exercise_model.dart`
- `features/exercise/models/exercise_log_model.dart`
- `core/services/exercise_service.dart`
- `core/services/log_service.dart`
- `core/services/analytics_service.dart`
- `features/activity/screens/add_activity_screen.dart`

#### How it works

1. `ExerciseService` seeds and indexes `exercises.json` into the `exercises` box.
2. Search queries are normalized and matched against the in-memory index.
3. The activity screen shows filtered exercises and highlights the search match.
4. The user enters duration and optionally uses the stored profile weight.
5. `AnalyticsService` computes calories from the MET formula.
6. `LogService.addLog()` validates the exercise exists before writing.
7. Duplicate submissions are blocked with a short fingerprint window.
8. Orphan logs are cleaned if they reference a missing exercise.

#### Current UX

- Search highlighting is enabled.
- A no-results message is shown when nothing matches.
- A repeat-last-activity action can repopulate the form from the most recent log.

### Workout Tracking

#### What it does

- Stores workout plans and workout completion logs.
- Supports plan-based and exercise-based workout workflows.
- Keeps the workout data separate from the offline exercise catalog.

#### Main files

- `features/workout/models/workout_model.dart`
- `features/workout/models/workout_log_model.dart`
- `features/workout/screens/create_workout_screen.dart`
- `features/workout/screens/active_workout_screen.dart`
- `features/logs/provider/workout_provider.dart`

#### Important distinction

- `workout_model.dart` defines its own `Exercise` type for workout plans.
- `exercise_model.dart` defines the searchable exercise catalog used for logging.
- Both generated adapters currently need careful aliasing in `main.dart`.

### Nutrition and Meal Plans

#### What it does

- Lets the user log meals.
- Tracks calories and macros for nutrition entries.
- Shows meal-plan templates and meal-plan detail pages.

#### Main files

- `features/nutrition/models/food_model.dart`
- `features/nutrition/models/meal_plan_model.dart`
- `features/logs/provider/nutrition_provider.dart`
- `features/logs/screens/meal_plan_details_screen.dart`
- `features/logs/widgets/add_meal_sheet.dart`
- `features/logs/screens/logs_screen.dart`

#### How it works

- Meals are stored in Hive under `food_logs`.
- Meal-plan templates are loaded into the UI as reference content.
- The provider handles log loading, updates, and sync behavior.
- Add-meal flows are kept lightweight so users can log quickly.

### Medication

#### What it does

- Stores medication schedules.
- Schedules local reminder notifications.
- Supports medication-related logs and adherence tracking.

#### Main files

- `features/medication/models/medication_model.dart`
- `features/logs/models/medication.dart`
- `features/logs/provider/meds_provider.dart`
- `core/services/notification_service.dart`
- `core/services/medicine_notification_handler.dart`
- `features/logs/screens/logs_screen.dart`

#### How it works

- Medications are saved locally and can be synced.
- Reminder scheduling is handled by `NotificationService`.
- The handler listens for notification interactions and triggers the related logic.

### Dashboard and Analytics

#### What it does

- Gives a quick health summary on the home dashboard.
- Shows burned calories, consumed calories, and net balance.
- Provides a deeper analytics view for exercise logs and grouped results.
- Uses time ranges such as today and this week.

#### Main files

- `features/home/screens/dashboard_screen.dart`
- `features/home/screens/analytics_screen.dart`
- `features/home/screens/progress_screen.dart`
- `core/services/analytics_service.dart`

#### Dashboard behavior

- Shows a greeting and profile-aware data.
- Displays burned and consumed calorie cards.
- Computes net calories through service calls.
- Includes additional health tiles such as steps, heart rate, exercise count, and medication count where available.
- Uses a today/week toggle for range-based views.

#### Analytics behavior

- Uses service-only calculations.
- Displays grouped calories by exercise.
- Shows recent logs in a range.
- Avoids widget-side calorie math.

#### Core analytics rules

- Calories use the MET formula: MET × weight kg × duration hours.
- Today is computed using the current date boundaries.
- Weekly views are range-based and centralized in the service layer.

### Health Data

#### What it does

- Reads device health metrics such as steps and heart rate.
- Normalizes health data for display in the dashboard and related views.

#### Main files

- `core/services/health_service.dart`
- `core/services/health_data_service.dart`

#### Notes

- Health data is optional and dependent on permissions and device support.
- The app should degrade gracefully if health data is unavailable.

### AI and Chat

#### What it does

- Provides a health-oriented assistant/chat experience.
- Pulls in context from app data where configured.
- Can guide users on health-related questions.

#### Main files

- `features/ai/services/chat_service.dart`
- `features/ai/screens/ai_chat_screen.dart`
- related widgets under `features/ai/widgets/`

#### Notes

- The codebase currently has a security concern if any API key fallback is hardcoded.
- This area should be reviewed before expanding production usage.

### Camera and OCR

#### What it does

- Provides a camera/document capture path.
- Supports future meal or prescription extraction workflows.

#### Main files

- `features/camera/screens/camera_screen.dart`

#### Notes

- The flow exists, but it is not fully tied to a complete production OCR pipeline yet.

### Settings and Debug

#### What it does

- Lets the user change theme mode.
- Supports logout and clear-data flows.
- Includes debug tools for development and validation.

#### Main files

- `features/settings/screens/settings_screen.dart`
- `features/settings/screens/debug_screen.dart`
- `features/settings/provider/theme_mode_provider.dart`

#### Important behavior

- Clear-data wipes Hive boxes.
- Exercise cache reseeding runs after reset.
- Transient duplicate-log state is also cleared.
- Theme changes are applied through `ThemeModeProvider`.

## Services Reference

### `ExerciseService`

- Seeds the exercise catalog from `lib/sample_data/exercises.json`.
- Builds the search index and in-memory cache.
- Provides lookup and search helpers.
- Owns the exercises box lifecycle in the current direction.

### `LogService`

- Validates exercise existence before writing logs.
- Prevents rapid duplicate logs.
- Cleans invalid logs that reference missing exercises.
- Tracks transient state for duplicate detection.

### `AnalyticsService`

- Central source for calorie calculations.
- Provides day/week range totals.
- Groups calories by exercise.
- Returns logs for date ranges.
- Exposes balance/progress helpers for the UI.

### `NotificationService`

- Schedules local reminders.
- Handles permission and scheduling behavior.
- Integrates with the medicine notification handler.

### `HealthService` and `HealthDataService`

- Fetch and normalize device health data.
- Feed dashboard metrics and broader health aggregation.

### `DataReferenceService`

- Preloads meal and reference content.
- Supports app startup with seed/reference datasets.

## Providers Reference

- `ProfileProvider` manages the profile model.
- `MedsProvider` manages medications.
- `NutritionProvider` manages meal logs.
- `WorkoutProvider` manages workout logs.
- `ThemeModeProvider` manages UI theme selection.

These providers are created in `main.dart` and are the bridge from app state to the UI.

## Repositories and Persistence

### Local storage

- Hive is the main offline store.
- Each model has a type adapter and a designated box.
- JSON assets are used for seeded reference data.

### Remote sync

- Firebase is used for auth and sync support where enabled.
- Sync is generally asynchronous so the app remains usable offline.

### Main Hive boxes

- `user_profile`
- `settings`
- `medications`
- `medication_logs`
- `food_logs`
- `activity_logs`
- `exercise_logs`
- `workout_plans`
- `meal_plans`
- `workout_logs`
- `exercises`

## Current Bootstrapping Path

`main.dart` currently performs the following startup sequence:

1. Initialize Flutter bindings.
2. Initialize Firebase.
3. Activate Firebase App Check.
4. Initialize notification services.
5. Initialize Hive.
6. Register all Hive adapters.
7. Open all Hive boxes.
8. Preload reference meal data.
9. Initialize `ExerciseService`.
10. Start the provider tree.
11. Launch `AuthGate` inside `MyApp`.

## Recent Work Completed In This Session

- Centralized exercise logging validation.
- Added duplicate-log prevention.
- Added orphan-log cleanup.
- Added range-based analytics helpers.
- Rewrote analytics and dashboard screens to use service data.
- Improved activity logging UX.
- Wired clear-data resets back into service state.
- Investigated and resolved adapter and box aliasing issues in `main.dart`.
- Replaced the original short state note with this guide.

## Current Risks and Caveats

### High priority

- `ExerciseAdapter` exists in more than one model library, so imports must stay explicit.
- Adapter registration should be checked whenever a new Hive model is added.
- `WorkoutLogAdapter` must stay tied to `workout_log_model.dart`.
- API key handling in AI-related code should not rely on hardcoded fallback values.

### Medium priority

- Some services still rely on in-memory caches that need reset after data wipes.
- Health permissions can vary by device and OS version.
- Meal-plan persistence is still limited compared to the rest of the offline data model.

### Low priority

- Large log sets may eventually need pagination or a more selective query strategy.
- Some technical warnings elsewhere in the project are unrelated to the current refactor and can be handled separately.

## What We Should Do Next

1. Run a clean analyzer/build pass after the current adapter cleanup.
2. Keep `main.dart` limited to startup wiring and avoid adding more generated-file imports there.
3. Verify that every Hive model has a unique, correctly registered adapter.
4. Review AI-related credential handling before expanding those features.
5. Decide whether meal plans and workout plan editing should become persisted user data or remain reference content.
6. Add focused tests or validation checks around the exercise logging and analytics services.

## Analysis Questions Going Forward

- Which data should remain reference-only and which should become user-editable Hive content?
- Do we want the workout `Exercise` model renamed to avoid adapter collisions permanently?
- Should profile validation block exercise logging when weight is missing or invalid?
- Should the analytics view grow into charts, trends, or exportable summaries?
- Which screens need stronger permission handling for health and notification flows?

## Summary

Reliv is currently an offline-first Flutter health app built around Hive, Provider, Firebase, and a service-driven analytics layer. The exercise system is the cleanest example of the architecture direction: seeded data in Hive, validation in services, and read-only rendering in the UI. The main remaining work is to keep the adapter wiring explicit, validate the startup path, and decide which secondary features should become first-class persisted workflows.
