import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:reliv/features/logs/presentation/provider/nutrition_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../nutrition/data/models/food_model.dart';
import '../../../nutrition/data/models/meal_plan_model.dart';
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

  final List<MealPlan> _defaultPlans = [
    MealPlan(
      id: 'default_1',
      title: 'Heart Healthy',
      description: 'Low sodium, rich in vegetables and whole grains',
      tag: 'Cardio',
      calories: '1800-2000',
      mealsCount: 3,
      iconKey: 'heart',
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
      iconKey: 'fire',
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
      iconKey: 'fitness',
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
      iconKey: 'restaurant',
      colorValue: Colors.green.toARGB32(),
      sampleMeals: ['Fish Curry', 'Salad', 'Raita', 'Dates'],
    ),
  ];

  void _showAddMealSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddMealSheet(),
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
          if (_selectedIndex == 0)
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
      child: Consumer<NutritionProvider>(
        builder: (context, provider, _) {
          final today = DateTime.now();
          final meals = provider.foodLogs
              .where(
                (log) =>
                    log.timestamp.year == today.year &&
                    log.timestamp.month == today.month &&
                    log.timestamp.day == today.day,
              )
              .toList();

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
                    MacroSummaryCard(
                      consumedCalories: totalCalories,
                      goalCalories: 2000, 
                      protein: totalProtein,
                      carbs: totalCarbs,
                      fat: totalFat,
                    ),
                    const SizedBox(height: 16),
                    const WaterIntakeWidget(),
                    const SizedBox(height: 24),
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
                      palette: palette,
                    ),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.success, 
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
              const SizedBox(height: 80), 
            ],
          );
        },
      ),
    );
  }

  Widget _buildMealCard(
    BuildContext context, {
    required FoodLog meal,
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
                      meal.mealType,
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
                  Text(DateFormat('h:mm a').format(meal.timestamp), style: AppTheme.caption(context: context)),
                  const SizedBox(width: 8),
                  if (meal.isSynced)
                    Icon(Icons.cloud_done, size: 14, color: palette.success)
                  else
                    Icon(Icons.cloud_off, size: 14, color: palette.warning),
                ],
              ),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${meal.calories ?? 0}',
                        style: TextStyle(
                          color: palette.success,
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
                      if (value == 'delete') {
                        _deleteMeal(meal);
                      }
                    },
                    itemBuilder: (context) => [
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
            meal.mealName,
            style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildMealMacro('Protein', '${meal.protein ?? 0}g', palette.primary, palette),
              const SizedBox(width: 16),
              _buildMealMacro('Carbs', '${meal.carbs ?? 0}g', palette.success, palette),
              const SizedBox(width: 16),
              _buildMealMacro('Fat', '${meal.fat ?? 0}g', palette.warning, palette),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMealMacro(String label, String value, Color color, dynamic palette) {
    return Row(
      children: [
        Text('$label: ', style: TextStyle(color: palette.textSecondary, fontSize: 12)),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildMealPlansView(BuildContext context, dynamic palette) {
    return SliverToBoxAdapter(
      child: FutureBuilder<Box<MealPlan>>(
        future: Hive.openBox<MealPlan>('meal_plans'),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ValueListenableBuilder(
            valueListenable: snapshot.data!.listenable(),
            builder: (context, Box<MealPlan> box, _) {
              final savedPlans = box.values.toList();
              final displayPlans = [...savedPlans, ..._defaultPlans];

              return Column(
                children: [
                  if (savedPlans.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Saved AI Plans',
                          style: AppTheme.subHeader(context: context).copyWith(
                            fontSize: 14,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  for (var plan in displayPlans)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _deleteMeal(FoodLog meal) {
    final palette = AppTheme.colors(context);
    final nutritionProvider = context.read<NutritionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        title: Text('Delete Meal', style: TextStyle(color: palette.textPrimary)),
        content: Text('Are you sure you want to delete "${meal.mealName}"?', style: TextStyle(color: palette.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: TextStyle(color: palette.textSecondary))),
          TextButton(
            onPressed: () async {
              await nutritionProvider.deleteFoodLog(meal);
              if (mounted) navigator.pop();
              messenger.showSnackBar(
                SnackBar(content: const Text('✅ Meal deleted'), backgroundColor: palette.error),
              );
            },
            child: Text('Delete', style: TextStyle(color: palette.error)),
          ),
        ],
      ),
    );
  }
}
