# 📊 Offline Data Synchronization & Normalization

## Overview
All screens and features in the app now use **consistent Hive boxes** for offline data storage and retrieval. This ensures data integrity across the app and enables seamless normalization for LLM consumption.

## ✅ Standardized Data Sources

### 1. **Medication Data**
- **Box Name**: `medications`
- **Type**: `Medication`
- **Fields**: name, dosage, time, medicineId, instructions

### 2. **Nutrition Data**
- **Box Name**: `food_logs`
- **Type**: `FoodLog`
- **Fields**: timestamp, mealType, foodName, calories, protein, carbs, fat

### 3. **Exercise Data**
- **Box Name**: `workout_logs`
- **Type**: `WorkoutLog`
- **Fields**: timestamp, exerciseName, durationMinutes, caloriesBurned, sets, reps, weight

## 🔄 Synchronized Screens

### Dashboard Screen (`dashboard_screen.dart`)
✅ Uses `ValueListenableBuilder` for:
- `medications` - shows scheduled meds count
- `food_logs` - tracks daily meals (1 meal = 100% progress)
- `workout_logs` - tracks daily exercises

**Progress Indicators**:
- Medicine: 100% if any medications scheduled
- Meals: 100% if 1+ meal logged (supports intermittent fasting)
- Exercise: 100% if 1+ workout logged

**Daily Streaks Card**:
- Real-time count of meds, meals, exercises
- Auto-updates when any log is added

### Analytics Screen (`analytics/screens/analytics_screen.dart`)
✅ Uses `ValueListenableBuilder` for:
- `medications` - med adherence tracking
- `food_logs` - calorie intake analysis
- `workout_logs` - calorie burn analysis

**Features**:
- Resonance Orb: Visual health status (diet, exercise, meds)
- Fuel vs. Burn Chart: Daily calorie balance
- Health Score: Calculated from progress data

### Home Analytics Screen (`home/screens/analytics_screen.dart`)
✅ Uses `ValueListenableBuilder` for:
- `food_logs` - weekly calorie trends
- `workout_logs` - weekly activity trends

**Features**:
- Weekly bar charts (intake vs burn)
- Macro estimates (carbs, protein, fats)
- 7-day trend analysis

### Progress Screen (`progress_screen.dart`)
✅ Uses `ValueListenableBuilder` for:
- `food_logs` - weekly calorie charts
- `workout_logs` - weekly activity minutes

**Features**:
- Weekly calorie visualization
- Activity minutes tracking
- Total stats summaries

### Workout Screen (`active_workout_screen.dart`)
✅ Logs completed exercises to `workout_logs`
- Each exercise from plan logged individually
- Includes sets, reps, duration, calories
- Prevents duplicate logging per session

### Settings Screen (`settings_screen.dart`)
✅ Clears all data boxes:
- `medications`
- `food_logs`
- `workout_logs`

## 🤖 LLM Data Normalization

### Health Data Service (`health_data_service.dart`)

A centralized singleton service that:

#### **Data Access Methods**
```dart
- getAllMedications()
- getFoodLogsForDate(DateTime)
- getWorkoutLogsForDate(DateTime)
- getFoodLogsForRange(DateTime, DateTime)
- getWorkoutLogsForRange(DateTime, DateTime)
- getTodayStats()
- getWeeklySummary()
```

#### **LLM Normalization**
```dart
normalizeHealthDataForLLM({startDate, endDate})
```

Returns structured JSON:
```json
{
  "timestamp": "ISO8601",
  "date_range": { "start": "...", "end": "..." },
  "medications": [
    { "name": "...", "dosage": "...", "time": "...", "instructions": "..." }
  ],
  "nutrition": {
    "total_meals": 0,
    "total_calories": 0,
    "logs": [
      {
        "timestamp": "ISO8601",
        "meal_type": "Breakfast",
        "food_name": "...",
        "calories": 0,
        "protein": 0,
        "carbs": 0,
        "fat": 0
      }
    ]
  },
  "workouts": {
    "total_exercises": 0,
    "total_minutes": 0,
    "total_calories_burned": 0,
    "logs": [
      {
        "timestamp": "ISO8601",
        "exercise_name": "...",
        "duration_minutes": 0,
        "calories_burned": 0,
        "sets": 0,
        "reps": 0,
        "weight": 0
      }
    ]
  },
  "summary": {
    "medication_count": 0,
    "meals_logged": 0,
    "workouts_completed": 0,
    "average_daily_calories": 0,
    "average_daily_workout_minutes": 0
  }
}
```

## 📱 Real-Time Updates

All screens use `ValueListenableBuilder` to listen to Hive box changes:
- ✅ **Automatic UI updates** when data is added/removed
- ✅ **No manual refresh** needed
- ✅ **Consistent data** across all screens
- ✅ **Offline-first** architecture

## 🔑 Key Benefits

1. **Data Consistency**: All screens read from the same Hive boxes
2. **Real-Time Sync**: UI updates automatically when data changes
3. **LLM Ready**: Normalized JSON format for AI consumption
4. **Type Safety**: Strongly typed models with Hive adapters
5. **Offline First**: All data persists locally with Hive
6. **Performance**: ValueListenableBuilder only rebuilds when data changes

## 📋 Usage Example

```dart
// Get normalized data for LLM
final healthService = HealthDataService();
final normalizedData = healthService.normalizeHealthDataForLLM(
  startDate: DateTime.now().subtract(Duration(days: 30)),
  endDate: DateTime.now(),
);

// Send to LLM for analysis
// await sendToLLM(normalizedData);

// Get today's stats
final todayStats = healthService.getTodayStats();
print('Meals: ${todayStats.mealsLogged}');
print('Exercises: ${todayStats.exercisesCompleted}');
print('Net Calories: ${todayStats.netCalories}');
```

## 🎯 Next Steps for LLM Integration

1. Create API endpoint for LLM service
2. Send normalized data at regular intervals
3. Receive personalized insights from LLM
4. Display insights in dashboard/analytics
5. Cache LLM responses for offline viewing

## ✨ Summary

All medication logs, nutrition logs, exercise logs, and analytics screens are now fully synchronized using consistent Hive boxes. The `HealthDataService` provides a centralized API for data access and normalization, making it ready for LLM integration.
