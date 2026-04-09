import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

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

  @HiveField(7, defaultValue: false)
  bool isCompleted; // For checklist functionality

  @HiveField(8, defaultValue: false)
  bool isSynced;

  @HiveField(9)
  String id;

  @HiveField(10, defaultValue: 1.0)
  double quantity;

  FoodLog({
    String? id,
    required this.mealName,
    required this.timestamp,
    required this.mealType,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.isCompleted = false,
    this.isSynced = false,
    this.quantity = 1.0,
  }) : id = id ?? 'NUT_${const Uuid().v4()}';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mealName': mealName,
      'timestamp': timestamp.toIso8601String(),
      'mealType': mealType,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'isCompleted': isCompleted,
      'isSynced': isSynced,
      'quantity': quantity,
    };
  }

  factory FoodLog.fromMap(Map<String, dynamic> map) {
    return FoodLog(
      id: map['id'],
      mealName: map['mealName'],
      timestamp: DateTime.parse(map['timestamp']),
      mealType: map['mealType'],
      calories: map['calories'],
      protein: map['protein'],
      carbs: map['carbs'],
      fat: map['fat'],
      isCompleted: map['isCompleted'] ?? false,
      isSynced: map['isSynced'] ?? false,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
