import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../nutrition/models/food_model.dart';

class AddMealSheet extends StatefulWidget {
  const AddMealSheet({super.key});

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

  final List<String> _mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];
  List<dynamic> _allMeals = [];
  List<dynamic> _filteredMeals = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadMealsData();
  }

  Future<void> _loadMealsData() async {
    try {
      final String response = await rootBundle.loadString('lib/sample_data/meals.json');
      final data = json.decode(response);
      setState(() {
        _allMeals = data;
      });
    } catch (e) {
      debugPrint('Error loading meals.json: $e');
    }
  }

  void _filterMeals(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredMeals = [];
        _isSearching = false;
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _filteredMeals = _allMeals.where((meal) {
        final name = meal['name'].toString().toLowerCase();
        return name.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _selectMeal(dynamic meal) {
    _nameController.text = meal['name'];
    _caloriesController.text = meal['calories_kcal'].toString();
    _proteinController.text = meal['protein_g'].toString();
    _carbsController.text = meal['carbs_g'].toString();
    _fatController.text = meal['fat_g'].toString();
    
    setState(() {
      _isSearching = false;
      _filteredMeals = [];
    });
    FocusScope.of(context).unfocus(); // Hide keyboard
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  Future<void> _saveMeal() async {
    if (_formKey.currentState!.validate()) {
      final newMeal = FoodLog(
        mealName: _nameController.text,
        timestamp: DateTime.now(),
        mealType: _mealType,
        calories: int.tryParse(_caloriesController.text),
        protein: int.tryParse(_proteinController.text),
        carbs: int.tryParse(_carbsController.text),
        fat: int.tryParse(_fatController.text),
      );

      final box = Hive.box<FoodLog>('food_logs');
      await box.add(newMeal);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Meal logged successfully!'),
            backgroundColor: Colors.green,
          ),
        );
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
              style: TextStyle(
                fontSize: 14,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Meal Name Input with Search
            TextFormField(
              controller: _nameController,
              onChanged: _filterMeals,
              decoration: InputDecoration(
                labelText: 'Meal Name',
                hintText: 'e.g., Oatmeal & Banana',
                prefixIcon: Icon(Icons.restaurant_menu, color: palette.textTertiary),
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
              validator: (value) =>
                  value == null || value.isEmpty ? 'Please enter a meal name' : null,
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
                  separatorBuilder: (context, index) => Divider(height: 1, color: palette.border),
                  itemBuilder: (context, index) {
                    final meal = _filteredMeals[index];
                    return ListTile(
                      title: Text(meal['name'], style: TextStyle(color: palette.textPrimary)),
                      subtitle: Text(
                        '${meal['calories_kcal']} kcal • ${meal['serving_size_grams']}g',
                        style: TextStyle(color: palette.textSecondary, fontSize: 12),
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
                border: Border.all(color: palette.textTertiary.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _mealType,
                  isExpanded: true,
                  icon: Icon(Icons.keyboard_arrow_down, color: palette.textPrimary),
                  dropdownColor: palette.surface,
                  items: _mealTypes.map((String type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(type, style: TextStyle(color: palette.textPrimary)),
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

            // Meal Name
            Text('Meal Name', style: AppTheme.caption(context: context)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              style: TextStyle(color: palette.textPrimary),
              decoration: InputDecoration(
                hintText: 'e.g., Greek Yogurt',
                hintStyle: TextStyle(color: palette.textTertiary.withValues(alpha: 0.5)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: palette.textTertiary.withValues(alpha: 0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: palette.textTertiary.withValues(alpha: 0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: palette.primary),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a meal name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Calories & Macros Row 1
            Row(
              children: [
                Expanded(
                  child: _buildNumberInput(context, 'Calories', _caloriesController, 'kcal'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildNumberInput(context, 'Protein (g)', _proteinController, 'g'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Macros Row 2
            Row(
              children: [
                Expanded(
                  child: _buildNumberInput(context, 'Carbs (g)', _carbsController, 'g'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildNumberInput(context, 'Fat (g)', _fatController, 'g'),
                ),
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
                      side: BorderSide(color: palette.textTertiary.withValues(alpha: 0.3)),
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
                    child: const Text('Add Meal', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberInput(BuildContext context, String label, TextEditingController controller, String suffix) {
    final palette = AppTheme.colors(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.caption(context: context)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: palette.textPrimary),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: TextStyle(color: palette.textTertiary.withValues(alpha: 0.5)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.textTertiary.withValues(alpha: 0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.textTertiary.withValues(alpha: 0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.primary),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
