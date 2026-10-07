# Appendix A: Data Dictionary

This appendix documents the primary data entities persisted in Hive (local) and Firestore (cloud). Hive box names are UID-scoped: `{baseName}_{firebaseUid}`.

---

## A.1 Hive Type Identifiers

| typeId | Class | Source File |
|--------|-------|-------------|
| 0 | `Medication` | `medication_model.dart` |
| 2 | `FoodLog` | `food_model.dart` |
| 3 | `ActivityLog` | `activity_model.dart` |
| 4 | `UserProfile` | `user_profile_model.dart` |
| 5 | `WorkoutPlan` | `workout_model.dart` |
| 6 | `Exercise` (in plan) | `workout_model.dart` |
| 7 | `MealPlan` | `meal_plan_model.dart` |
| 8 | `WorkoutLog` | `workout_log_model.dart` |
| 10 | `Medication` (dose log) | `logs/models/medication.dart` |
| 12 | `WaterIntakeLog` | `water_intake_log.dart` |
| 20 | `Exercise` (catalog) | `exercise_model.dart` |
| 21 | `ExerciseLog` | `exercise_log_model.dart` |
| 23 | `PrescriptionRecord` | `prescription_record_model.dart` |
| 24 | `CachedInsights` | `cached_insights_model.dart` |
| 25 | `DietDrugInteraction` | `cached_insights_model.dart` |

---

## A.2 User Profile (`user_profile_{uid}` / `users/{uid}`)

| Field | Type | Description |
|-------|------|-------------|
| name | String | Display name |
| age | int | Age in years |
| gender | String | Gender identifier |
| weightKg | double | Weight in kilograms |
| heightCm | double | Height in centimetres |
| allergies | List\<String\> | Known allergies |
| conditions | List\<String\> | Pre-existing conditions |
| ethnicity | String? | Optional ethnicity |
| activityLevel | String | low / moderate / high |
| sleepWindow | String? | Typical sleep schedule |
| mealTimings | List\<String\>? | Preferred meal times |
| stressLevel | String? | Self-reported stress |
| healthGoal | String? | e.g., lose weight, maintain |
| targetWeightKg | double? | Target body weight |
| bmi | double? | Stored BMI (controlled denormalisation) |
| email | String? | User email |
| isSynced | bool | Firestore sync flag |

**BMI derivation rule:** `computedBmi = weightKg / (heightCm / 100)²`

**BMI categories:** Underweight (<18.5), Normal (18.5–24.9), Overweight (25–29.9), Obese (≥30)

---

## A.3 Medication (`medications_{uid}` / `users/{uid}/medications/{id}`)

| Field | Type | Description |
|-------|------|-------------|
| id | String | Unique ID (prefix `MED_`) |
| name | String | Medication name |
| dosage | String | e.g., "500mg" |
| time | String | Reminder time "HH:mm" |
| medicineId | String? | Link to catalog entry |
| instructions | String? | Additional instructions |
| startDate | DateTime? | Regimen start |
| durationDays | int? | Planned duration |
| isScheduled | bool | Reminder active flag |
| isSynced | bool | Sync flag |

---

## A.4 Food Log (`food_logs_{uid}` / `users/{uid}/food_logs/{id}`)

| Field | Type | Description |
|-------|------|-------------|
| id | String | Unique ID (prefix `NUT_`) |
| mealName | String | Food/meal description |
| timestamp | DateTime | Log time |
| mealType | String | Breakfast/Lunch/Dinner/Snack |
| calories | int? | Energy intake |
| protein | int? | Grams |
| carbs | int? | Grams |
| fat | int? | Grams |
| quantity | double | Serving multiplier |
| isCompleted | bool | Checklist flag |
| isSynced | bool | Sync flag |

---

## A.5 Workout Log (`workout_logs_{uid}` / `users/{uid}/workout_logs/{id}`)

| Field | Type | Description |
|-------|------|-------------|
| id | String | Unique ID |
| exerciseName | String | Activity name |
| durationMinutes | int | Duration |
| caloriesBurned | int | Estimated burn |
| timestamp | DateTime | Log time |
| sets | int? | Strength sets |
| reps | int? | Repetitions |
| weight | double? | Load in kg |
| isSynced | bool | Sync flag |

---

## A.6 Prescription Record (`prescription_records_{uid}` / `users/{uid}/prescription_records/{id}`)

| Field | Type | Description |
|-------|------|-------------|
| id | String | Unique ID |
| title | String | Record title |
| summary | String | AI-generated summary |
| recordType | String | Default: "prescription" |
| ocrText | String | Raw extracted text |
| extractedFields | Map | Structured OCR output |
| createdAt | DateTime | Creation timestamp |
| isSynced | bool | Sync flag |

---

## A.7 Cached Insights (`insights_cache_{uid}` — local only)

| Field | Type | Description |
|-------|------|-------------|
| chatResponse | String | AI narrative summary |
| hasSuggestion | bool | Structured suggestion present |
| suggestionCategory | String | none/healthSuggestion/mealPlan/exercisePlan |
| suggestionTitle | String? | Plan title |
| suggestionDescription | String? | Plan description |
| suggestionItems | List\<String\> | Plan items or warnings |
| suggestionMetrics | Map\<String,String\> | Includes interaction_N_* keys |
| logFingerprint | String | SHA-256 of log state |
| cachedAt | DateTime | Cache timestamp |
| dietDrugInteractions | List\<DietDrugInteraction\> | Parsed interactions |

### DietDrugInteraction (embedded)

| Field | Type | Description |
|-------|------|-------------|
| medication | String | Drug name |
| foodOrActivity | String | Conflicting item |
| severity | String | high/moderate/low |
| advice | String | User guidance text |

---

## A.8 Device-Wide Boxes (not UID-scoped)

| Box Name | Content |
|----------|---------|
| `settings` | Theme mode, notification preferences |
| `exercises` | Global exercise catalog (MET values) |
| `medicines_reference` | Seeded medicine catalog from JSON |

---

## A.9 Genkit Context Field Aliases

Fields extracted per Firestore collection for AI context (`FIELD_ALIASES` in `index.ts`):

| Collection | Extracted Fields |
|------------|-----------------|
| profile | name, age, gender, weightKg, heightCm, allergies, conditions, activityLevel, healthGoal, targetWeightKg, bmi, email |
| food_logs | mealName, mealType, calories, protein, carbs, fat, quantity |
| workout_logs | exerciseName, durationMinutes, caloriesBurned, sets, reps, weight |
| medications | name, dosage, time, medicineId, instructions, startDate |
| water_intake_logs | amount |
| activity_logs | activityName, durationMinutes, caloriesBurned |
| exercise_logs | exerciseId, durationMinutes, calories |
| prescription_records | title, summary, recordType, ocrText, extractedFields |

**Context limits:** Top 12 scored records; maximum 6000 characters total context string.

---

## A.11 Firestore Document Example (Food Log)

Illustrative document at path `users/{uid}/food_logs/NUT_a1b2c3d4`:

```json
{
  "id": "NUT_a1b2c3d4",
  "mealName": "Grilled chicken salad",
  "timestamp": "2026-06-16T08:30:00.000",
  "mealType": "Breakfast",
  "calories": 420,
  "protein": 35,
  "carbs": 28,
  "fat": 18,
  "quantity": 1.0,
  "isCompleted": false,
  "isSynced": true
}
```

Documents are written via `set()` with client-generated IDs ensuring idempotent synchronisation. Genkit reads identical field names through `FIELD_ALIASES.food_logs`.

---

## A.12 Genkit Callable Request and Response Example

**Client request payload (HTTPS callable):**

```json
{
  "query": "Generate my daily health summary from recent logs.",
  "clientCurrentTime": "2026-06-16T14:00:00.000",
  "clientTimeZone": "PKT",
  "forceRefresh": true
}
```

**Response excerpt (structured JSON):**

```json
{
  "chatResponse": "Today you logged 420 kcal at breakfast and completed a 30-minute walk...",
  "hasSuggestion": true,
  "suggestionCategory": "healthSuggestion",
  "suggestionData": {
    "title": "Diet–Medication Review",
    "description": "Potential interaction detected",
    "items": ["Avoid grapefruit with morning statin"],
    "metrics": {
      "interaction_0_med": "Atorvastatin",
      "interaction_0_food": "Grapefruit",
      "interaction_0_severity": "high",
      "interaction_0_advice": "Grapefruit inhibits CYP3A4 metabolism..."
    }
  }
}
```

Flutter parses `metrics` into `DietDrugInteraction` Hive-embedded objects for Insights UI rendering.

---

## A.13 SyncService Trigger Matrix

| Event | Handler | Result |
|-------|---------|--------|
| User sign-in | `authStateChanges` listener | `syncNow()` if Hive active |
| Every 5 minutes | `Timer.periodic` | Background push sync |
| Network restored | `connectivity_plus` stream | Immediate sync attempt |
| Insights refresh | `InsightsService.loadInsights` | Explicit pre-sync |
| Logout | Settings screen | Pre-sync before Hive deactivation |

---

## A.10 HealthAssistantResponse (Cloud Function Output)

| Field | Type | Description |
|-------|------|-------------|
| chatResponse | string | Natural language reply |
| hasSuggestion | boolean | Plan or alert present |
| suggestionCategory | enum | none, healthSuggestion, mealPlan, exercisePlan |
| suggestionData | object? | title, description, items[], metrics{} |

**Interaction metric keys (client convention):**

- `interaction_{0-4}_med`
- `interaction_{0-4}_food`
- `interaction_{0-4}_severity`
- `interaction_{0-4}_advice`
