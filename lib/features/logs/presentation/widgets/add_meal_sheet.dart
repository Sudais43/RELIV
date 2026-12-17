import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:reliv/core/presentation/widgets/app_alert_box.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../nutrition/data/models/food_model.dart';
import '../provider/nutrition_provider.dart';
import '../../../../core/data/services/data_reference_service.dart';

class AddMealSheet extends StatefulWidget {
  final FoodLog? foodLog;
  const AddMealSheet({super.key, this.foodLog});

  @override
  State<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<AddMealSheet> {
  final _formKey = GlobalKey<FormState>();
  String _mealType = 'Breakfast';
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');

  final List<String> _mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
  List<Map<String, dynamic>> _filteredMeals = [];
  bool _isSearching = false;
  Map<String, dynamic>? _selectedMeal;
  double _baseCalories = 0;
  double _baseProtein = 0;
  double _baseCarbs = 0;
  double _baseFat = 0;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    DataReferenceService.preloadMealData();
  }

  void _filterMeals(String query) {
    _debounceTimer?.cancel();

    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _filteredMeals = [];
        _isSearching = false;
      });
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(() {
        _isSearching = true;
        _filteredMeals = DataReferenceService.searchFoods(trimmed, limit: 20);
      });
    });
  }

  void _selectMeal(Map<String, dynamic> meal) {
    _nameController.text = meal['name'];
    _selectedMeal = meal;
    _baseCalories = (meal['calories'] as num?)?.toDouble() ?? 0;
    _baseProtein = (meal['protein'] as num?)?.toDouble() ?? 0;
    _baseCarbs = (meal['carbs'] as num?)?.toDouble() ?? 0;
    _baseFat = (meal['fat'] as num?)?.toDouble() ?? 0;
    _updateCalculatedNutrition();

    setState(() {
      _isSearching = false;
      _filteredMeals = [];
    });
    FocusScope.of(context).unfocus(); // Hide keyboard
  }

  void _updateCalculatedNutrition() {
    final qty = double.tryParse(_quantityController.text) ?? 1.0;
    if (_selectedMeal != null && _baseCalories > 0) {
      _caloriesController.text = (_baseCalories * qty).round().toString();
      _proteinController.text = (_baseProtein * qty).round().toString();
      _carbsController.text = (_baseCarbs * qty).round().toString();
      _fatController.text = (_baseFat * qty).round().toString();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _saveMeal() async {
    if (_formKey.currentState!.validate()) {
      final calories = int.tryParse(_caloriesController.text);
      final protein = int.tryParse(_proteinController.text);
      final carbs = int.tryParse(_carbsController.text);
      final fat = int.tryParse(_fatController.text);

      final newMeal = FoodLog(
        mealName: _nameController.text,
        timestamp: DateTime.now(),
        mealType: _mealType,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        quantity: double.tryParse(_quantityController.text) ?? 1.0,
      );

      try {
        await context.read<NutritionProvider>().addFoodLog(newMeal);

        if (mounted) {
          Navigator.pop(context);
          // ScaffoldMessenger.of(context).showSnackBar(
          //   SnackBar(
          //     content: Text(
          //       calories != null && protein != null && carbs != null && fat != null
          //           ? 'Meal logged: ${newMeal.mealName} - $calories kcal (P: $protein g, C: $carbs g, F: $fat g)'
          //           : 'Meal logged successfully!',
          //     ),
          //     backgroundColor: Colors.green,
          //   ),
          // );
          if (!mounted) return;
          await AppAlertBox.showSuccessDialog(
            context,
            title: "Meal logged",
            message: "Nice work! ${newMeal.mealName} is Saved to your logs.",
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error logging meal: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.textTertiary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                'Log a Meal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Add your meal to track nutrition',
                style: TextStyle(fontSize: 14, color: palette.textSecondary),
              ),
              const SizedBox(height: 24),

              // Meal Name Input with Search
              TextFormField(
                controller: _nameController,
                onChanged: _filterMeals,
                decoration: InputDecoration(
                  labelText: 'Meal Name',
                  hintText: 'e.g., Oatmeal & Banana',
                  prefixIcon: Icon(
                    Icons.restaurant_menu,
                    color: palette.textTertiary,
                  ),
                  filled: true,
                  fillColor: palette.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: _isSearching
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _nameController.clear();
                            _filterMeals('');
                          },
                        )
                      : null,
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a meal name'
                    : null,
              ),

              // Search Results List
              if (_isSearching && _filteredMeals.isNotEmpty)
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: palette.border),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _filteredMeals.length,
                    separatorBuilder: (context, index) =>
                        Divider(height: 1, color: palette.border),
                    itemBuilder: (context, index) {
                      final meal = _filteredMeals[index];
                      return ListTile(
                        title: Text(
                          meal['name'],
                          style: TextStyle(color: palette.textPrimary),
                        ),
                        subtitle: Text(
                          '${meal['calories']} kcal • P ${meal['protein'] ?? 0}g • C ${meal['carbs'] ?? 0}g • F ${meal['fat'] ?? 0}g',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => _selectMeal(meal),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 16),

              // Meal Type Dropdown
              Text('Meal Type', style: AppTheme.caption(context: context)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: palette.textTertiary.withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _mealType,
                    isExpanded: true,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: palette.textPrimary,
                    ),
                    dropdownColor: palette.surface,
                    items: _mealTypes.map((String type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(
                          type,
                          style: TextStyle(color: palette.textPrimary),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _mealType = newValue!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quantity Input
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildNumberInput(
                      context,
                      'Quantity (Servings)',
                      _quantityController,
                      'x',
                      onChanged: (val) =>
                          setState(() => _updateCalculatedNutrition()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: _buildNumberInput(
                      context,
                      'Total Calories',
                      _caloriesController,
                      'kcal',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Macros Row 1
              Row(
                children: [
                  Expanded(
                    child: _buildNumberInput(
                      context,
                      'Protein (g)',
                      _proteinController,
                      'g',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildNumberInput(
                      context,
                      'Carbs (g)',
                      _carbsController,
                      'g',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Macros Row 2
              Row(
                children: [
                  Expanded(
                    child: _buildNumberInput(
                      context,
                      'Fat (g)',
                      _fatController,
                      'g',
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 32),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.textPrimary,
                        side: BorderSide(
                          color: palette.textTertiary.withValues(alpha: 0.3),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveMeal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Add Meal',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberInput(
    BuildContext context,
    String label,
    TextEditingController controller,
    String suffix, {
    Function(String)? onChanged,
  }) {
    final palette = AppTheme.colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.caption(context: context)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
          style: TextStyle(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: TextStyle(
              color: palette.textTertiary.withValues(alpha: 0.5),
            ),
            suffixText: suffix,
            suffixStyle: TextStyle(color: palette.textTertiary, fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: palette.textTertiary.withValues(alpha: 0.3),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: palette.textTertiary.withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.primary),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
