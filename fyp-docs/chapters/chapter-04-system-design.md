# Chapter 4: System Design

This chapter presents the logical and physical design of Reliv using UML diagrams and a normalised data model. Designs reflect the implemented Flutter + Firebase + Genkit architecture.

---

## 4.1 Class Diagram

The class diagram captures core domain entities, embedded value objects, and service classes that orchestrate persistence and AI communication.

```mermaid
classDiagram
  class UserProfile {
    +String name
    +int age
    +String gender
    +double weightKg
    +double heightCm
    +List~String~ allergies
    +List~String~ conditions
    +String activityLevel
    +String healthGoal
    +double targetWeightKg
    +double bmi
    +bool isSynced
    +computedBmi() double
    +bmiCategory() String
  }

  class Medication {
    +String id
    +String name
    +String dosage
    +String time
    +String instructions
    +bool isActive
    +bool isSynced
  }

  class FoodLog {
    +String id
    +String mealName
    +String mealType
    +double calories
    +double protein
    +double carbs
    +double fat
    +DateTime timestamp
    +bool isSynced
  }

  class WorkoutLog {
    +String id
    +String exerciseName
    +int durationMinutes
    +int caloriesBurned
    +DateTime timestamp
    +bool isSynced
  }

  class ActivityLog {
    +String id
    +String activityName
    +int durationMinutes
    +double caloriesBurned
    +DateTime timestamp
    +bool isSynced
  }

  class WaterIntakeLog {
    +String id
    +int amount
    +DateTime timestamp
    +bool isSynced
  }

  class PrescriptionRecord {
    +String id
    +String title
    +String summary
    +String ocrText
    +Map extractedFields
    +DateTime createdAt
    +bool isSynced
  }

  class DietDrugInteraction {
    +String medication
    +String foodOrActivity
    +String severity
    +String advice
  }

  class CachedInsights {
    +String chatResponse
    +bool hasSuggestion
    +String suggestionCategory
    +List~String~ suggestionItems
    +Map suggestionMetrics
    +String logFingerprint
    +List~DietDrugInteraction~ dietDrugInteractions
  }

  class HealthAssistantResponse {
    +String chatResponse
    +bool hasSuggestion
    +HealthSuggestionCategory suggestionCategory
    +HealthAssistantSuggestionData suggestionData
  }

  class UserHiveScope {
    +String currentUid
    +activateUser(uid) void
    +deactivateUser() void
    +box~T~(baseName) Box
  }

  class SyncService {
    +syncNow() Future
    +start() void
  }

  class InsightsService {
    +loadInsights(forceRefresh) Future
    +computeLogFingerprint() String
  }

  class HealthAssistantService {
    +callHealthAssistant(query) Future
    +fetchDailyInsights() Future
    +reviewPrescriptionImage(uri) Future
  }

  class HealthService {
    +getTodaySteps() Future
    +getWeeklySteps() Future
  }

  UserProfile "1" --> "*" Medication : manages
  UserProfile "1" --> "*" FoodLog : logs
  UserProfile "1" --> "*" WorkoutLog : logs
  UserProfile "1" --> "*" ActivityLog : logs
  UserProfile "1" --> "*" WaterIntakeLog : logs
  UserProfile "1" --> "*" PrescriptionRecord : stores
  CachedInsights "1" *-- "*" DietDrugInteraction : contains
  InsightsService ..> CachedInsights : creates
  InsightsService ..> HealthAssistantService : uses
  InsightsService ..> SyncService : uses
  HealthAssistantService ..> HealthAssistantResponse : returns
  SyncService ..> UserHiveScope : reads
  UserHiveScope ..> UserProfile : scopes
  UserHiveScope ..> FoodLog : scopes
```

**Design notes:**

- Domain models are Hive-serialisable (`@HiveType`) with code-generated adapters.
- Services are singletons (`instance` pattern) coordinating repositories and external APIs.
- `CachedInsights` is local-only; it embeds parsed `DietDrugInteraction` value objects from AI metrics.

---

## 4.2 Interaction Diagram — Sequence: Refresh Daily Insights

This sequence diagram illustrates the end-to-end flow for UC-AI-02, covering sync, cloud AI invocation, cache update, and UI rendering.

```mermaid
sequenceDiagram
  autonumber
  participant User
  participant AnalyticsScreen
  participant InsightsService
  participant SyncService
  participant Repositories
  participant Firestore
  participant CloudFn as healthAssistant_Genkit
  participant Gemini as Gemini_2_5_Flash
  participant Hive

  User->>AnalyticsScreen: Tap Refresh Insights
  AnalyticsScreen->>InsightsService: loadInsights(forceRefresh true)
  InsightsService->>InsightsService: needsRefresh check
  InsightsService->>SyncService: syncNow()
  SyncService->>Repositories: sync profile logs meds etc
  Repositories->>Hive: read isSynced false records
  Repositories->>Firestore: write users uid collections
  Repositories->>Hive: set isSynced true
  InsightsService->>CloudFn: fetchDailyInsights HTTPS callable
  CloudFn->>Firestore: buildHistoricalContext profile plus logs
  CloudFn->>CloudFn: scoreHistoricalRecord top 12 records
  CloudFn->>Gemini: generate structured JSON prompt
  Gemini-->>CloudFn: HealthAssistantResponse JSON
  CloudFn-->>InsightsService: parsed response
  InsightsService->>InsightsService: parseDietDrugInteractions
  InsightsService->>InsightsService: computeLogFingerprint SHA256
  InsightsService->>Hive: put insights_cache latest_insights
  InsightsService-->>AnalyticsScreen: CachedInsights
  AnalyticsScreen-->>User: Render score charts interactions summary
```

---

## 4.3 Interaction Diagram — Sequence: Prescription OCR Scan

```mermaid
sequenceDiagram
  autonumber
  participant User
  participant CameraScreen
  participant HealthAssistantService
  participant CloudFn as healthAssistant_Genkit
  participant Firestore
  participant Gemini
  participant PrescriptionRepo
  participant Hive

  User->>CameraScreen: Capture prescription photo
  CameraScreen->>CameraScreen: Encode image base64 data URI
  CameraScreen->>HealthAssistantService: reviewPrescriptionImage
  HealthAssistantService->>CloudFn: callable with imageDataUri
  CloudFn->>Firestore: fetch medications prescription_records
  CloudFn->>Gemini: multimodal prescription analysis
  Gemini-->>CloudFn: structured response
  CloudFn-->>HealthAssistantService: HealthAssistantResponse
  HealthAssistantService-->>CameraScreen: analysis text
  CameraScreen-->>User: Show review modal
  User->>CameraScreen: Confirm save record
  CameraScreen->>PrescriptionRepo: savePrescriptionFromOcr
  PrescriptionRepo->>Hive: put prescription_records uid
  PrescriptionRepo->>Firestore: sync on next cycle
```

---

## 4.4 Entity Relationship Diagram

The logical data model mirrors Firestore collections with local Hive mirrors. The `User` entity corresponds to the Firestore document `users/{uid}`.

```mermaid
erDiagram
  USER ||--o{ MEDICATION : has
  USER ||--o{ FOOD_LOG : has
  USER ||--o{ WORKOUT_LOG : has
  USER ||--o{ ACTIVITY_LOG : has
  USER ||--o{ EXERCISE_LOG : has
  USER ||--o{ WATER_INTAKE_LOG : has
  USER ||--o{ PRESCRIPTION_RECORD : has
  USER ||--o| CACHED_INSIGHTS : caches_locally

  USER {
    string uid PK
    string name
    int age
    string gender
    float weightKg
    float heightCm
    string healthGoal
    float targetWeightKg
    float bmi
    string activityLevel
  }

  MEDICATION {
    string id PK
    string userId FK
    string name
    string dosage
    string time
    boolean isActive
    boolean isSynced
  }

  FOOD_LOG {
    string id PK
    string userId FK
    string mealName
    float calories
    float protein
    float carbs
    float fat
    datetime timestamp
    boolean isSynced
  }

  WORKOUT_LOG {
    string id PK
    string userId FK
    string exerciseName
    int durationMinutes
    int caloriesBurned
    datetime timestamp
    boolean isSynced
  }

  ACTIVITY_LOG {
    string id PK
    string userId FK
    string activityName
    float caloriesBurned
    datetime timestamp
  }

  EXERCISE_LOG {
    string id PK
    string userId FK
    string exerciseId
    int durationMinutes
    float calories
  }

  WATER_INTAKE_LOG {
    string id PK
    string userId FK
    int amount
    datetime timestamp
  }

  PRESCRIPTION_RECORD {
    string id PK
    string userId FK
    string title
    string summary
    string ocrText
    datetime createdAt
  }

  CACHED_INSIGHTS {
    string cacheKey PK
    string userId FK
    string chatResponse
    string logFingerprint
  }
```

**Firestore path mapping:**

| Entity | Firestore Path | Hive Box |
|--------|---------------|----------|
| User (profile) | `users/{uid}` | `user_profile_{uid}` |
| Medication | `users/{uid}/medications/{id}` | `medications_{uid}` |
| FoodLog | `users/{uid}/food_logs/{id}` | `food_logs_{uid}` |
| WorkoutLog | `users/{uid}/workout_logs/{id}` | `workout_logs_{uid}` |
| ActivityLog | `users/{uid}/activity_logs/{id}` | `activity_logs_{uid}` |
| ExerciseLog | `users/{uid}/exercise_logs/{id}` | `exercise_logs_{uid}` |
| WaterIntakeLog | `users/{uid}/water_intake_logs/{id}` | `water_intake_logs_{uid}` |
| PrescriptionRecord | `users/{uid}/prescription_records/{id}` | `prescription_records_{uid}` |
| CachedInsights | *(local only)* | `insights_cache_{uid}` |

---

## 4.5 Database Normalisation (Third Normal Form)

### 4.5.1 First Normal Form (1NF)

All entities use atomic attributes. Repeating groups (e.g., multiple allergies) are stored as `List<String>` arrays within the profile document rather than repeating columns—acceptable in document-oriented stores and normalised logically as a separate `USER_ALLERGY` relation if migrated to relational schema:

```
USER_ALLERGY(userId, allergy) — composite key
```

### 4.5.2 Second Normal Form (2NF)

Each log entity uses a surrogate primary key (`id` / document ID). All non-key attributes (calories, timestamps) depend on the entire primary key, not a partial key. No composite-key partial dependencies exist.

### 4.5.3 Third Normal Form (3NF)

No non-key attribute depends transitively on another non-key attribute:

- **Meal calories** depend on `food_log.id`, not on `mealName` alone.
- **BMI** is derivable from `weightKg` and `heightCm` via `computedBmi`. The stored `bmi` field represents **controlled denormalisation** for AI context efficiency (Genkit `PROFILE_FIELDS` includes `bmi`). Derivation rule: BMI = weightKg / (heightCm/100)². Documented in Appendix A.
- **Medication name** does not determine dosage across records; each medication row is independent.

### 4.5.4 Normalisation Summary

| Form | Status | Evidence |
|------|--------|----------|
| 1NF | Satisfied | Atomic fields; lists model 1:N relationships |
| 2NF | Satisfied | Single-attribute PK per entity |
| 3NF | Satisfied | No transitive dependencies; denormalised BMI documented |

---

## 4.6 Activity Diagram — Authentication and Routing

```mermaid
flowchart TD
  Start([App Launch]) --> InitFirebase[Initialize Firebase and Hive]
  InitFirebase --> AuthGate{AuthGate listen authState}
  AuthGate -->|No user| Onboarding{First launch?}
  Onboarding -->|Yes| ShowOnboarding[OnboardingScreen]
  Onboarding -->|No| Login[EnhancedLoginScreen]
  ShowOnboarding --> Login
  AuthGate -->|User signed in| ActivateHive[UserHiveScope.activateUser]
  ActivateHive --> FetchCloud[Fetch Firestore data]
  FetchCloud --> ProfileCheck{Profile complete?}
  ProfileCheck -->|No| Setup[ProfileSetupScreen]
  ProfileCheck -->|Yes| Main[MainScaffold 5 tabs]
  Setup -->|Submit| Main
  Login -->|Success| ActivateHive
  Main --> End([User session active])
```

---

## 4.7 Component Diagram

```mermaid
flowchart TB
  subgraph presentation [Presentation Layer]
    HomeUI[Home Dashboard]
    LogsUI[Logs Tabs]
    InsightsUI[Analytics Screen]
    ChatUI[AI Chat Screen]
    SettingsUI[Settings]
  end

  subgraph application [Application Layer]
    Providers[Provider State Notifiers]
    Repos[Repositories]
  end

  subgraph domain [Domain Layer]
    Models[Hive Models]
    Services[Core Services]
  end

  subgraph infrastructure [Infrastructure Layer]
    HiveDB[(Hive Local DB)]
    FirebaseAuth[Firebase Auth]
    FirestoreDB[(Firestore)]
    CloudFunctions[Genkit Cloud Functions]
    HealthConnect[Health Connect API]
    LocalNotif[Local Notifications]
  end

  HomeUI --> Providers
  LogsUI --> Providers
  InsightsUI --> Services
  ChatUI --> Services
  SettingsUI --> Providers

  Providers --> Repos
  Services --> Repos
  Repos --> Models
  Repos --> HiveDB
  Repos --> FirestoreDB

  Services --> CloudFunctions
  Services --> HiveDB
  HomeUI --> HealthConnect
  Providers --> LocalNotif
  presentation --> FirebaseAuth
```

---

## 4.8 Package Diagram

```mermaid
flowchart TB
  subgraph lib [lib]
    subgraph core [core]
      core_services[services]
      core_theme[theme]
      core_widgets[widgets]
    end

    subgraph features [features]
      auth[auth]
      profile[profile]
      home[home]
      logs[logs]
      medication[medication]
      nutrition[nutrition]
      workout[workout]
      exercise[exercise]
      activity[activity]
      analytics[analytics]
      ai[ai]
      ocr[ocr]
      settings[settings]
      onboarding[onboarding]
    end

    main_dart[main.dart]
    auth_gate[auth_gate.dart]
  end

  subgraph backend [reliv-genkit/functions]
    index_ts[index.ts healthAssistant]
  end

  main_dart --> core
  main_dart --> features
  auth_gate --> auth
  auth_gate --> profile
  features --> core
  ai --> backend
  analytics --> ai
  ocr --> ai
```

---

## 4.9 Deployment Diagram

```mermaid
flowchart TB
  subgraph devices [Client Devices]
    Android[Android App APK]
    iOS[iOS App]
  end

  subgraph firebase [Firebase Project reliv-77023]
    AuthSvc[Firebase Authentication]
    FirestoreSvc[Cloud Firestore]
    AppCheck[Firebase App Check]
    subgraph functions [Cloud Functions us-central1]
      HealthAsst[healthAssistant Genkit Action]
    end
    SecretMgr[Secret Manager GEMINI_API_KEY]
  end

  subgraph google [Google AI]
    GeminiAPI[Gemini 2.5 Flash API]
  end

  subgraph local [On-Device]
    HiveStore[(Hive Encrypted Storage)]
    HealthKit[Health Connect or HealthKit]
    NotifEngine[Local Notification Scheduler]
  end

  Android --> HiveStore
  iOS --> HiveStore
  Android --> HealthKit
  iOS --> HealthKit
  Android --> NotifEngine
  iOS --> NotifEngine

  Android --> AuthSvc
  iOS --> AuthSvc
  Android --> FirestoreSvc
  iOS --> FirestoreSvc
  Android --> AppCheck
  Android --> HealthAsst
  iOS --> HealthAsst

  HealthAsst --> SecretMgr
  HealthAsst --> FirestoreSvc
  HealthAsst --> GeminiAPI
```

---

---

## 4.10 Firestore Data Architecture (Detailed Design)

Cloud Firestore organises Reliv data as a **hierarchical document store** rooted at collection `users`. Each authenticated Firebase UID corresponds to document `users/{uid}`, which stores flattened profile fields (mirroring `UserProfile.toMap()`). Subcollections partition write throughput and security rules per domain:

```
users/{uid}                          ← profile attributes (name, bmi, healthGoal, …)
users/{uid}/medications/{medId}
users/{uid}/food_logs/{logId}
users/{uid}/workout_logs/{logId}
users/{uid}/water_intake_logs/{logId}
users/{uid}/activity_logs/{logId}
users/{uid}/exercise_logs/{logId}
users/{uid}/prescription_records/{recordId}
```

This structure offers three engineering advantages over the initially proposed PostgreSQL normalised schema. First, **colocation by user** simplifies Genkit context queries: `fetchCollectionRecords()` iterates configured subcollections under a single UID without cross-tenant joins. Second, **schema flexibility** accommodates evolving log attributes (e.g., adding macro fields to food logs) without Alembic-style migrations—critical during rapid MVP iteration. Third, **security rule expressiveness** permits rules of the form `request.auth.uid == userId` at path prefix granularity, although production hardening of Firestore rules remains recommended future work.

Document identifiers align with client-generated IDs (`NUT_*`, `MED_*` UUID prefixes) ensuring idempotent upserts: synchronising the same logical entity twice overwrites an identical document rather than creating duplicates—a property exploited by repository `set()` operations illustrated in `NutritionRepository.syncFoodLog`:

```dart
await _firestore
    .collection('users')
    .doc(userId)
    .collection('food_logs')
    .doc(log.id)
    .set(log.toMap());
log.isSynced = true;
await log.save();
```

Timestamp heterogeneity in Firestore (string ISO-8601 from Flutter, Firestore `Timestamp` objects from server SDK, numeric epoch milliseconds from legacy experiments) necessitated defensive normalisation in Genkit via `normalizeText()` and `toTimestampMs()`. The `fetchCollectionRecords()` function attempts multiple `orderBy` fields (`timestamp`, `createdAt`, `recordedAt`) sequentially until a query succeeds—an pragmatic resilience pattern born from inconsistent early client implementations rather than ideal schema governance.

---

## 4.11 Health Intelligence Layer — Logical Design

Although Reliv's proposal abstract references Retrieval-Augmented Generation (RAG) (Lewis et al., 2020), the implemented **Health Intelligence Layer** constitutes a distinct architectural variant: **structured context retrieval with lexical relevance scoring**, not embedding-based nearest-neighbour search. Figure 4.1 (described narratively below) outlines the pipeline executed within `buildHistoricalContext()` in `reliv-genkit/functions/src/index.ts`.

**Stage 1 — Temporal parsing.** Function `parseTimeRangeFromQuery()` inspects natural language temporals ("today", "last week", "past 7 days") anchored to `clientCurrentTime` supplied by the mobile client, preventing server-side timezone ambiguity.

**Stage 2 — Parallel collection fetch.** Seven subcollections are queried concurrently with per-collection document caps (10–15 records) preventing unbounded read costs.

**Stage 3 — Record flattening.** `buildRecordText()` projects each document into canonical line-oriented text using `FIELD_ALIASES`, stripping null fields and normalising Firestore Timestamp objects to ISO strings.

**Stage 4 — Relevance scoring.** `scoreHistoricalRecord()` awards points for query term overlap (+3 per term) and domain alignment (+6 when query mentions exercise and record contains workout vocabulary). This heuristic approximates information retrieval without vector infrastructure.

**Stage 5 — Top-K truncation.** Records sort by score then recency; the top twelve proceed. Concatenated context truncates at `MAX_CONTEXT_CHARS = 6000` to respect Gemini context window economics.

**Stage 6 — Structured generation.** Gemini 2.5 Flash receives system and user prompts with Zod-enforced JSON output at temperature 0.1, minimising creative divergence in safety-sensitive phrasing.

The design trades semantic recall (possible with embeddings) for **determinism, auditability, and zero embedding storage cost**—a defensible MVP compromise documented for examiner scrutiny.

---

## 4.12 Security and Trust Boundary Design

Security boundaries partition as follows:

| Boundary | Mechanism |
|----------|-----------|
| Client ↔ Firebase Auth | Email/password, Google OAuth; ID tokens attached to callable requests automatically |
| Client ↔ Cloud Functions | `onCallGenkit` rejects unauthenticated invocations (`HttpsError unauthenticated`) |
| Client ↔ Firestore | Firebase SDK with authenticated context; App Check on Android |
| Cloud Function ↔ Gemini | `GEMINI_API_KEY` via Secret Manager; never embedded in Flutter binaries |
| Local storage | UID-scoped Hive boxes; deactivated on logout without deletion |

The system **does not** implement end-to-end encryption for health logs at rest in Firestore—a limitation acknowledged for production hardening. Local Hive files reside in application sandbox directories protected by OS-level permissions.

---

## 4.13 Chapter Summary

The system design demonstrates a layered mobile architecture with offline-first Hive persistence, Firestore cloud mirror, and a single Genkit callable for AI operations. UML artefacts provide traceability from domain classes through interaction flows to deployment topology, while the ERD and 3NF analysis satisfy database design requirements for the FYP report.
