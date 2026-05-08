import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/services/data_reference_service.dart';
import '../models/food_model.dart';
import '../../logs/provider/nutrition_provider.dart';

class AddFoodScreen extends StatefulWidget {
  final FoodLog? foodLog;
  const AddFoodScreen({super.key, this.foodLog});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  String _mealName = '';
  int? _selectedCalories;
  int? _selectedProtein;
  int? _selectedCarbs;
  int? _selectedFat;
  String _selectedType = "Breakfast";
  final List<String> _types = ["Breakfast", "Lunch", "Dinner", "Snack"];

  @override
  void initState() {
    super.initState();
    if (widget.foodLog != null) {
      _mealName = widget.foodLog!.mealName;
      _selectedCalories = widget.foodLog!.calories;
      _selectedProtein = widget.foodLog!.protein;
      _selectedCarbs = widget.foodLog!.carbs;
      _selectedFat = widget.foodLog!.fat;
      _selectedType = widget.foodLog!.mealType;
    }
  }

  void _onFoodSelected(Map<String, dynamic> food) {
    setState(() {
      _mealName = food['name'] as String;
      _selectedCalories = food['calories'] as int;
      _selectedProtein = food['protein'] as int?;
      _selectedCarbs = food['carbs'] as int?;
      _selectedFat = food['fat'] as int?;
    });
  }

  void _save() async {
    if (_mealName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter meal name"),
          backgroundColor: AppTheme.colors(context).error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (widget.foodLog != null) {
      widget.foodLog!.mealName = _mealName;
      widget.foodLog!.mealType = _selectedType;
      widget.foodLog!.calories = _selectedCalories;
      widget.foodLog!.protein = _selectedProtein;
      widget.foodLog!.carbs = _selectedCarbs;
      widget.foodLog!.fat = _selectedFat;
      await widget.foodLog!.save();
    } else {
      final log = FoodLog(
        mealName: _mealName,
        mealType: _selectedType,
        timestamp: DateTime.now(),
        calories: _selectedCalories,
        protein: _selectedProtein,
        carbs: _selectedCarbs,
        fat: _selectedFat,
      );
      await context.read<NutritionProvider>().addFoodLog(log);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.foodLog != null
                ? '✅ Meal updated successfully!'
                : (_selectedCalories != null
                    ? '✅ Meal logged: $_selectedCalories kcal (P: ${_selectedProtein ?? 0}g, C: ${_selectedCarbs ?? 0}g, F: ${_selectedFat ?? 0}g)'
                    : '✅ Meal logged successfully!'),
          ),
          backgroundColor: AppTheme.colors(context).success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Log Meal"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "What did you eat?",
                    style: AppTheme.subHeader().copyWith(
                      fontSize: 20,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Search from Pakistani foods or enter custom",
                    style: AppTheme.body().copyWith(
                      color: palette.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Autocomplete Search
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 100),
              child: Autocomplete<Map<String, dynamic>>(
                initialValue: TextEditingValue(text: _mealName),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return const Iterable<Map<String, dynamic>>.empty();
                  }
                  return DataReferenceService.searchFoods(textEditingValue.text);
                },
                displayStringForOption: (Map<String, dynamic> option) =>
                    option['name'] as String,
                onSelected: _onFoodSelected,
                fieldViewBuilder: (
                  BuildContext context,
                  TextEditingController fieldController,
                  FocusNode focusNode,
                  VoidCallback onFieldSubmitted,
                ) {
                  return GlassCard(
                    child: TextField(
                      controller: fieldController,
                      focusNode: focusNode,
                      autofocus: true,
                      onChanged: (value) {
                        _mealName = value;
                      },
                      decoration: InputDecoration(
                        hintText: "e.g., Chicken Biryani, Chai, Roti...",
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search,
                          color: palette.primary,
                        ),
                        suffixIcon: _selectedCalories != null
                            ? Padding(
                                padding: const EdgeInsets.all(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.colors(context).success.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$_selectedCalories kcal',
                                    style: TextStyle(
                                      color: AppTheme.colors(context).success,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      style: AppTheme.body().copyWith(
                        fontSize: 16,
                        color: palette.textPrimary,
                      ),
                    ),
                  );
                },
                optionsViewBuilder: (
                  BuildContext context,
                  AutocompleteOnSelected<Map<String, dynamic>> onSelected,
                  Iterable<Map<String, dynamic>> options,
                ) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: MediaQuery.of(context).size.width - 48,
                        constraints: const BoxConstraints(maxHeight: 300),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shrinkWrap: true,
                          itemCount: options.length,
                          itemBuilder: (BuildContext context, int index) {
                            final food = options.elementAt(index);
                            return InkWell(
                              onTap: () => onSelected(food),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: palette.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.restaurant,
                                        color: palette.primary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        food['name'] as String,
                                        style: AppTheme.body().copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.colors(context).success.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${food['calories']} kcal • P ${food['protein'] ?? 0}g • C ${food['carbs'] ?? 0}g • F ${food['fat'] ?? 0}g',
                                        style: TextStyle(
                                          color: AppTheme.colors(context).success,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 32),

            // Meal Type Selection
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Meal Type",
                    style: AppTheme.subHeader().copyWith(
                      fontSize: 18,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _types.map((type) {
                      final isSelected = _selectedType == type;
                      IconData icon;
                      switch (type) {
                        case 'Breakfast':
                          icon = Icons.wb_sunny;
                          break;
                        case 'Lunch':
                          icon = Icons.lunch_dining;
                          break;
                        case 'Dinner':
                          icon = Icons.dinner_dining;
                          break;
                        case 'Snack':
                          icon = Icons.cookie;
                          break;
                        default:
                          icon = Icons.restaurant;
                      }

                      return ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 18,
                              color: isSelected ? Colors.white : palette.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(type),
                          ],
                        ),
                        selected: isSelected,
                        selectedColor: palette.primary,
                        backgroundColor: palette.surface,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : palette.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        elevation: 2,
                        shadowColor: Colors.black.withValues(alpha: 0.1),
                        onSelected: (bool selected) {
                          if (selected) setState(() => _selectedType = type);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // Save Button
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 300),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Log Meal',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
