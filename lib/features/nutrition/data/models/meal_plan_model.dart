import 'package:material_ui/material_ui.dart';
import 'package:hive/hive.dart';
import '../../../../core/shared/constants/app_icons.dart';

part 'meal_plan_model.g.dart';

@HiveType(typeId: 7)
class MealPlan extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String tag;

  @HiveField(4)
  final String calories;

  @HiveField(5)
  final int mealsCount;

  @HiveField(6)
  final String iconKey;

  @HiveField(7)
  final int colorValue; // Store Color.value

  @HiveField(8)
  final List<String>? sampleMeals;

  MealPlan({
    required this.id,
    required this.title,
    required this.description,
    required this.tag,
    required this.calories,
    required this.mealsCount,
    required this.iconKey,
    required this.colorValue,
    this.sampleMeals,
  });

  IconData get icon => AppIcons.mealPlanIcon(iconKey);
  Color get color => Color(colorValue);
}
