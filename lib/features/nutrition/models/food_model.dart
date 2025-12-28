import 'package:hive/hive.dart';

part 'food_model.g.dart';

@HiveType(typeId: 2)
class FoodLog extends HiveObject {
  @HiveField(0)
  String mealName; // e.g., "Oatmeal & Banana"

  @HiveField(1)
  DateTime timestamp;

  @HiveField(2)
  String mealType; // "Breakfast", "Lunch", "Dinner", "Snack"

  @HiveField(3)
  int? calories; // Optional calorie count

  @HiveField(4)
  int? protein;

  @HiveField(5)
  int? carbs;

  @HiveField(6)
  int? fat;

  @HiveField(7)
  bool isCompleted; // For checklist functionality

  FoodLog({
    required this.mealName,
    required this.timestamp,
    required this.mealType,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.isCompleted = false,
  });
}
