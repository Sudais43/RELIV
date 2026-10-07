# Chapter 1: Introduction

## 1.1 Introduction of the Project

The landscape of modern personal computing has undergone a profound paradigm shift. Over the past decade, smartphones have systematically supplanted traditional computing interfaces for a vast array of daily computational functions, ranging from basic communication to complex data processing (Salihu et al., 2025). Within this ecosystem, mobile health (mHealth) applications have emerged as indispensable tools for chronic disease management, fitness tracking, and lifestyle intervention. Driven by global demand for accessible healthcare solutions, the mHealth sector has experienced explosive growth; as early as 2018, an estimated 1.7 billion smartphone users had downloaded health-related applications (Salihu et al., 2025).

Concurrently, the integration of Artificial Intelligence (AI) into consumer software has catalysed intelligent support systems that offer continuous, responsive interactions. Recent empirical data indicates that AI virtual companion applications have amassed over 100 million registered users and surpassed 500 million global downloads (Liu et al., 2026). These systems simulate situational resonance and semantic empathy, forming psychological bonds that can alleviate social isolation and enhance subjective well-being (Liu et al., 2026).

The intersection of the multi-billion-user mHealth market and the expanding AI companion sector presents an opportunity to redefine digital wellness. Despite high adoption, the current ecosystem suffers from a **Fragmentation Crisis**: caloric trackers, exercise dashboards, and medication reminders operate in isolated silos. Users must manually synthesise dietary advice, fitness metrics, and pharmaceutical guidelines without intelligent cross-pillar reasoning.

**Reliv** is a Flutter-based mobile application developed to resolve this crisis. It unifies medication management, nutrition logging, and physical activity tracking within a single offline-capable platform, augmented by a cloud-hosted **Health Intelligence Layer** (Firebase Genkit + Gemini 2.5 Flash) that generates personalised summaries, diet–drug interaction alerts, and actionable meal or exercise plan suggestions from the user's consolidated health profile.

---

## 1.2 Purpose of the Project

The purpose of Reliv is to deliver a commercially viable Minimum Viable Product (MVP) that:

1. **Consolidates** fragmented health data into one user-scoped datastore (Hive locally, Firestore in cloud).
2. **Automates** contextual reasoning over that data through a secure, authenticated AI pipeline.
3. **Explains** recommendations transparently so users understand the clinical or behavioural rationale.
4. **Operates reliably** in low-connectivity settings through offline-first persistence and background synchronisation.

Reliv targets individuals managing daily wellness routines—particularly those balancing medication schedules with dietary and exercise goals—who require integrated guidance rather than disconnected logging tools.

---

## 1.3 Project Motivation

### 1.3.1 The Integration and Intelligence Gap

The fundamental problem paralysing modern digital health management is the persistence of **isolated silos** of user data. Nutritional applications operate independently of pharmacological monitoring tools, and neither interfaces intelligently with physical activity dashboards. A user might unknowingly consume foods that inhibit medication absorption or engage in strenuous exercise that exacerbates drug-induced fatigue because their calorie-counting application has no awareness of their pharmacological regimen.

This disconnect creates the **Integration Gap** (no centralised data pipeline merging diet, exercise, and medication) and the **Intelligence Gap** (no proactive, contextual reasoning over merged data). Existing platforms may log steps or calories accurately but fail to synthesise guidance that adapts to a new medication schedule. Users suffer cognitive load, decision fatigue, and non-adherence to optimised routines.

### 1.3.2 Psychological and Behavioural Motivation

Drawing on attachment theory in digital contexts, continuous interactions with intelligent systems that understand a user's health context can positively influence **Self-Concept Clarity (SCC)**—the coherence of one's understanding of personal traits and goals (Liu et al., 2026). By reducing the mental burden of manual health integration, Reliv aims to foster confidence, reduced anxiety, and clearer holistic self-understanding.

### 1.3.3 Sustainable Development Goals

Reliv aligns with the United Nations Sustainable Development Goals:

| SDG | Alignment |
|-----|-----------|
| **SDG 3 — Good Health and Well-Being** | Promotes medication adherence, safe nutrition, and physical activity through integrated monitoring and AI-guided interventions |
| **SDG 9 — Industry, Innovation and Infrastructure** | Deploys scalable cloud-native AI infrastructure (Firebase Genkit) on commodity mobile hardware |

---

## 1.4 Scope of the Project

### 1.4.1 In-Scope Features (Implemented)

| Domain | Features |
|--------|----------|
| **Authentication** | Email/password registration and login, Google Sign-In, password reset, session persistence |
| **User profile** | Multi-step profile wizard (demographics, BMI, allergies, conditions, health goals, target weight), Reliv Profile settings screen |
| **Medication** | Add/edit/discontinue medications, medicine catalog search, dose logging, local push reminders |
| **Prescription OCR** | Camera capture → Gemini multimodal analysis; ML Kit text recognition in add-prescription sheet; prescription records tab |
| **Nutrition** | Food logging with macros, macro summary, meal search from JSON catalog |
| **Hydration** | Water intake logging with Firestore sync |
| **Exercise** | Workout logging, exercise catalog with MET-based calorie estimation, active workout flow |
| **Health metrics** | Health Connect / HealthKit step sync, weekly steps vs calories comparison on Home dashboard |
| **AI assistant** | Conversational chat grounded in user Firestore context via `healthAssistant` Cloud Function |
| **Insights** | Cached daily AI summary, diet–drug interaction cards, health score, fuel vs burn chart, exercise consistency chart, medication adherence display |
| **System** | Per-UID Hive isolation, offline persistence, Firestore push sync, theme toggle, notification settings |

### 1.4.2 Out-of-Scope Features

The following are explicitly excluded from the current MVP:

- Real-time wearable hardware integration beyond OS-level Health Connect / HealthKit APIs
- Medical diagnosis or laboratory result interpretation
- Family or caregiver multi-profile management
- Mood logging and mental wellness journaling (UI stub exists but is not functional)
- PDF medication export, grocery list generation, biometric authentication
- Dedicated real-time conversational chatbot separate from the AI tab (single chat interface is in scope)
- Vector embedding database or full retrieval-augmented generation (RAG) pipeline—the system uses structured Firestore retrieval with keyword scoring

### 1.4.3 Objectives

To address the Integration and Intelligence Gap, Reliv is guided by four primary objectives:

**Objective 1 — Unified health platform.** Architect a centralised data ingestion layer handling OCR prescriptions, structured dietary logs, workout logs, and anthropometric profile data in per-user Hive boxes synchronised to Firestore. *Implemented via* `UserHiveScope`, repository pattern, and `SyncService`.

**Objective 2 — Personalised AI guidance.** Generate contextual meal and exercise plan suggestions using Gemini 2.5 Flash with structured JSON output, cross-referencing medications and logs. *Implemented via* `HealthAssistantService`, Genkit `healthAssistant` callable, and plan persistence to Hive.

**Objective 3 — Explainable recommendations.** Deliver chat responses and insight summaries that articulate the rationale behind suggestions, including explicit diet–drug interaction warnings. *Implemented via* structured `HealthAssistantResponse`, Insights dashboard, and interaction detail sheets.

**Objective 4 — Modular, scalable architecture.** Separate mobile presentation (Flutter), cloud persistence (Firestore), and AI generation (Genkit Cloud Functions) to enable independent scaling. *Implemented via* feature-module directory structure and decoupled service layer in `lib/core/services/`.

---

## 1.5 Significance of the Project

Reliv extends beyond dashboard convenience by addressing a structural failure in consumer health technology: the absence of cross-domain intelligence. By treating medication, meals, and movement as interconnected variables within one ecosystem—and applying a context-engineered AI layer over unified data—the project demonstrates a practical model for safe, personalised mHealth applications. The offline-first design further ensures accessibility in regions with intermittent connectivity, supporting equitable digital health access aligned with SDG 3 and SDG 9.

---

## 1.6 Report Organisation

| Chapter | Content |
|---------|---------|
| Chapter 2 | Problem analysis: existing systems, drawbacks, proposed solution, stakeholders |
| Chapter 3 | System analysis: requirements, use case diagram, fully dressed use cases |
| Chapter 4 | System design: UML diagrams, ERD, normalisation |
| Chapter 5 | Implementation: tools, modules, deployment |
| Chapter 6 | Testing: methods, test cases, results |
| Chapter 7 | Conclusion: achievements, limitations, future work |

---

## 1.7 Evolution of the Technical Architecture

An important dimension of this project—often omitted in greenfield software reports—is the **deliberate architectural pivot** undertaken during development. The initial Reliv proposal documented in early SDP1 artefacts specified a heterogeneous stack comprising a React Native mobile client, a self-hosted FastAPI REST backend, a PostgreSQL relational database, Supabase for real-time synchronisation, ObjectBox for on-device drug interaction queries, and Tesseract OCR for prescription digitisation. While each component was defensible in isolation, integrated development revealed compounding friction: maintaining a bespoke Python API alongside a mobile client introduced deployment overhead; PostgreSQL schema migrations conflicted with the document-oriented nature of heterogeneous health logs; Supabase overlapped functionally with Firebase services already adopted for authentication experiments; and Tesseract's accuracy on curved, low-contrast prescription photographs proved inadequate without substantial preprocessing pipelines.

The pivot to the **current production architecture** was therefore evidence-driven rather than arbitrary. Flutter replaced React Native to unify UI consistency across Android demonstration devices and to leverage Material 3 theming for the Insights redesign. Firebase Firestore replaced PostgreSQL/Supabase because health logs map naturally to nested document paths (`users/{uid}/food_logs/{id}`), eliminating ORM impedance mismatch and reducing backend boilerplate. Hive replaced ObjectBox after a type-adapter collision during multi-model registration (`HiveError: There is already a TypeAdapter for typeId 20`) forced a systematic audit of adapter IDs—an instructive lesson in explicit schema governance for embedded databases. Gemini multimodal OCR via Genkit replaced Tesseract because cloud inference could interpret prescription layout semantically rather than relying on brittle character recognition alone, while a secondary ML Kit path preserved offline-capable text extraction for rapid medication entry.

This evolution does not invalidate the original design rationale; rather, it reflects **iterative refinement** consistent with agile and evolutionary prototyping methodologies recognised in software engineering literature. Subsequent chapters document the implemented architecture honestly, noting where proposal terminology (e.g., "RAG pipeline") persists conceptually but differs operationally (structured Firestore retrieval with keyword scoring rather than vector embeddings).

---

## 1.8 Engineering Approach and Best Practices Adopted

The implementation adhered to several industry best practices selected for maintainability, security, and academic reproducibility:

**Offline-first mobile architecture.** User interactions write to local Hive storage synchronously; network synchronisation is asynchronous and idempotent via `isSynced` flags. This pattern follows Firebase's recommended offline persistence philosophy adapted for explicit repository control (Google, 2024).

**Separation of concerns via feature modules.** Each domain—authentication, profile, logs, analytics, AI—resides under `lib/features/` with co-located models, providers, repositories, and screens. Core cross-cutting services (`SyncService`, `InsightsService`, `UserHiveScope`) remain in `lib/core/services/` to prevent circular dependencies.

**Singleton service pattern with explicit lifecycle.** Services such as `SyncService.instance` and `InsightsService.instance` initialise once in `main.dart` deferred startup, avoiding duplicate timer registration—a defect encountered during early testing when hot reload instantiated multiple sync timers.

**Schema-validated AI outputs.** The Genkit backend defines Zod schemas (`HealthAssistantResponseSchema`) mirroring Dart parsing classes, enforcing structural contracts between probabilistic language-model outputs and deterministic UI rendering—a critical practice when LLM hallucination risk is non-negligible in health-adjacent domains.

**Per-user data isolation.** `UserHiveScope` suffixes box names with Firebase UID, addressing a real-world requirement for shared-family devices and preventing Protected Health Information (PHI) bleed across sessions—a design decision prompted by manual QA scenarios during MVP branch switching.

**Token economy for AI calls.** `InsightsService.computeLogFingerprint()` applies SHA-256 hashing over log timestamps and box cardinalities, suppressing redundant Genkit invocations when data is unchanged. This reflects responsible cloud cost management during iterative development.

---

## 1.9 Research and Development Methodology

Development proceeded through iterative cycles aligned with the IIUI FYP process: proposal acceptance (SDP1), supervised implementation sprints (SDP2), and continuous documentation synchronisation with codebase state. Requirements were validated against **implemented behaviour** rather than aspirational feature lists—an explicit response to scope creep identified when early documentation described fifty use cases including mood journaling, grocery list generation, and family profiles that were never merged into the main branch.

Primary data for AI contextualisation originates from **actual user-generated logs** stored in Firestore; no synthetic patient datasets were injected. Medicine catalog reference data derives from curated JSON (`medicines_total.json`) seeded into Hive at first launch. This constrains generalisability but enhances **ecological validity** for demonstration and viva examination: the examiners interact with a system reflecting authentic data flows rather than mocked API stubs—the latter having been removed after the `FEATURES_REPORT.md` mock-delay AI path was replaced by live Genkit integration.
