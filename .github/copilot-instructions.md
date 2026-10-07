# Reliv — AI Health Companion: AI Coding Instructions

## Core Mission & Architecture
Reliv is an **AI-driven Health Intelligence Layer** that builds a longitudinal user profile by correlating Medication, Nutrition, Activity, and Mood.
- **RAG Architecture**: Uses Retrieval-Augmented Generation to provide explainable, context-aware health guidance.
- **OCR Module**: Tesseract-powered digitization of physical prescriptions into structured data.
- **Feature-based Architecture**: Modular structure in `lib/features/` with a **Hub & Spoke** navigation model.

## Key Use Cases (Functional Goals)
- **UC-01 (OCR)**: Convert prescription images to digital records.
- **UC-02 (Planning)**: Generate holistic daily plans (diet + exercise) based on profile and medication.
- **UC-03 (Chatbot)**: Context-aware health querying grounded in personal history.
- **UC-04 (Correlation)**: Identify behavioral trends (e.g., mood vs. nutrition).
- **UC-05 (Profiling)**: Capture ethnicity, allergies, and chronic conditions for personalized AI reasoning.
- **Authentication (UC-09 to UC-14)**:
  - **UC-09/10**: Email/Password registration and login via `AuthService`.
  - **UC-11**: Password recovery using `authService.resetPassword(email)` and `ResetPasswordScreen`.
  - **UC-12**: Google Sign-In via `authService.signInWithGoogle()`.
  - **UC-13**: Auth state management handled by `AuthGate` listening to `onAuthStateChange`.
  - **UC-14**: Secure logout via `authService.signOut()`.
  - **Deep Linking**: Always include `redirectTo: 'io.supabase.reliv://login-callback/'` (or similar) in OAuth and reset password calls to prevent infinite loading or deep link failures.

## Architecture & Structure
- **`lib/features/`**: Feature-specific logic (auth, nutrition, mood, etc.).
  - Each feature typically has `screens/`, `widgets/`, `models/`, and `services/`.
- **`lib/core/`**: Shared utilities, constants, services, and theme.
- **`lib/auth_gate.dart`**: Handles authentication state and routing (Onboarding -> Login -> Main Hub).

## State Management & Persistence
- **Local Storage**: Use **Hive**. Boxes are opened in `main.dart`.
- **Reactivity**: Use `ValueListenableBuilder` with `box.listenable()` for UI updates when Hive data changes.
- **Backend**: Use **Supabase** for authentication and cloud sync.
- **Services**: Wrap external dependencies in service classes (e.g., `AuthService`, `NotificationService`).

## Design System ("Luxury" Philosophy)
- **Colors**: Access via `AppTheme.colors(context)`. Never hardcode colors.
- **Typography**: Use `AppTheme.header(context: context)`, `AppTheme.body(context: context)`, etc.
- **Components**:
  - Use `GlassCard` for primary content containers.
  - Use `FadeInDown` or `FadeInUp` from `animate_do` for screen entry animations.
- **Spacing**: Prefer generous padding (e.g., `padding: const EdgeInsets.all(24)`).

## Data Modeling (Hive)
- Models must use `@HiveType(typeId: X)` and `@HiveField(Y)`.
- **Critical**: After modifying models, run:
  ```powershell
  flutter pub run build_runner build --delete-conflicting-outputs
  ```
- Register adapters in `lib/main.dart` before opening boxes.

## Authentication Patterns
- **Validation**: Use `Validators` from `lib/features/auth/domain/utils/validators.dart`.
- **Error Handling**: Use `AuthErrorHandler.getErrorMessage(error)` for user-facing messages.
- **Auth State**: Listen to `Supabase.instance.client.auth.onAuthStateChange` in `AuthGate`.

## Key Files & Examples
- **Theme**: [lib/core/presentation/theme/app_theme.dart](lib/core/presentation/theme/app_theme.dart)
- **Color System**: [lib/core/presentation/theme/color_system.dart](lib/core/presentation/theme/color_system.dart)
- **Main Navigation**: [lib/features/home/presentation/screens/main_scaffold.dart](lib/features/home/presentation/screens/main_scaffold.dart)
- **Data Reference**: [lib/core/data/services/data_reference_service.dart](lib/core/data/services/data_reference_service.dart) (Pakistani food/activity data)
