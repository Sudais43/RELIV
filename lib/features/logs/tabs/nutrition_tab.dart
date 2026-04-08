import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../nutrition/models/food_model.dart';
import '../../nutrition/models/meal_plan_model.dart';
import '../widgets/add_meal_sheet.dart';
import '../widgets/macro_summary_card.dart';
import '../widgets/water_intake_widget.dart';
import '../widgets/meal_plan_card.dart';
import '../screens/meal_plan_details_screen.dart';

class NutritionTab extends StatefulWidget {
  const NutritionTab({super.key});

  @override
  State<NutritionTab> createState() => _NutritionTabState();
}

class _NutritionTabState extends State<NutritionTab> {
  int _selectedIndex = 0; // 0 = Today, 1 = Meal Plans
  bool _isLoading = true;

  final List<MealPlan> _defaultPlans = [
    MealPlan(
      id: 'default_1',
      title: 'Heart Healthy',
      description: 'Low sodium, rich in vegetables and whole grains',
      tag: 'Cardio',
      calories: '1800-2000',
      mealsCount: 3,
      iconCode: Icons.favorite.codePoint,
      colorValue: Colors.red.toARGB32(),
      sampleMeals: ['Daal Chawal', 'Bhindi Masala', 'Fish Curry', 'Fruit Chat'],
    ),
    MealPlan(
      id: 'default_2',
      title: 'Keto Friendly',
      description: 'High fat, low carb diet for ketosis',
      tag: 'Weight Loss',
      calories: '1500-1800',
      mealsCount: 4,
      iconCode: Icons.local_fire_department.codePoint,
      colorValue: Colors.orange.toARGB32(),
      sampleMeals: [
        'Chicken Karahi (No Naan)',
        'Seekh Kebab',
        'Palak Paneer',
        'Salad',
      ],
    ),
    MealPlan(
      id: 'default_3',
      title: 'High Protein',
      description: 'Muscle building focus with lean meats',
      tag: 'Muscle',
      calories: '2200-2500',
      mealsCount: 5,
      iconCode: Icons.fitness_center.codePoint,
      colorValue: Colors.blue.toARGB32(),
      sampleMeals: [
        'Chicken Biryani',
        'Haleem',
        'Chapli Kebab',
        'Mutton Korma',
      ],
    ),
    MealPlan(
      id: 'default_4',
      title: 'Mediterranean',
      description: 'Balanced diet with healthy fats and fish',
      tag: 'Balanced',
      calories: '2000',
      mealsCount: 3,
      iconCode: Icons.restaurant.codePoint,
      colorValue: Colors.green.toARGB32(),
      sampleMeals: ['Fish Curry', 'Salad', 'Raita', 'Dates'],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initBoxes();
  }

  Future<void> _initBoxes() async {
    if (!Hive.isBoxOpen('meal_plans'))
      await Hive.openBox<MealPlan>('meal_plans');
    if (!Hive.isBoxOpen('food_logs')) await Hive.openBox<FoodLog>('food_logs');
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showAddMealSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddMealSheet(),
    );
  }

  void _showAddMealPlanDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final tagController = TextEditingController();
    final caloriesController = TextEditingController();
    final mealsCountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        final palette = AppTheme.colors(context);
        return AlertDialog(
          backgroundColor: palette.surface,
          title: Text(
            'Create Meal Plan',
            style: TextStyle(color: palette.textPrimary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Plan Title',
                    labelStyle: TextStyle(color: palette.textSecondary),
                  ),
                  style: TextStyle(color: palette.textPrimary),
                ),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(color: palette.textSecondary),
                  ),
                  style: TextStyle(color: palette.textPrimary),
                ),
                TextField(
                  controller: tagController,
                  decoration: InputDecoration(
                    labelText: 'Tag (e.g., Weight Loss)',
                    labelStyle: TextStyle(color: palette.textSecondary),
                  ),
                  style: TextStyle(color: palette.textPrimary),
                ),
                TextField(
                  controller: caloriesController,
                  decoration: InputDecoration(
                    labelText: 'Calories (e.g., 1800-2000)',
                    labelStyle: TextStyle(color: palette.textSecondary),
                  ),
                  style: TextStyle(color: palette.textPrimary),
                ),
                TextField(
                  controller: mealsCountController,
                  decoration: InputDecoration(
                    labelText: 'Meals per day',
                    labelStyle: TextStyle(color: palette.textSecondary),
                  ),
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: palette.textPrimary),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  final newPlan = MealPlan(
                    id: const Uuid().v4(),
                    title: titleController.text,
                    description: descController.text,
                    tag: tagController.text,
                    calories: caloriesController.text,
                    mealsCount: int.tryParse(mealsCountController.text) ?? 3,
                    iconCode: Icons.restaurant_menu.codePoint,
                    colorValue: Colors.blue.toARGB32(),
                  );

                  Hive.box<MealPlan>('meal_plans').add(newPlan);
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: CustomScrollView(
        slivers: [
          // 1. Header Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nutrition & Meals',
                            style: AppTheme.header(context: context).copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Track your daily nutrition',
                            style: AppTheme.body(
                              context: context,
                            ).copyWith(color: palette.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Toggle Switch
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: palette.textTertiary.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildToggleButton(
                            context,
                            label: 'Today',
                            isSelected: _selectedIndex == 0,
                            onTap: () => setState(() => _selectedIndex = 0),
                          ),
                        ),
                        Expanded(
                          child: _buildToggleButton(
                            context,
                            label: 'Meal Plans',
                            isSelected: _selectedIndex == 1,
                            onTap: () => setState(() => _selectedIndex = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Content
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              ),
            )
          else if (_selectedIndex == 0)
            _buildTodayView(context, palette)
          else
            _buildMealPlansView(context, palette),
        ],
      ),
    );
  }

  Widget _buildToggleButton(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final palette = AppTheme.colors(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? palette.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : palette.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTodayView(BuildContext context, dynamic palette) {
    return SliverToBoxAdapter(
      child: ValueListenableBuilder(
        valueListenable: Hive.box<FoodLog>('food_logs').listenable(),
        builder: (context, Box<FoodLog> box, _) {
          // Filter for today
          final today = DateTime.now();
          final meals = box.values
              .where(
                (log) =>
                    log.timestamp.year == today.year &&
                    log.timestamp.month == today.month &&
                    log.timestamp.day == today.day,
              )
              .toList();

          // Calculate totals
          int totalCalories = 0;
          int totalProtein = 0;
          int totalCarbs = 0;
          int totalFat = 0;

          for (var meal in meals) {
            totalCalories += meal.calories ?? 0;
            totalProtein += meal.protein ?? 0;
            totalCarbs += meal.carbs ?? 0;
            totalFat += meal.fat ?? 0;
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // Macro Summary Card
                    MacroSummaryCard(
                      consumedCalories: totalCalories,
                      goalCalories: 2000, // TODO: Get from user settings
                      protein: totalProtein,
                      carbs: totalCarbs,
                      fat: totalFat,
                    ),

                    const SizedBox(height: 16),

                    // Water Intake Widget
                    const WaterIntakeWidget(),

                    const SizedBox(height: 24),

                    // Today's Meals Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Today\'s Meals',
                          style: AppTheme.header(
                            context: context,
                          ).copyWith(fontSize: 18),
                        ),
                        InkWell(
                          onTap: _showAddMealSheet,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: palette.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add,
                              color: palette.surface,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),

              // Meals List
              if (meals.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            size: 48,
                            color: palette.textTertiary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No meals logged today',
                            style: TextStyle(color: palette.textSecondary),
                          ),
                          TextButton(
                            onPressed: _showAddMealSheet,
                            child: const Text('Log your first meal'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...meals.map(
                  (meal) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: _buildMealCard(
                      context,
                      meal: meal,
                      label: meal.mealType,
                      time: DateFormat('h:mm a').format(meal.timestamp),
                      name: meal.mealName,
                      calories: meal.calories ?? 0,
                      protein: meal.protein ?? 0,
                      carbs: meal.carbs ?? 0,
                      fat: meal.fat ?? 0,
                      palette: palette,
                    ),
                  ),
                ),

              // Daily Tip
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.success, // Green
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: palette.surface.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.lightbulb_outline,
                          color: palette.surface,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Tip',
                              style: TextStyle(
                                color: palette.surface,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add more colorful vegetables to your meals for essential vitamins.',
                              style: TextStyle(
                                color: palette.surface.withValues(alpha: 0.9),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 80), // Bottom padding
            ],
          );
        },
      ),
    );
  }

  Widget _buildMealCard(
    BuildContext context, {
    required FoodLog meal,
    required String label,
    required String time,
    required String name,
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
    required dynamic palette,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: palette.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: palette.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(time, style: AppTheme.caption(context: context)),
                ],
              ),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$calories',
                        style: TextStyle(
                          color: palette.foodColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'kcal',
                        style: AppTheme.caption(
                          context: context,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert,
                      color: palette.textSecondary,
                      size: 20,
                    ),
                    color: palette.surface,
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editMeal(meal);
                      } else if (value == 'delete') {
                        _deleteMeal(meal);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18, color: palette.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Edit',
                              style: TextStyle(color: palette.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: palette.error),
                            const SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(color: palette.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMealMacro(
                'Protein',
                '${protein}g',
                palette.primary,
                palette,
              ),
              const SizedBox(width: 16),
              _buildMealMacro('Carbs', '${carbs}g', palette.success, palette),
              const SizedBox(width: 16),
              _buildMealMacro('Fat', '${fat}g', palette.warning, palette),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMealMacro(
    String label,
    String value,
    Color color,
    dynamic palette,
  ) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(color: palette.textSecondary, fontSize: 12),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMealPlansView(BuildContext context, dynamic palette) {
    return SliverToBoxAdapter(
      child: ValueListenableBuilder(
        valueListenable: Hive.box<MealPlan>('meal_plans').listenable(),
        builder: (context, Box<MealPlan> box, _) {
          final customPlans = box.values.toList();
          final allPlans = [..._defaultPlans, ...customPlans];

          return Column(
            children: [
              for (var plan in allPlans)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: MealPlanCard(
                    title: plan.title,
                    description: plan.description,
                    tag: plan.tag,
                    calories: plan.calories,
                    meals: plan.mealsCount,
                    icon: plan.icon,
                    color: plan.color,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MealPlanDetailsScreen(
                            title: plan.title,
                            description: plan.description,
                            tag: plan.tag,
                            calories: plan.calories,
                            meals: plan.mealsCount,
                            icon: plan.icon,
                            color: plan.color,
                            sampleMeals: plan.sampleMeals,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              // Custom Plan CTA
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        palette.primary,
                        palette.primary.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need a Custom Plan?',
                        style: TextStyle(
                          color: palette.surface,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create a personalized meal plan based on your health goals and preferences',
                        style: TextStyle(
                          color: palette.surface.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _showAddMealPlanDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.surface,
                          foregroundColor: palette.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text(
                          'Create Custom Plan',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _editMeal(FoodLog meal) {
    // TODO: Navigate to edit food screen with pre-filled data
    // For now, we'll use the add meal sheet with edit capabilities
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit meal functionality coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _deleteMeal(FoodLog meal) {
    final palette = AppTheme.colors(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        title: Text(
          'Delete Meal',
          style: TextStyle(color: palette.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "${meal.mealName}"?',
          style: TextStyle(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              meal.delete();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('✅ Meal deleted'),
                  backgroundColor: palette.error,
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text('Delete', style: TextStyle(color: palette.error)),
          ),
        ],
      ),
    );
  }
}
