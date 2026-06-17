# Chapter 3: System Analysis

## 3.1 Problem Overview

The Reliv system decomposes the Integration and Intelligence Gap into five analysable sub-problems, each mapped to an architectural concern:

| Sub-Problem | Description | Architectural Response |
|-------------|-------------|------------------------|
| **Data ingestion** | Capturing meds, meals, workouts, prescriptions, and biometrics from heterogeneous sources | Feature modules with forms, OCR pipelines, Health Connect API |
| **Local persistence** | Reliable storage when offline; isolation between device users | Hive with `UserHiveScope` (box suffix `_{uid}`) |
| **Cloud synchronisation** | Propagating local changes to central store for AI context | `SyncService` push sync to Firestore subcollections |
| **Context assembly & AI reasoning** | Selecting relevant history and generating safe guidance | Genkit `healthAssistant`, `buildHistoricalContext` |
| **Presentation & feedback** | Dashboards, insights charts, chat, explainable alerts | Material 3 UI, `AnalyticsScreen`, `AIChatScreen` |

```mermaid
flowchart LR
  Ingestion[Data Ingestion] --> Persistence[Hive Persistence]
  Persistence --> Sync[Firestore Sync]
  Sync --> Context[Context Assembly]
  Context --> AI[Gemini Reasoning]
  AI --> UI[Insights and Chat UI]
  Persistence --> UI
```

---

## 3.2 Functional Requirements

All functional requirements below reflect **implemented** features in the current codebase. Each requirement is assigned a traceable identifier (FR-*).

### 3.2.1 Authentication and Onboarding

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-AUTH-01 | The system shall allow users to register with email and password via Firebase Auth | High |
| FR-AUTH-02 | The system shall allow users to sign in with email/password or Google Sign-In | High |
| FR-AUTH-03 | The system shall support password reset via email link | Medium |
| FR-AUTH-04 | The system shall persist authenticated sessions across app restarts | High |
| FR-AUTH-05 | The system shall display onboarding content on first launch before login | Medium |

### 3.2.2 User Profile

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-PROF-01 | The system shall collect user demographics, anthropometrics, allergies, and conditions via a multi-step wizard | High |
| FR-PROF-02 | The system shall compute and display BMI and BMI category from height and weight | High |
| FR-PROF-03 | The system shall store health goal and target weight attributes | High |
| FR-PROF-04 | The system shall block main navigation until profile setup is complete | High |
| FR-PROF-05 | The system shall allow profile editing via Reliv Profile settings | Medium |
| FR-PROF-06 | The system shall sync profile document to `users/{uid}` in Firestore | High |

### 3.2.3 Medication Management

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-MED-01 | The system shall allow CRUD operations on scheduled medications | High |
| FR-MED-02 | The system shall search a local medicine catalog (`medicines_total.json`) | High |
| FR-MED-03 | The system shall schedule local push notifications for medication times | High |
| FR-MED-04 | The system shall log medication doses taken to `medication_logs` Hive box | High |
| FR-MED-05 | The system shall sync medications to `users/{uid}/medications` | High |
| FR-MED-06 | The system shall cancel notifications when a medication is discontinued | Medium |

### 3.2.4 Prescription OCR and Records

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-OCR-01 | The system shall capture prescription images and send them to Gemini via Genkit for analysis | High |
| FR-OCR-02 | The system shall extract text locally via ML Kit in the add-prescription sheet | Medium |
| FR-OCR-03 | The system shall persist prescription records to Hive and Firestore `prescription_records` | High |

### 3.2.5 Nutrition and Hydration

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-NUT-01 | The system shall log food entries with calories and macronutrients | High |
| FR-NUT-02 | The system shall display daily macro summary on the nutrition tab | High |
| FR-NUT-03 | The system shall support meal search from bundled JSON catalog | Medium |
| FR-NUT-04 | The system shall log water intake with Firestore sync | Medium |
| FR-NUT-05 | The system shall sync food logs to `users/{uid}/food_logs` | High |

### 3.2.6 Exercise and Workout

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-WKT-01 | The system shall log workout sessions with duration and calories burned | High |
| FR-WKT-02 | The system shall provide an exercise catalog with MET-based calorie estimation | High |
| FR-WKT-03 | The system shall support active workout tracking screen | Medium |
| FR-WKT-04 | The system shall sync workout logs to Firestore | High |

### 3.2.7 Health Metrics (Device)

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-HLT-01 | The system shall read daily and weekly step counts from Health Connect / HealthKit | High |
| FR-HLT-02 | The system shall display calories vs steps weekly comparison on Home dashboard | High |
| FR-HLT-03 | The system shall request and handle health permissions with user-facing status | Medium |

### 3.2.8 AI and Insights

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-AI-01 | The system shall provide a conversational AI interface calling `healthAssistant` Cloud Function | High |
| FR-AI-02 | The system shall fetch and cache daily AI insights with log fingerprint invalidation | High |
| FR-AI-03 | The system shall parse and display diet–drug interaction alerts from structured AI metrics | High |
| FR-AI-04 | The system shall allow saving AI meal and exercise plan suggestions to local Hive | Medium |
| FR-AI-05 | The system shall compute and display a composite health score on Insights screen | High |
| FR-AI-06 | The system shall sync local logs to Firestore before AI refresh to ensure current context | High |

### 3.2.9 System Services

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-SYS-01 | The system shall isolate Hive data per Firebase UID | High |
| FR-SYS-02 | The system shall push unsynced records to Firestore on timer, connectivity, and auth events | High |
| FR-SYS-03 | The system shall support light/dark/system theme selection | Low |
| FR-SYS-04 | The system shall schedule daily check-in and water intake reminder notifications | Medium |
| FR-SYS-05 | The system shall trigger pre-sync on logout | Medium |

---

## 3.3 Non-Functional Requirements

| ID | Category | Requirement |
|----|----------|-------------|
| NFR-PERF-01 | Performance | Local log writes shall complete synchronously to Hive without perceptible UI blocking |
| NFR-PERF-02 | Performance | Insights cache shall avoid redundant Genkit calls when log fingerprint is unchanged |
| NFR-SEC-01 | Security | All Cloud Function invocations shall require authenticated Firebase user |
| NFR-SEC-02 | Security | Gemini API key shall be stored in Cloud Secret Manager, not in client code |
| NFR-SEC-03 | Security | Firebase App Check shall be activated on Android client |
| NFR-USAB-01 | Usability | UI shall follow Material Design 3 patterns with responsive layouts |
| NFR-USAB-02 | Usability | Insights screen shall be scrollable with readable chart dimensions |
| NFR-SCAL-01 | Scalability | Cloud Functions shall support configurable `maxInstances` (default 10) |
| NFR-AVAIL-01 | Availability | Core logging and reminders shall function offline |
| NFR-AVAIL-02 | Availability | AI features shall degrade gracefully with cached insights when offline |
| NFR-MAINT-01 | Maintainability | Code shall be organised into feature modules under `lib/features/` |
| NFR-PRIV-01 | Privacy | Health data boxes shall be UID-scoped; deactivation closes boxes without cross-user leakage |
| NFR-REL-01 | Reliability | Sync service shall prevent concurrent sync with `_isSyncing` guard |
| NFR-PORT-01 | Portability | Application shall target Android and iOS via Flutter cross-platform framework |
| NFR-COMP-01 | Compliance | System shall not provide medical diagnoses; AI outputs are informational |

---

## 3.4 Use Case Diagram

The following diagram presents **22 implemented use cases** organised by actor. Use cases marked with the Intelligence Layer actor invoke the Genkit backend.

```mermaid
flowchart LR
  subgraph actors [Actors]
    direction TB
    Patient((Patient))
    System((System))
    HIL((Health Intelligence Layer))
  end

  subgraph ucs [Implemented Use Cases]
    direction TB
    UC1[UC-AUTH-01 Secure Login]
    UC2[UC-PROF-01 Complete Profile Setup]
    UC3[UC-AUTH-02 Reset Password]
    UC4[UC-MED-01 Scan Prescription Camera]
    UC5[UC-MED-02 Add Medication and Reminder]
    UC6[UC-MED-03 Log Medication Dose]
    UC7[UC-MED-04 Discontinue Medication]
    UC8[UC-NUT-01 Log Meal]
    UC9[UC-NUT-02 Log Water Intake]
    UC10[UC-WKT-01 Log Workout]
    UC11[UC-HLT-01 Sync Daily Steps]
    UC12[UC-AI-01 Query AI Assistant]
    UC13[UC-AI-02 Refresh Daily Insights]
    UC14[UC-AI-03 Review Diet-Drug Alert]
    UC15[UC-AI-04 Save AI Meal or Workout Plan]
    UC16[UC-SYS-01 Offline Log and Cloud Sync]
    UC17[UC-SYS-02 Schedule Reminders]
    UC18[UC-SYS-03 Toggle Theme]
    UC19[UC-SYS-04 Logout with Pre-Sync]
    UC20[UC-OCR-02 ML Kit Prescription Parse]
    UC21[UC-PROF-02 Edit Reliv Profile]
    UC22[UC-AI-05 View Health Score Dashboard]
  end

  Patient --> UC1 & UC2 & UC3 & UC4 & UC5 & UC6 & UC7
  Patient --> UC8 & UC9 & UC10 & UC11 & UC12 & UC13 & UC14 & UC15
  Patient --> UC18 & UC19 & UC20 & UC21 & UC22

  System --> UC11 & UC16 & UC17

  HIL --> UC4 & UC12 & UC13 & UC15
```

---

## 3.5 Fully Dressed Use Cases

### 3.5.1 UC-AUTH-01 — Secure Login

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-AUTH-01 |
| **Name** | Secure Login |
| **Primary Actor** | Patient |
| **Brief Description** | The user authenticates via email/password or Google Sign-In to access protected health data |
| **Preconditions** | Application installed; network available for first auth (subsequent sessions may use cached credentials) |
| **Postconditions** | User session established; `UserHiveScope.activateUser(uid)` opens per-user Hive boxes; cloud data fetch initiated |

**Main Success Scenario:**

1. User opens the application. `AuthGate` evaluates Firebase auth state.
2. If unauthenticated, user navigates to `EnhancedLoginScreen`.
3. User enters email/password **OR** taps Google Sign-In.
4. `AuthService.signIn` or `signInWithGoogle` validates credentials with Firebase Auth.
5. On success, `AuthGate` activates Hive scope for UID and fetches profile, medications, logs from Firestore.
6. If profile exists, user is routed to `MainScaffold`; otherwise to `ProfileSetupScreen`.

**Alternative Flows:**

- **3a. Invalid credentials:** Firebase throws `FirebaseAuthException`; error message displayed; user remains on login screen.
- **3b. Google Sign-In cancelled:** Flow terminates without state change.

**Related Requirements:** FR-AUTH-02, FR-AUTH-04, FR-SYS-01

---

### 3.5.2 UC-PROF-01 — Complete Health Profile Setup

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-PROF-01 |
| **Primary Actor** | Patient |
| **Preconditions** | User authenticated; no complete profile in Hive/Firestore |
| **Postconditions** | `UserProfile` persisted locally and marked for sync; BMI computed; user enters main app |

**Main Success Scenario:**

1. System presents `ProfileSetupScreen` wizard (consent, demographics, metrics, lifestyle, medical context).
2. User enters name, age, gender, height, weight, allergies, conditions, activity level, health goal, target weight.
3. System computes BMI via `UserProfile.computedBmi` and category via `bmiCategory`.
4. User submits; `ProfileProvider` saves to Hive `user_profile_{uid}`.
5. `ProfileRepository` syncs document to Firestore `users/{uid}`.
6. `AuthGate` navigates to `MainScaffold`.

**Alternative Flows:**

- **2a. Incomplete required fields:** Validation prevents submission; inline error shown.

**Related Requirements:** FR-PROF-01 through FR-PROF-04, FR-PROF-06

---

### 3.5.3 UC-MED-01 — Scan Prescription via Camera

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-MED-01 |
| **Primary Actor** | Patient |
| **Secondary Actor** | Health Intelligence Layer |
| **Preconditions** | User authenticated; camera permission granted |
| **Postconditions** | Prescription analysed; optional `PrescriptionRecord` saved; user may add extracted medication |

**Main Success Scenario:**

1. User opens Logs → Records tab or Home quick action → `CameraScreen(saveToRecords: true)`.
2. User captures prescription image via `ImagePicker`.
3. Client encodes image as base64 data URI.
4. `HealthAssistantService.reviewPrescriptionImage()` calls `healthAssistant` with image payload.
5. Genkit retrieves user medications and logs from Firestore, sends multimodal prompt to Gemini.
6. Structured response displayed in review modal with extracted medication details.
7. User confirms save → `PrescriptionRepository` persists `PrescriptionRecord` to Hive and Firestore.

**Alternative Flows:**

- **2a. OCR/analysis failure:** Error snackbar; user prompted to retake or enter manually.
- **4a. Offline:** Network error; user informed AI analysis requires connectivity.

**Related Requirements:** FR-OCR-01, FR-OCR-03, FR-AI-01

---

### 3.5.4 UC-MED-02 — Add Medication and Reminder

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-MED-02 |
| **Primary Actor** | Patient |
| **Preconditions** | User authenticated |
| **Postconditions** | Medication in Hive `medications_{uid}`; local notification scheduled; record queued for Firestore sync |

**Main Success Scenario:**

1. User opens Logs → Meds tab → Add Medication.
2. User searches medicine catalog via `LocalDataHandler.searchMedicines`.
3. User sets dosage, frequency, and reminder time(s).
4. `MedsProvider.addMedication` saves `Medication` to Hive with `isSynced = false`.
5. `NotificationService` schedules push notification(s) for configured times.
6. `SyncService` pushes record to `users/{uid}/medications/{id}` on next sync cycle.

**Alternative Flows:**

- **3a. Empty name/dosage:** Validation error displayed (FR validation).

**Related Requirements:** FR-MED-01, FR-MED-02, FR-MED-03, FR-MED-05

---

### 3.5.5 UC-MED-03 — Log Medication Dose

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-MED-03 |
| **Primary Actor** | Patient |
| **Preconditions** | Scheduled medication exists; notification may be pending |
| **Postconditions** | Dose recorded in `medication_logs_{uid}`; adherence data updated locally |

**Main Success Scenario:**

1. User receives medication reminder notification **OR** opens Meds tab.
2. User taps "Mark as Taken" on pending dose.
3. `MedicineNotificationHandler` writes dose log to Hive `medication_logs` box.
4. UI updates adherence indicator on dashboard.

**Alternative Flows:**

- **1a. Offline:** Write completes locally; sync of dose logs to Firestore is not currently implemented (documented limitation).

**Related Requirements:** FR-MED-04

---

### 3.5.6 UC-NUT-01 — Log Meal

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-NUT-01 |
| **Primary Actor** | Patient |
| **Preconditions** | User authenticated |
| **Postconditions** | `FoodLog` in Hive; macro totals updated; queued for Firestore sync |

**Main Success Scenario:**

1. User opens Logs → Nutrition → Add Meal (`AddMealSheet`).
2. User enters meal name, type, calories, protein, carbs, fat (or selects from meal search).
3. `NutritionProvider` creates `FoodLog` with timestamp and `isSynced = false`.
4. `MacroSummaryCard` reflects updated daily totals.
5. Background sync uploads to `users/{uid}/food_logs/{id}`.

**Related Requirements:** FR-NUT-01, FR-NUT-02, FR-NUT-05

---

### 3.5.7 UC-WKT-01 — Log Workout

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-WKT-01 |
| **Primary Actor** | Patient |
| **Preconditions** | User authenticated |
| **Postconditions** | `WorkoutLog` persisted; calories burned reflected on Home and Insights charts |

**Main Success Scenario:**

1. User opens Logs → Workout → Add Exercise (`AddExerciseSheet`).
2. User selects exercise from catalog; enters duration (and optional sets/reps).
3. `ExerciseService` calculates calories using MET values and user weight from profile.
4. `WorkoutProvider` saves `WorkoutLog` to Hive.
5. Sync pushes to Firestore; Insights fingerprint changes on next refresh.

**Related Requirements:** FR-WKT-01, FR-WKT-02, FR-WKT-04

---

### 3.5.8 UC-HLT-01 — Sync Daily Steps

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-HLT-01 |
| **Primary Actor** | System (triggered on dashboard load/resume) |
| **Secondary Actor** | Patient (grants permissions) |
| **Preconditions** | Health Connect / HealthKit permissions granted |
| **Postconditions** | Today's step count and 7-day array displayed on Home dashboard |

**Main Success Scenario:**

1. `DashboardScreen` calls `HealthService.getTodaySteps` and `getWeeklySteps` on init/resume.
2. `HealthService` queries `Health` package for `HealthDataType.STEPS`.
3. Step values populate `CaloriesStepsComparisonCard` and Steps Goal metric card.
4. Weekly completion ring computed from steps and calories vs goals.

**Alternative Flows:**

- **1a. Permission denied:** Banner prompts user to grant Health Connect access.

**Related Requirements:** FR-HLT-01, FR-HLT-02, FR-HLT-03

---

### 3.5.9 UC-AI-01 — Query AI Health Assistant

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-AI-01 |
| **Primary Actor** | Patient |
| **Secondary Actor** | Health Intelligence Layer |
| **Preconditions** | User authenticated; network available |
| **Postconditions** | Chat message persisted to Hive `chat_history`; AI response rendered with optional plan save actions |

**Main Success Scenario:**

1. User opens AI tab (`AIChatScreen`).
2. User types natural-language query (e.g., "Can I drink coffee with my current medications?").
3. `ChatService.sendMessage` invokes `HealthAssistantService.callHealthAssistant`.
4. Cloud Function assembles Firestore context and calls Gemini 2.5 Flash.
5. Structured `HealthAssistantResponse` returned; UI renders markdown chat and suggestion cards.
6. If `suggestionCategory` is `mealPlan` or `exercisePlan`, user may save plan to Hive.

**Alternative Flows:**

- **3a. Timeout (>60s):** Error message displayed; user may retry.
- **3b. Unauthenticated:** Callable rejected with `unauthenticated` error.

**Related Requirements:** FR-AI-01, FR-AI-04, NFR-SEC-01

---

### 3.5.10 UC-AI-02 — Refresh Daily Insights

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-AI-02 |
| **Primary Actor** | Patient |
| **Secondary Actor** | Health Intelligence Layer |
| **Preconditions** | User authenticated |
| **Postconditions** | `CachedInsights` updated in Hive; Insights UI refreshed |

**Main Success Scenario:**

1. User opens Insights tab or taps refresh on `AnalyticsScreen`.
2. `InsightsService.loadInsights(forceRefresh: true)` called.
3. Service calls `SyncService.syncNow()` to push latest logs.
4. `fetchDailyInsights()` invokes Genkit with interaction-metric prompt.
5. Response parsed; diet–drug interactions extracted from `suggestionMetrics`.
6. Cache stored with SHA-256 log fingerprint; charts and summary sections update.

**Alternative Flows:**

- **2a. Fingerprint unchanged (no force):** Cached insights returned without API call.

**Related Requirements:** FR-AI-02, FR-AI-03, FR-AI-06, NFR-PERF-02

---

### 3.5.11 UC-AI-03 — Review Diet–Drug Interaction Alert

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-AI-03 |
| **Primary Actor** | Patient |
| **Preconditions** | Cached insights contain one or more `DietDrugInteraction` entries |
| **Postconditions** | User acknowledges interaction guidance |

**Main Success Scenario:**

1. `InsightsInteractionsSection` displays up to two interaction preview cards with severity badges.
2. User taps "View all" → `showInteractionsDetailSheet` presents full list.
3. User reads medication ↔ food/activity pairing and advice text.
4. User dismisses sheet; may adjust meal or medication logging accordingly.

**Related Requirements:** FR-AI-03, NFR-COMP-01

---

### 3.5.12 UC-SYS-01 — Offline Log and Cloud Sync

| Field | Description |
|-------|-------------|
| **Use Case ID** | UC-SYS-01 |
| **Primary Actor** | System |
| **Preconditions** | User previously authenticated; `UserHiveScope` active |
| **Postconditions** | All records with `isSynced == false` uploaded to Firestore |

**Main Success Scenario:**

1. User logs data while offline (meal, medication, workout).
2. Records persist immediately to UID-scoped Hive box with `isSynced = false`.
3. Connectivity restored **OR** 5-minute timer fires **OR** user triggers logout/insights refresh.
4. `SyncService.syncNow()` iterates repositories: profile, food, workout, medications, water, activity, exercise, prescriptions.
5. Each repository writes Firestore document and sets `isSynced = true` locally.

**Alternative Flows:**

- **4a. No network:** Sync exits early; records remain queued.

**Related Requirements:** FR-SYS-01, FR-SYS-02, NFR-AVAIL-01

---

## 3.6 Brief Use Case Summaries (Additional Implemented Flows)

| ID | Name | Summary |
|----|------|---------|
| UC-AUTH-02 | Reset Password | User enters email on `ForgotPasswordScreen`; Firebase sends reset link. |
| UC-AUTH-03 | Register Account | User creates account on `EnhancedRegisterScreen`; Firestore user doc initialised. |
| UC-NUT-02 | Log Water Intake | User increments water counter; `WaterIntakeLog` saved and synced. |
| UC-MED-04 | Discontinue Medication | User marks medication inactive; notifications cancelled via `NotificationService`. |
| UC-OCR-02 | ML Kit Prescription Parse | User picks image in `AddPrescriptionSheet`; ML Kit extracts text; naive parsing populates medication form. |
| UC-PROF-02 | Edit Reliv Profile | User updates profile fields via `RelivProfileScreen`; changes synced on save. |
| UC-AI-04 | Save AI Meal or Workout Plan | User taps save on structured suggestion; plan stored in `meal_plans` or `workout_plans` Hive box. |
| UC-AI-05 | View Health Score Dashboard | `AnalyticsScreen` computes score from today's food/burn logs and profile completeness. |
| UC-SYS-03 | Toggle Theme | `ThemeModeProvider` switches light/dark/system; persisted in Hive `settings` box. |
| UC-SYS-04 | Logout with Pre-Sync | Settings logout triggers sync before `UserHiveScope.deactivateUser` and Firebase signOut. |

---

## 3.7 Requirements Traceability Matrix (Summary)

| Module | Functional Requirements | Primary Use Cases |
|--------|------------------------|-------------------|
| Auth | FR-AUTH-01..05 | UC-AUTH-01..03 |
| Profile | FR-PROF-01..06 | UC-PROF-01, UC-PROF-02 |
| Medication | FR-MED-01..06 | UC-MED-02..04 |
| OCR | FR-OCR-01..03 | UC-MED-01, UC-OCR-02 |
| Nutrition | FR-NUT-01..05 | UC-NUT-01, UC-NUT-02 |
| Workout | FR-WKT-01..04 | UC-WKT-01 |
| Health API | FR-HLT-01..03 | UC-HLT-01 |
| AI / Insights | FR-AI-01..06 | UC-AI-01..05 |
| System | FR-SYS-01..05 | UC-SYS-01..04 |

---

---

## 3.8 Requirements Elicitation and Validation Methodology

Requirements for Reliv were elicited through a triangulated approach rather than purely hypothetical brainstorming— a methodological choice intended to satisfy academic rigour and produce specifications testable against running software.

**Codebase-driven reverse engineering.** As the project pivoted from the proposed FastAPI/PostgreSQL stack, existing Flutter modules were audited feature-by-feature. Each screen under `lib/features/` was mapped to a functional requirement; orphaned widgets (e.g., `MoodSummaryCard` never imported) were explicitly excluded to prevent documentation drift—a failure mode discovered when early FYP drafts listed mood journaling as implemented.

**Supervisory iteration and demo feedback.** Insights screen compactness, health score ring overlap, and unreadable chart dimensions were identified during internal demonstration rehearsals. These usability findings translated into non-functional requirements NFR-USAB-01 and NFR-USAB-02 and subsequently into layout refactors (`CustomScrollView`, enlarged chart viewports, `FittedBox` ring labels).

**Constraint-driven scoping.** Requirements were prioritised using MoSCoW implicitly: medication logging, offline persistence, and authenticated AI calls constitute the "Must" set; theme toggling constitutes "Could". Features present in initial fifty-use-case catalogues but absent from version control were relegated to Chapter 7 future work rather than fabricated requirements.

**Traceability maintenance.** Each FR-* identifier links forward to test cases (TC-*) in Chapter 6 and module paths in Chapter 5. This bidirectional traceability mirrors IEEE-style software requirements specification practice and supports SDP2 evaluation rubrics demanding comprehensive, systematic test planning.

---

## 3.9 Architectural Decision Records (Selected)

**ADR-01: Single Genkit callable versus micro-function AI APIs.** Early designs contemplated separate endpoints for chat, insights, meal planning, and OCR. Consolidation into `healthAssistant` reduced deployment surface area and ensured every AI invocation received full historical context. Category differentiation is handled by `inferSuggestionCategory()` keyword analysis and system prompt branching—not by network routing.

**ADR-02: Push sync primary; selective pull.** `SyncService` propagates local mutations upward. Pull helpers exist for activity and exercise logs on login (`fetchAndSaveActivityLogs`, `fetchAndSaveExerciseLogs`) but not universally—a known asymmetry documented honestly because bidirectional merge conflict resolution was out of MVP scope.

**ADR-03: Insights cache local-only.** `CachedInsights` never syncs to Firestore, avoiding stale cloud copies and reducing PHI replication. Fingerprint-based invalidation balances freshness with API cost—a requirement emerging from development billing observations on Gemini token usage.

---

## 3.10 Chapter Summary

This chapter decomposed Reliv into traceable functional and non-functional requirements aligned with the implemented MVP. Twenty-two use cases were identified, twelve of which were fully specified using the RUP template. Subsequent design and testing chapters reference these identifiers for end-to-end traceability.
