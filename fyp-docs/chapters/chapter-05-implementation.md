# Chapter 5: Implementation

This chapter describes the tools, modules, and deployment configuration used to translate the system design into a working Reliv MVP.

---

## 5.1 Tools for Implementation

**Table 5.1 — Implementation Technology Stack**

| Layer | Tool / Framework | Version | Selection Rationale |
|-------|-----------------|---------|---------------------|
| Mobile framework | Flutter | SDK ^3.10.4 | Single codebase for Android/iOS; rich Material 3 widgets; strong chart ecosystem |
| Language | Dart | ^3.10.4 | Type-safe, async/await, first-class Flutter support |
| State management | Provider | ^6.1.2 | Lightweight `ChangeNotifier` pattern; sufficient for MVP scope |
| Local database | Hive / hive_flutter | ^2.2.3 | Fast key-value store; code-generated type adapters; offline-first |
| Cloud auth | Firebase Auth | ^6.3.0 | Email/password and Google Sign-In with session persistence |
| Cloud database | Cloud Firestore | ^6.2.0 | Document model matching health logs; real-time capable |
| Cloud functions | Cloud Functions + Genkit | ^6.0.0 | Serverless AI invocation; secret-managed API keys |
| AI model | Gemini 2.5 Flash via `@genkit-ai/googleai` | — | Multimodal (text + image), structured JSON output, low latency |
| App attestation | Firebase App Check | ^0.4.2 | Reduces unauthorised callable abuse |
| Push (future) | Firebase Messaging | ^16.2.0 | Infrastructure present; med reminders use local notifications |
| Charts | fl_chart | ^0.69.0 | Line, bar, pie charts for Insights and Home comparison |
| Health data | health | ^13.3.1 | Health Connect (Android) and HealthKit (iOS) step access |
| OCR (local) | google_mlkit_text_recognition | ^0.13.1 | On-device Latin script recognition for prescription sheet |
| Notifications | flutter_local_notifications | ^21.0.0 | Scheduled medication, water, and check-in reminders |
| Connectivity | connectivity_plus | ^4.0.2 | Triggers sync on network restoration |
| Backend runtime | Node.js | 24 | Firebase Functions runtime |
| Backend language | TypeScript | 5.x | Type safety for Genkit schemas |
| Build (Hive adapters) | build_runner, hive_generator | ^2.x | Generates `.g.dart` adapter files |
| Version control | Git / GitHub | — | Branch-based development (`mvp1.1`) |

---

## 5.2 Modules Translated in Implementation

**Table 5.2 — Module Mapping**

| Design Module | Implementation Path | Key Classes / Files |
|---------------|----------------------|---------------------|
| Authentication | `lib/features/auth/` | `AuthService`, `EnhancedLoginScreen`, `EnhancedRegisterScreen` |
| Onboarding | `lib/features/onboarding/` | `OnboardingScreen` |
| Profile | `lib/features/profile/` | `UserProfile`, `ProfileProvider`, `ProfileSetupScreen`, `RelivProfileScreen` |
| Home dashboard | `lib/features/home/` | `DashboardScreen`, `CaloriesStepsComparisonCard`, `MainScaffold` |
| Logs hub | `lib/features/logs/` | `LogsScreen`, tabs: `MedsTab`, `NutritionTab`, `WorkoutTab`, `PrescriptionsTab` |
| Medication | `lib/features/medication/` | `Medication` model, `MedsProvider`, `AddMedicationScreen` |
| Nutrition | `lib/features/nutrition/` | `FoodLog`, `NutritionProvider`, `AddFoodScreen` |
| Workout | `lib/features/workout/` | `WorkoutLog`, `WorkoutProvider`, `ActiveWorkoutScreen` |
| Exercise catalog | `lib/features/exercise/` | `Exercise`, `ExerciseService`, `ExerciseLog` |
| Activity | `lib/features/activity/` | `ActivityLog`, `ActivityRepository` |
| Analytics / Insights | `lib/features/analytics/` | `AnalyticsScreen`, `CachedInsights`, dashboard widgets |
| AI assistant | `lib/features/ai/` | `AIChatScreen`, `ChatService`, `HealthAssistantService` |
| OCR | `lib/features/ocr/` | `CameraScreen` |
| Settings | `lib/features/settings/` | `SettingsScreen`, `ThemeModeProvider` |
| Core services | `lib/core/services/` | `SyncService`, `InsightsService`, `HealthService`, `UserHiveScope`, `NotificationService`, `LocalDataHandler` |
| Auth routing | `lib/auth_gate.dart` | Session gate, Hive activation, initial cloud fetch |
| App entry | `lib/main.dart` | Firebase/Hive init, provider tree, deferred startup |
| AI backend | `reliv-genkit/functions/src/index.ts` | `healthAssistant` Genkit callable |

### 5.2.1 Repository Pattern

Each data domain implements a repository responsible for local persistence and Firestore synchronisation:

| Repository | File | Firestore Collection |
|------------|------|---------------------|
| `ProfileRepository` | `profile/repositories/profile_repository.dart` | `users/{uid}` |
| `MedsRepository` | `logs/repositories/meds_repository.dart` | `medications` |
| `NutritionRepository` | `logs/repositories/nutrition_repository.dart` | `food_logs` |
| `WorkoutRepository` | `logs/repositories/workout_repository.dart` | `workout_logs` |
| `WaterIntakeRepository` | `logs/repositories/water_intake_repository.dart` | `water_intake_logs` |
| `ActivityRepository` | `activity/repositories/activity_repository.dart` | `activity_logs` |
| `ExerciseLogRepository` | `exercise/repositories/exercise_log_repository.dart` | `exercise_logs` |
| `PrescriptionRepository` | `logs/repositories/prescription_repository.dart` | `prescription_records` |

Records carry an `isSynced` flag; `SyncService` uploads unsynced entries and flips the flag on success.

### 5.2.2 Per-User Hive Isolation

`UserHiveScope` suffixes box names with Firebase UID (`food_logs_{uid}`), preventing data bleed when multiple accounts use one device:

```dart
// lib/core/data/services/user_hive_scope.dart
static String scopedBoxName(String baseName) {
  final uid = _currentUid;
  if (uid == null || uid.isEmpty) return baseName;
  return '${baseName}_$uid';
}
```

On login, `activateUser(uid)` opens thirteen user-data boxes; on logout, `deactivateUser()` closes them without deletion.

---

## 5.3 Representative Implementation Code

### 5.3.1 Health Score Computation (Client)

The Insights screen computes a composite health score from today's logging activity and profile completeness:

```dart
// lib/features/analytics/presentation/screens/analytics_screen.dart
({int score, String message}) _healthScore(
  double todayFood,
  double todayBurn,
  bool hasProfile,
) {
  var score = 60.0;
  if (todayFood > 0) score += 10;
  if (todayBurn > 0) score += 15;
  if (hasProfile) score += 10;
  if (todayFood > 1500 && todayFood < 2500) score += 5;
  score = score.clamp(0, 100);
  // ... message selection by score band
  return (score: score.toInt(), message: message);
}
```

### 5.3.2 Insights Cache Fingerprint (Client)

To minimise Genkit token usage, `InsightsService` hashes log state and skips API calls when unchanged:

```dart
// lib/core/data/services/insights_service.dart
String computeLogFingerprint() {
  final parts = <String>[];
  // Aggregates box lengths and timestamps from food, workout, medication, activity logs
  final digest = sha256.convert(utf8.encode(parts.join('|')));
  return digest.toString();
}

Future<CachedInsights> loadInsights({bool forceRefresh = false}) async {
  if (!needsRefresh(force: forceRefresh) && cached != null) return cached!;
  await SyncService.instance.syncNow();
  final response = await HealthAssistantService.instance.fetchDailyInsights(
    forceRefresh: forceRefresh,
  );
  // ... parse interactions, store CachedInsights with fingerprint
}
```

### 5.3.3 Historical Context Assembly (Backend)

The Genkit backend retrieves Firestore records, scores relevance to the user query, and selects the top 12 entries:

```typescript
// reliv-genkit/functions/src/index.ts
async function buildHistoricalContext(uid: string, query: string, clientCurrentTime?: string): Promise<string> {
  const db = getDb();
  const timeRange = parseTimeRangeFromQuery(query, anchorDate);
  const [userDoc, ...collectionsDocs] = await Promise.all([
    db.collection("users").doc(uid).get(),
    ...COLLECTIONS.map((config) => fetchCollectionRecords(db, uid, config, timeRange)),
  ]);
  // Score each record via scoreHistoricalRecord; sort; take top 12; truncate to MAX_CONTEXT_CHARS (6000)
}
```

### 5.3.4 Genkit Callable Invocation (Client)

```dart
// lib/features/ai/data/services/health_assistant_service.dart
final callable = FirebaseFunctions.instanceFor(region: 'us-central1')
    .httpsCallable('healthAssistant', options: HttpsCallableOptions(
      timeout: const Duration(seconds: 60),
    ));
final result = await callable.call({
  'query': query,
  'clientCurrentTime': DateTime.now().toIso8601String(),
  'clientTimeZone': DateTime.now().timeZoneName,
  if (forceRefresh) 'forceRefresh': true,
});
```

---

## 5.4 Component Diagram (Implementation View)

```mermaid
flowchart TB
  subgraph flutter_app [Flutter Application]
    UI[Screens and Widgets]
    Providers[MedsProvider NutritionProvider WorkoutProvider ProfileProvider]
    CoreServices[SyncService InsightsService HealthAssistantService HealthService]
    HiveLocal[(Hive UID Scoped Boxes)]
  end

  subgraph firebase [Firebase Backend]
    Auth[Firebase Auth]
    FS[(Firestore)]
    Fn[healthAssistant onCallGenkit]
    Secret[GEMINI_API_KEY Secret]
  end

  subgraph external [External APIs]
    Gemini[Gemini 2.5 Flash]
    HC[Health Connect]
  end

  UI --> Providers
  UI --> CoreServices
  Providers --> HiveLocal
  CoreServices --> HiveLocal
  CoreServices --> Fn
  Providers --> FS
  UI --> HC
  UI --> Auth
  Fn --> FS
  Fn --> Secret
  Fn --> Gemini
```

---

## 5.5 Package Diagram (Implementation Structure)

```mermaid
flowchart LR
  subgraph reliv_mobile [reliv/lib]
    main[main.dart]
    gate[auth_gate.dart]

    subgraph core_pkg [core]
      services[services/]
      theme[theme/]
      widgets[widgets/]
    end

    subgraph feat [features]
      f_auth[auth/]
      f_profile[profile/]
      f_home[home/]
      f_logs[logs/]
      f_analytics[analytics/]
      f_ai[ai/]
      f_ocr[ocr/]
      f_settings[settings/]
    end
  end

  subgraph reliv_backend [reliv-genkit/functions]
    index[index.ts]
    genkit_sample[genkit-sample.ts dev only]
  end

  main --> core_pkg
  main --> feat
  gate --> f_auth
  f_ai --> index
  f_analytics --> f_ai
  f_ocr --> f_ai
  feat --> core_pkg
```

---

## 5.6 Deployment Diagram

```mermaid
flowchart TB
  subgraph clients [Mobile Clients]
    APK[Android APK Flutter build]
    IPA[iOS App Flutter build]
  end

  subgraph gcp [Google Cloud via Firebase]
    Project[Project reliv-77023]
    AuthDeploy[Firebase Authentication]
    FSDeploy[Cloud Firestore]
    FnDeploy["Cloud Function healthAssistant (us-central1)"]
    SM[Secret Manager]
  end

  subgraph ai_cloud [Google AI]
    GeminiDeploy[Gemini 2.5 Flash API]
  end

  APK --> AuthDeploy
  IPA --> AuthDeploy
  APK --> FSDeploy
  IPA --> FSDeploy
  APK --> FnDeploy
  IPA --> FnDeploy
  FnDeploy --> SM
  FnDeploy --> FSDeploy
  FnDeploy --> GeminiDeploy

  APK --> HiveOnDevice[(Hive on device)]
  IPA --> HiveOnDevice
```

**Deployment commands:**

| Component | Command | Output |
|-----------|---------|--------|
| Flutter APK | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` |
| Cloud Functions | `npm run deploy` (in `functions/`) | Deploys `healthAssistant` to Firebase |
| Secrets | Firebase CLI secret binding | `GEMINI_API_KEY` bound to function |

---

## 5.7 Navigation Implementation

The main application shell uses a non-swipeable five-tab `PageView`:

| Tab Index | Label | Screen Class |
|-----------|-------|--------------|
| 0 | Home | `DashboardScreen` |
| 1 | Logs | `LogsScreen` (Meds, Nutrition, Workout, Records) |
| 2 | Insights | `AnalyticsScreen` |
| 3 | AI | `AIChatScreen` |
| 4 | Settings | `SettingsScreen` |

Routing from unauthenticated to authenticated state is handled exclusively by `AuthGate` listening to `FirebaseAuth.authStateChanges()`.

---

---

## 5.8 Migration Challenges from the Previous Implementation

Implementing Reliv entailed more than greenfield coding; several defects originating in earlier architectural choices required explicit remediation. Documenting these incidents demonstrates reflective practice expected in postgraduate software engineering reporting.

### 5.8.1 Hive TypeAdapter Collisions

During integration of `PrescriptionRecord` and `CachedInsights` models, application startup threw `HiveError: There is already a TypeAdapter for typeId 20`. Investigation revealed typeIds 20–22 were already registered by exercise catalog adapters. Reassignment to typeIds 23–25 (`prescription_record_model.dart`, `cached_insights_model.dart`) resolved the collision. **Lesson:** embedded databases require centralised typeId registry documentation—now captured in Appendix A.

### 5.8.2 Multi-Account Data Bleed

Early builds opened global Hive boxes (`Hive.box('food_logs')`) without user namespacing. Switching Firebase accounts on one device displayed prior user's meals. `UserHiveScope` introduction suffixes boxes with UID and closes them on logout, preserving offline data per account without deletion.

### 5.8.3 Google Sign-In and Branch Switching

Demonstration APKs failed Google authentication when developer SHA-1 fingerprints differed from Firebase console registration—a operational hurdle documented in project setup guides. Resolution required per-machine fingerprint registration, illustrating mobile auth coupling to build signing certificates.

### 5.8.4 Insights UI Regression

A compact Insights redesign caused health score text overlap and illegible charts. Reversion to scrollable `CustomScrollView` with enlarged viewports (240px chart heights, 148px score ring) applied Material Design 3 health dashboard heuristics: prioritise readability over single-screen density.

### 5.8.5 Mock AI Removal

`FEATURES_REPORT.md` described simulated two-second AI delays. Production branch replaced mocks with live Genkit calls, necessitating documentation synchronisation—the impetus for this FYP report revision.

### 5.8.6 OCR Path Divergence

Three OCR entry points evolved inconsistently: `CameraScreen` (Genkit), `AddPrescriptionSheet` (ML Kit), and dashboard quick scan (Genkit without guaranteed Firestore record save). Harmonisation remains partial; Records tab path is authoritative for persisted prescription documents.

---

## 5.9 Firebase Genkit Backend — Implementation Deep Dive

The AI subsystem resides in repository `reliv-genkit/functions`, entry file `src/index.ts`, deployed as Cloud Function export `healthAssistant`. This section provides implementation-level detail suitable for examiner technical questioning.

### 5.9.1 Module Initialisation and Secret Management

At cold start, Firebase Admin SDK initialises once (`initializeApp()` guarded by `getApps().length`). Genkit registers the Google AI plugin:

```typescript
const ai = genkit({ plugins: [googleAI()] });
const geminiApiKey = defineSecret("GEMINI_API_KEY");
```

Environment variable aliasing maps `GEMINI_API_KEY` to `GOOGLE_GENAI_API_KEY` expected by the plugin—a subtle deployment detail that prevented authentication failures during initial Genkit integration. The callable binds secrets explicitly:

```typescript
export const healthAssistant = onCallGenkit(
  { secrets: [geminiApiKey] },
  healthAssistantAction,
);
```

Global option `maxInstances: 10` caps concurrent executions, controlling cost spikes during demo traffic.

### 5.9.2 Input and Output Schema Contracts

Zod schemas enforce JSON shapes at runtime, bridging probabilistic LLM output and deterministic Dart parsing:

**Input (`HealthAssistantInputSchema`):** `query` (required string), optional `imageDataUri`, `imageMimeType`, `clientCurrentTime`, `clientTimeZone`, `forceRefresh`.

**Output (`HealthAssistantResponseSchema`):** `chatResponse`, `hasSuggestion`, `suggestionCategory` enum (`none | healthSuggestion | mealPlan | exercisePlan`), nullable `suggestionData` with `title`, `description`, `items[]`, `metrics{}` (string values only).

Post-processing function `normalizeResponse()` nullifies suggestion payloads when category is `none`, preventing UI rendering inconsistencies when the model emits contradictory flags—a defensive pattern recommended when using structured output with lower temperatures.

### 5.9.3 Context Retrieval Implementation

Function `buildHistoricalContext(uid, query, clientCurrentTime)` orchestrates retrieval:

1. Parses temporal filters from query text.
2. Fetches profile document and seven subcollections in parallel.
3. For each document, computes `scoreHistoricalRecord()` using lexical overlap and domain keyword sets (`signals.exercise`, `signals.meal`, `signals.health`).
4. Sorts descending by score, then timestamp.
5. Selects top twelve flattened records, prefixes profile summary, joins with separator `---`, truncates to 6000 characters.

Collection configuration array `COLLECTIONS` centralises per-domain limits:

| Collection | maxDocs | Sort field candidates |
|------------|---------|----------------------|
| food_logs | 15 | timestamp, createdAt, recordedAt |
| workout_logs | 10 | timestamp, createdAt, recordedAt |
| medications | 15 | startDate, timestamp, createdAt |
| water_intake_logs | 10 | timestamp, createdAt, recordedAt |
| activity_logs | 10 | timestamp, createdAt, recordedAt |
| exercise_logs | 10 | timestamp, createdAt, recordedAt |
| prescription_records | 10 | createdAt, timestamp |

Field projection uses `FIELD_ALIASES` to avoid dumping entire documents into prompts—an token optimisation analogous to column projection in SQL queries.

### 5.9.4 Prompt Engineering and Safety Correlation

The system prompt (approximately forty discrete instructions) mandates proactive cross-stream correlation: meal–medication, exercise–medication, hydration–activity, and medication–medication checks. It instructs the model to populate `suggestionData.metrics` with keys such as `interaction_0_med`, `interaction_0_food`, `interaction_0_severity`, and `interaction_0_advice`—a **client–server convention** enabling Flutter's `InsightsService._parseDietDrugInteractions()` to construct typed `DietDrugInteraction` objects without NLP parsing on-device.

For prescription images, multimodal prompt parts combine text and media:

```typescript
const promptParts = input.imageDataUri ? [
  { text: userPrompt },
  { media: { url: input.imageDataUri, contentType: input.imageMimeType ?? "image/jpeg" } },
] : userPrompt;
```

Generation configuration:

```typescript
const result = await ai.generate({
  model: "googleai/gemini-2.5-flash",
  system: systemPrompt,
  prompt: promptParts,
  output: { schema: HealthAssistantResponseSchema },
  config: { temperature: 0.1 },
});
```

Temperature 0.1 prioritises reproducibility over creative variation—a best practice for health-adjacent informational systems where inconsistent answers undermine trust.

### 5.9.5 Authentication and Error Propagation

Inside `healthAssistantAction`, absence of `options.context?.auth?.uid` triggers `HttpsError("unauthenticated")`. Internal failures log structured entries via `firebase-functions/logger` including UID and stack traces, while client-facing errors surface sanitised messages—balancing debuggability with information disclosure restraint.

---

## 5.10 Firestore Synchronisation — Implementation Mechanics

`SyncService` embodies the **eventual consistency** model between Hive and Firestore. Three triggers invoke `syncNow()`:

1. **Auth state transition** — user signs in while `UserHiveScope` active.
2. **Periodic timer** — default interval five minutes (`Duration(minutes: 5)`).
3. **Connectivity restoration** — `connectivity_plus` stream detects non-`none` result.

A re-entrancy guard (`_isSyncing`) prevents overlapping sync waves—a concurrency defect observed during debugging when rapid connectivity flapping scheduled nested synchronisations.

Each `_sync*` method follows identical logic pattern:

1. Open UID-scoped Hive box.
2. Filter `values.where((entity) => !entity.isSynced)`.
3. For each pending entity, delegate to repository sync method.
4. Repository performs Firestore `set()` and mutates local `isSynced = true`.

Profile synchronisation differs slightly: singleton document at `users/{uid}` rather than subcollection. Initial login additionally invokes parallel fetch routines in `AuthGate._syncProfile` for medications, food logs, workout logs, activity logs, exercise logs, and prescription records—hydrating local caches before UI interaction.

**Known gap:** `medication_logs` (dose adherence entries) remain local-only; Genkit therefore cannot reason about dose-level adherence history until future sync implementation—a constraint explicitly communicated to avoid overclaiming AI adherence analytics.

---

## 5.11 Client-Side AI Integration Patterns

`HealthAssistantService` centralises all Cloud Function communication, enforcing authentication preconditions and normalising response maps into `HealthAssistantResponse` Dart objects. Region pinning to `us-central1` matches function deployment locale, avoiding latent cross-region latency.

Insights generation uses query conditioning:

```dart
Future<HealthAssistantResponse> fetchDailyInsights({bool forceRefresh = false}) {
  return callHealthAssistant(
    query: forceRefresh
        ? 'Generate my daily health summary from recent logs. Include diet-drug interaction analysis with structured metrics interaction_0_med, ...'
        : 'Generate my daily health summary from recent logs.',
    forceRefresh: forceRefresh,
  );
}
```

The forced refresh variant appends explicit metric key instructions—a pragmatic prompt engineering technique compensating for schema inability to require dynamic interaction counts.

Plan persistence methods (`saveMealPlanSuggestion`, `saveExercisePlanSuggestion`) translate structured AI output into Hive `MealPlan` and `WorkoutPlan` entities, closing the loop between generative suggestions and offline user reference—implementing Objective 2 at the persistence layer.

---

## 5.12 Material Design and UX Implementation Standards

UI implementation followed Material Design 3 guidelines: tonal elevation via subtle linear gradients on health cards (`InsightsSectionCard`, `CaloriesStepsComparisonCard`), `SliverAppBar.large` for Insights wayfinding, and `FilledButton.tonalIcon` for secondary actions. Responsive `LayoutBuilder` branches stack goal metric cards vertically below 520px width—a defensive measure against overflow on narrow devices encountered during emulator testing at 360dp width.

---

## 5.13 Chapter Summary

Reliv's implementation faithfully maps design modules to Flutter feature directories and a single Genkit Cloud Function backend. The offline-first Hive layer, repository sync pattern, and fingerprint-based insights cache demonstrate practical engineering decisions for a mobile health MVP with cloud AI augmentation. The migration narrative and Genkit/Firestore deep dive document not only what was built, but why alternative proposal technologies were superseded—forming a complete implementation account suitable for academic evaluation.
