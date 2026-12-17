import 'package:material_ui/material_ui.dart';

/// Centralized icon registry for compile-time tree-shakeable Material icons.
///
/// Keep icon selection in string-key form and resolve to constant Icons.*
/// values here so release builds can tree-shake unused glyphs.
class AppIcons {
  AppIcons._();

  static const Map<String, IconData> mealPlanIcons = {
    'heart': Icons.favorite,
    'fire': Icons.local_fire_department,
    'fitness': Icons.fitness_center,
    'restaurant': Icons.restaurant,
  };

  static const Map<String, IconData> mealTypeIcons = {
    'Breakfast': Icons.wb_sunny,
    'Lunch': Icons.lunch_dining,
    'Dinner': Icons.dinner_dining,
    'Snack': Icons.cookie,
  };

  static final Map<int, String> _legacyMealPlanIconKeys = {
    Icons.favorite.codePoint: 'heart',
    Icons.local_fire_department.codePoint: 'fire',
    Icons.fitness_center.codePoint: 'fitness',
    Icons.restaurant.codePoint: 'restaurant',
  };

  static IconData mealPlanIcon(String? key) {
    return mealPlanIcons[key] ?? Icons.restaurant;
  }

  static IconData mealTypeIcon(String? key) {
    return mealTypeIcons[key] ?? Icons.restaurant;
  }

  static String mealPlanKeyFromLegacy(dynamic value) {
    if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    if (value is int) {
      return _legacyMealPlanIconKeys[value] ?? 'restaurant';
    }
    return 'restaurant';
  }
}
