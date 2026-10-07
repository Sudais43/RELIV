# Chapter 2: Problem Analysis

## 2.1 Existing Systems

The consumer digital wellness market is dominated by category-specific applications that excel within narrow domains but fail to integrate pharmacological, nutritional, and activity data into a unified reasoning model. Table 2.1 summarises representative existing systems and their primary capabilities.

**Table 2.1 — Comparison of Existing Digital Wellness Systems**

| System | Primary Domain | Key Capabilities | AI / Intelligence | Cross-Pillar Integration |
|--------|---------------|------------------|-------------------|--------------------------|
| **Apple Health** | Activity & vitals aggregation | Steps, heart rate, sleep (device-dependent), health records API | Limited (trends, no conversational reasoning) | Aggregates data; no diet–drug reasoning |
| **Google Fit** | Fitness tracking | Steps, workouts, heart points, connected apps | Minimal personalised coaching | No medication awareness |
| **MyFitnessPal** | Nutrition | Calorie/macro logging, barcode scan, large food database | Premium AI meal logging (2024+) | No medication interaction checks |
| **Medisafe** | Medication adherence | Reminders, drug interaction checker (database), caregiver alerts | Rule-based interaction alerts | No nutrition or exercise integration |
| **Strong / Jefit** | Strength training | Workout templates, progressive overload logging | None | Isolated from diet and meds |
| **Manual tracking** (paper/spreadsheets) | General | Full user control | None | Entirely manual synthesis |

These systems collectively demonstrate that users have access to **accurate logging** within silos but lack **holistic intelligence** that connects pharmacological constraints to dietary and exertion recommendations.

---

## 2.2 Drawbacks of Existing Systems

### 2.2.1 Data Siloisation

Each application maintains its own datastore with incompatible schemas. A user's statin prescription in Medisafe has no visibility into grapefruit logged in MyFitnessPal, and neither informs workout intensity planned in Google Fit. The burden of cross-referencing falls entirely on the user.

### 2.2.2 Absence of Context-Aware AI Reasoning

While some medication apps provide static drug–drug interaction databases, few combine **personalised log history** (recent meals, workouts, hydration) with **generative explanation** of why a specific combination is risky. Generic fitness AI coaches ignore pharmacological side effects such as fatigue or electrolyte sensitivity.

### 2.2.3 Reactive Rather Than Proactive UX

Existing tools primarily record past behaviour. They rarely synthesise a daily plan that simultaneously respects medication timing, caloric targets derived from biometrics, and safe exercise intensity—then explain the rationale in natural language.

### 2.2.4 Connectivity Dependence

Many AI-enhanced wellness tools require continuous network access. Users in low-connectivity environments lose access to logging and guidance simultaneously, despite health management being a daily offline activity.

### 2.2.5 Opaque Recommendations

Black-box algorithmic outputs ("Eat 300 fewer calories") without clinical or behavioural justification reduce trust and long-term adherence, particularly in healthcare-adjacent domains where safety is paramount.

---

## 2.3 Proposed System — Reliv

Reliv addresses the identified drawbacks through a **three-pillar unified architecture** augmented by a cloud-hosted Health Intelligence Layer.

```mermaid
flowchart TB
  subgraph client [Flutter Mobile Client]
    UI[Material 3 UI]
    Hive[Hive Per-UID Storage]
    HealthAPI[Health Connect Steps]
  end

  subgraph pillars [Three Health Pillars]
    Med[Medication and OCR]
    Nut[Nutrition and Hydration]
    Fit[Exercise and Activity]
  end

  subgraph cloud [Firebase Cloud]
    Auth[Firebase Auth]
    FS[Firestore]
    CF[Genkit healthAssistant]
    Gemini[Gemini 2.5 Flash]
  end

  UI --> pillars
  pillars --> Hive
  Hive -->|SyncService push| FS
  UI -->|Insights and Chat| CF
  CF --> FS
  CF --> Gemini
  CF -->|Structured JSON| UI
  HealthAPI --> UI
  Auth --> UI
```

**Key differentiators of the proposed system:**

1. **Unified data model** — All pillars persist to UID-scoped Hive boxes and mirror to Firestore subcollections under `users/{uid}/`.
2. **Context-engineered AI** — The Genkit backend retrieves profile fields and recent logs, scores relevance, and injects context into Gemini prompts (top 12 records, 6000-character cap).
3. **Offline-first operation** — Logging, reminders, and cached insights function without network; sync occurs on connectivity restoration or explicit refresh.
4. **Explainable outputs** — Structured responses include chat narrative, suggestion categories (`mealPlan`, `exercisePlan`, `healthSuggestion`), and indexed diet–drug interaction metrics for UI rendering.
5. **Dual OCR pipeline** — Cloud Gemini multimodal for prescription camera capture; on-device ML Kit for rapid local text extraction in the medication sheet.

---

## 2.4 Stakeholders

**Table 2.2 — Stakeholder Analysis**

| Stakeholder | Role | Interest | Reliv Engagement |
|-------------|------|----------|------------------|
| **Patient / End User** | Primary actor managing daily health | Simplified unified tracking, safe AI guidance, offline access | Full application usage |
| **Healthcare Provider** | Physician or pharmacist (indirect) | Accurate medication list, adherence visibility | Future: export med list; current: structured prescription records |
| **Caregiver** | Family member assisting patient (future) | Monitor dependent's adherence | Out of scope; noted for future multi-profile support |
| **Software Developer / Maintainer** | Engineering team | Modular codebase, testable services, cloud scalability | Feature-module architecture, Genkit single callable |
| **Academic Evaluator** | FYP supervisor and examination panel | Rigorous requirements, UML design, testing evidence | This documentation and demonstrable MVP |
| **Cloud Platform Operator** | Firebase / Google Cloud | Secure, cost-bounded AI invocation | App Check, authenticated callables, secret-managed API keys |

---

## 2.5 Actor Goal List

**Table 2.3 — Actor Goal List**

| Actor | Goal | Reliv Feature / Module |
|-------|------|------------------------|
| Patient | Register and securely sign in | `AuthService`, `EnhancedLoginScreen`, Google Sign-In |
| Patient | Complete health profile with BMI and goals | `ProfileSetupScreen`, `UserProfile`, `RelivProfileScreen` |
| Patient | Add medications and receive reminders | `MedsTab`, `MedsProvider`, `NotificationService` |
| Patient | Scan and digitise prescriptions | `CameraScreen`, `PrescriptionsTab`, Genkit OCR |
| Patient | Log meals and view macro breakdown | `NutritionTab`, `FoodLog`, `MacroSummaryCard` |
| Patient | Log workouts and track calories burned | `WorkoutTab`, `WorkoutLog`, `ExerciseService` |
| Patient | View daily steps and weekly comparison | `HealthService`, `CaloriesStepsComparisonCard` |
| Patient | Ask health questions in natural language | `AIChatScreen`, `ChatService` |
| Patient | Review AI-generated daily insights | `AnalyticsScreen`, `InsightsService` |
| Patient | Understand diet–drug interaction risks | `InsightsInteractionsSection`, `DietDrugInteraction` model |
| Patient | Save AI-suggested meal or workout plans | `HealthAssistantService.saveMealPlanSuggestion` |
| Patient | Use app offline and sync when online | `UserHiveScope`, `SyncService` |
| Patient | Customise theme and notifications | `SettingsScreen`, `ThemeModeProvider` |
| System | Push unsynced local data to Firestore | `SyncService.syncNow` (5-min interval, connectivity trigger) |
| System | Schedule medication and hydration reminders | `NotificationService`, `MedicineNotificationHandler` |
| System | Fetch OS health step data | `HealthService.getWeeklySteps` |
| Health Intelligence Layer | Assemble user context and generate safe guidance | Genkit `healthAssistant`, `buildHistoricalContext` |

---

## 2.6 Comparative Limitations of the Initial Reliv Prototype Architecture

Before the architectural pivot described in Chapter 1, the project encountered specific technical impediments that informed the proposed system's final shape. Understanding these failures clarifies **why** particular design decisions were taken rather than treating the current stack as a default choice.

The FastAPI backend required separate hosting, environment variable management, and CORS configuration for mobile clients. Each API endpoint duplicated validation logic already expressible through Firestore security rules and Genkit input schemas. PostgreSQL normalisation—while academically appropriate for relational reporting—introduced migration scripts for every new log attribute (e.g., adding `healthGoal` and `targetWeightKg` to the profile entity during MVP 1.1). Supabase realtime subscriptions were underutilised because the dominant synchronisation pattern became **write-behind caching** from Hive rather than live collaborative editing.

ObjectBox was intended to power local drug–drug interaction lookups; however, maintaining a parallel object graph alongside Hive food and medication logs created **dual persistence complexity**. When prescription and insights models registered conflicting Hive typeIds (20–22 already assigned to exercise adapters), application startup crashed with `HiveError: There is already a TypeAdapter for typeId 20`. The resolution—reassigning typeIds 23–25 and consolidating on Hive—exemplifies the maintenance cost of polyglot embedded databases in constrained mobile projects.

Tesseract OCR produced character-level output requiring regular-expression post-processing that failed on non-standard prescription layouts. The dual-path OCR strategy in the current system (Genkit multimodal for Records tab; ML Kit for rapid Meds sheet entry) emerged directly from this inadequacy: cloud inference handles semantic extraction; on-device recognition handles latency-sensitive partial input.

These experiences align with software engineering guidance favouring **boring, cohesive technology stacks** over maximal heterogeneity unless each additional component delivers irreplaceable capability (World Health Organization, 2018).

---

## 2.7 Problem Domain Constraints Influencing Design

Several non-functional constraints shaped Reliv beyond feature checklists:

**Regulatory posture.** Reliv is positioned as a wellness companion, not a Software as a Medical Device (SaMD). AI outputs include explicit informational disclaimers implicitly through phrasing constraints in the Genkit system prompt ("actionable guidance" rather than "diagnosis"). This boundary influenced the decision not to implement automated diagnostic interpretation of laboratory reports.

**Network heterogeneity.** Target users may log medications in clinical waiting rooms with intermittent Wi-Fi. Offline-first Hive writes guarantee zero data loss on submission; synchronisation retries obviate user-visible error modals for transient failures—a usability lesson learned when early Supabase-dependent builds blocked meal logging entirely when offline.

**Demonstration reliability.** FYP evaluation requires reproducible demos across examiner devices. Google Sign-In configuration (SHA-1 fingerprint per developer machine) and Firebase App Check debug tokens were documented after authentication failures during branch switching—operational challenges now captured in project setup guides rather than silently assumed.

---

## 2.8 Summary

Existing wellness applications solve isolated problems effectively but collectively fail to integrate medication, nutrition, and physical activity into a coherent, intelligently reasoned whole. Reliv's proposed architecture directly targets the Integration Gap through unified persistence and the Intelligence Gap through context-engineered cloud AI—while maintaining offline usability and explainable outputs essential for user trust in health-adjacent software.
