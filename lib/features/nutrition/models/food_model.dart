import 'package:hive/hive.dart';

part 'food_model.g.dart';

@HiveType(typeId: 2)
class FoodLog extends HiveObject {
  @HiveField(0)
  final String mealName; // e.g., "Oatmeal & Banana"

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String mealType; // "Breakfast", "Lunch", "Dinner", "Snack"

  @HiveField(3)
  final int? calories; // Optional calorie count

  @HiveField(4)
  final int? protein;

  @HiveField(5)
  final int? carbs;

  @HiveField(6)
  final int? fat;

  @HiveField(7)
  final bool isCompleted; // For checklist functionality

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
