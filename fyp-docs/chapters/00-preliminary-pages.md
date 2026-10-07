# Preliminary Pages

> **Note:** Title page, declaration, dedication, and approval pages should be completed manually using the templates in Appendix A of the DSE FYP Handbook before final submission.

---

## Abstract

The modern digital wellness landscape is characterized by widespread adoption of mobile health (mHealth) applications and artificial intelligence (AI) companions; however, these tools typically operate in isolated silos. Nutritional trackers, medication reminders, and fitness dashboards rarely share a unified data model or reasoning layer, forcing users to manually integrate diet, exercise, and pharmacological regimens. This fragmentation increases cognitive load, elevates the risk of harmful food–drug interactions, and reduces long-term adherence to holistic health routines.

This project proposes **Reliv**, an AI-powered holistic wellness ecosystem designed to address this integration gap. Reliv unifies three critical pillars of health: **medication**, **nutrition**, and **physical activity**. The core innovation lies in its **Health Intelligence Layer**, which applies context engineering and structured retrieval from the user's unified health profile to generate cohesive, actionable guidance grounded in clinical reasoning patterns. User data—including OCR-digitized prescription records, medication schedules, food logs, workout logs, and biometric profile attributes—is aggregated locally in an offline-first architecture and synchronized to Firebase Firestore for cloud-backed AI processing.

The mobile client is implemented in **Flutter** with **Hive** for per-user local persistence, ensuring usability in low-connectivity environments. The intelligence backend is deployed as a **Firebase Cloud Function** powered by **Google Genkit** and **Gemini 2.5 Flash**, which assembles historical context from Firestore, scores record relevance, and returns structured JSON responses including diet–drug interaction alerts and personalized meal or exercise plan suggestions. By separating deterministic data retrieval from probabilistic language-model reasoning, the system reduces opaque "black box" recommendations and supports explainable health interventions.

Key deliverables include secure authentication (email and Google Sign-In), a multi-step health profile wizard with BMI and goal tracking, medication management with local reminders, nutrition and workout logging, Health Connect step synchronization, a scrollable Insights dashboard with health score and analytics charts, and a conversational AI assistant. The objective is to reduce cognitive load, improve medication adherence, and foster user trust through personalized, context-aware, and transparent health guidance.

This abstract reflects the **implemented system architecture** as of MVP branch `mvp1.1`: Flutter client, Hive offline store, Firestore cloud persistence, and Firebase Genkit Cloud Functions invoking Gemini 2.5 Flash. Earlier proposal documents referenced FastAPI, PostgreSQL, and Tesseract OCR; those components were superseded during iterative development for reasons elaborated in Section 1.7 of Chapter 1. Terminology such as "Retrieval-Augmented Generation" is retained in conceptual framing; operationally, the Health Intelligence Layer performs structured Firestore retrieval with lexical relevance scoring rather than vector embedding search (Lewis et al., 2020).

---

## Project in Brief

| Field | Detail |
|-------|--------|
| **Project Title** | Reliv — AI-Powered Holistic Wellness Ecosystem |
| **Objective** | Unify medication, nutrition, and physical activity data into a single platform with context-engineered AI insights for safe, personalized health management |
| **Undertaken By** | *[Student Name, Registration No. — fill before submission]* |
| **Supervised By** | *[Supervisor Name, Designation — fill before submission]* |
| **Date Started** | *[Month, Year]* |
| **Date Completed** | *[Month, Year]* |
| **Organization** | Department of Software Engineering, IIUI (Academic FYP) |

### Tools Used

| Category | Tools |
|----------|-------|
| Mobile framework | Flutter, Dart SDK ^3.10.4 |
| State management | Provider |
| Local database | Hive / hive_flutter |
| Cloud platform | Firebase (Auth, Firestore, Cloud Functions, App Check, FCM) |
| AI engine | Firebase Genkit, Gemini 2.5 Flash |
| Charts | fl_chart |
| Health APIs | health package (Health Connect / HealthKit) |
| OCR | google_mlkit_text_recognition, Gemini multimodal |
| Notifications | flutter_local_notifications |
| IDE / VCS | VS Code / Android Studio, Git, GitHub |
| Backend runtime | Node.js 24, TypeScript, Firebase CLI |
