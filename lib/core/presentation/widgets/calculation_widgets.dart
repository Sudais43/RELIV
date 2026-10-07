import 'dart:async';

import 'package:flutter/material.dart';
import 'package:reliv/core/data/services/calculation_service.dart';
import 'package:reliv/core/data/services/local_data_handler.dart';
import 'package:reliv/core/data/services/meal_search_handler.dart';

/// Reusable widget for exercise logging with calorie burn calculation.
///
/// This widget:
/// - Gets user profile (weight, height, age, gender)
/// - Accepts exercise MET value and duration
/// - Calculates calories burned in real-time
/// - Displays energy balance breakdown (BMR + Active)
///
/// Usage:
/// ```dart
/// ExerciseCalorieCalculator(
///   userWeight: '75',
///   userHeight: '180',
///   userAge: '30',
///   userGender: 'male',
///   onCalculated: (bmr, activeBurn, total) {
///     // Save to Hive
///     print('Burned: $activeBurn kcal');
///   },
/// )
/// ```
class ExerciseCalorieCalculator extends StatefulWidget {
  final String userWeight; // kg
  final String userHeight; // cm
  final String userAge;
  final String userGender; // 'male' or 'female'
  final Function(double bmr, double activeBurn, double total)? onCalculated;

  const ExerciseCalorieCalculator({
    required this.userWeight,
    required this.userHeight,
    required this.userAge,
    required this.userGender,
    this.onCalculated,
    Key? key,
  }) : super(key: key);

  @override
  State<ExerciseCalorieCalculator> createState() =>
      _ExerciseCalorieCalculatorState();
}

class _ExerciseCalorieCalculatorState extends State<ExerciseCalorieCalculator> {
  final TextEditingController _metController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  double? _bmr;
  double? _activeBurn;
  double? _totalBurn;
  bool _isCalculating = false;

  @override
  void initState() {
    super.initState();
    // Pre-calculate BMR once
    _calculateBMR();
  }

  void _calculateBMR() {
    _bmr = CalculationService.instance.calculateBMR(
      weightStr: widget.userWeight,
      heightStr: widget.userHeight,
      ageStr: widget.userAge,
      gender: widget.userGender,
    );
    setState(() {});
  }

  Future<void> _calculateAndNotify() async {
    if (_metController.text.isEmpty || _durationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter MET and duration.')),
      );
      return;
    }

    setState(() => _isCalculating = true);

    try {
      // Validate inputs first
      final validation = CalculationService.instance.validateInputs(
        weightStr: widget.userWeight,
        heightStr: widget.userHeight,
        ageStr: widget.userAge,
        genderStr: widget.userGender,
        metStr: _metController.text,
        durationMinsStr: _durationController.text,
      );

      if (!validation['isValid']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(validation['errors'].join(', '))),
          );
        }
        setState(() => _isCalculating = false);
        return;
      }

      // Calculate active burn
      final activeBurn =
          CalculationService.instance.calculateActiveBurn(
        metStr: _metController.text,
        weightStr: widget.userWeight,
        durationMinsStr: _durationController.text,
      );

      final totalBurn =
          CalculationService.instance.calculateTotalBurn(
        weightStr: widget.userWeight,
        heightStr: widget.userHeight,
        ageStr: widget.userAge,
        genderStr: widget.userGender,
        metStr: _metController.text,
        durationMinsStr: _durationController.text,
      );

      if (mounted) {
        setState(() {
          _activeBurn = activeBurn;
          _totalBurn = totalBurn;
          _isCalculating = false;
        });

        // Notify parent
        widget.onCalculated?.call(_bmr ?? 0, activeBurn, totalBurn);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        setState(() => _isCalculating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BMR Display
            if (_bmr != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Basal Metabolic Rate',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '${_bmr!.toStringAsFixed(0)} kcal/day',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),

            // MET Input
            TextField(
              controller: _metController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'MET Value',
                hintText: 'e.g., 6.8 for cycling',
                helperText: 'Metabolic Equivalent (intensity multiplier)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Duration Input
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Duration (minutes)',
                hintText: 'e.g., 30',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isCalculating ? null : _calculateAndNotify,
                child: _isCalculating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Calculate Calories Burned'),
              ),
            ),

            // Results Display
            if (_activeBurn != null && _totalBurn != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Active Energy (Exercise)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '${_activeBurn!.toStringAsFixed(1)} kcal',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Daily Burn',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${_totalBurn!.toStringAsFixed(0)} kcal',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _metController.dispose();
    _durationController.dispose();
    super.dispose();
  }
}

/// Reusable widget for medicine search with LocalDataHandler.
///
/// This widget:
/// - Provides instant medicine search (sub-10ms)
/// - Works offline (data is in Hive)
/// - Shows medicine details on selection
///
/// Usage:
/// ```dart
/// MedicineSearchField(
///   onMedicineSelected: (medicine) {
///     print('Selected: ${medicine['commonName'] ?? medicine['brandName']}');
///   },
/// )
/// ```
class MedicineSearchField extends StatefulWidget {
  final Function(Map<String, dynamic>)? onMedicineSelected;
  final Function(String)? onQueryChanged;

  const MedicineSearchField({
    this.onMedicineSelected,
    this.onQueryChanged,
    Key? key,
  }) : super(key: key);

  @override
  State<MedicineSearchField> createState() => _MedicineSearchFieldState();
}

class _MedicineSearchFieldState extends State<MedicineSearchField> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  bool _isInitialized = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _initializeDataHandler();
    _controller.addListener(_onQueryChanged);
  }

  Future<void> _initializeDataHandler() async {
    if (!_isInitialized) {
      await LocalDataHandler.instance.initialize();
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _onQueryChanged() async {
    final query = _controller.text.trim();
    widget.onQueryChanged?.call(query);

    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 120), () async {
      if (!mounted) return;

      setState(() => _isSearching = true);

      try {
        final results = await LocalDataHandler.instance.searchMedicines(
          query,
          limit: 10,
        );

        if (mounted && _controller.text.trim() == query) {
          setState(() {
            _searchResults = results;
            _isSearching = false;
          });
        }
      } catch (e) {
        if (mounted) {
          debugPrint('Search error: $e');
          setState(() => _isSearching = false);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: 'Search Medicine',
            hintText: 'e.g., Aspirin, Paracetamol',
            prefixIcon: const Icon(Icons.medical_information),
            suffixIcon: _isSearching
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _searchResults = []);
                        },
                      )
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        if (_searchResults.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final medicine = _searchResults[index];
                  final brandName = (medicine['brandName'] ?? '').toString();
                  final commonName = (medicine['commonName'] ?? '').toString();
                  final genericName = (medicine['genericName'] ?? '').toString();
                  final company = (medicine['company'] ?? '').toString();
                  final displayName = commonName.isNotEmpty ? commonName : brandName;
                  return ListTile(
                    onTap: () {
                      _controller.text = displayName;
                      setState(() => _searchResults = []);
                      widget.onMedicineSelected?.call(medicine);
                    },
                    title: Text(displayName),
                    subtitle: Text(
                      '$genericName • $company',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.arrow_forward),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }
}

/// Reusable widget for meal/food search with MealSearchHandler.
///
/// This widget:
/// - Provides instant meal search (sub-10ms)
/// - Works offline (data is in Hive)
/// - Shows meal nutrition data on selection
///
/// Usage:
/// ```dart
/// MealSearchField(
///   onMealSelected: (meal) {
///     print('Selected: ${meal.name}, Calories: ${meal.caloriesKcal}');
///   },
/// )
/// ```
class MealSearchField extends StatefulWidget {
  final Function(MealData)? onMealSelected;
  final Function(String)? onQueryChanged;

  const MealSearchField({
    this.onMealSelected,
    this.onQueryChanged,
    Key? key,
  }) : super(key: key);

  @override
  State<MealSearchField> createState() => _MealSearchFieldState();
}

class _MealSearchFieldState extends State<MealSearchField> {
  final TextEditingController _controller = TextEditingController();
  List<MealData> _searchResults = [];
  bool _isSearching = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeDataHandler();
    _controller.addListener(_onQueryChanged);
  }

  Future<void> _initializeDataHandler() async {
    if (!_isInitialized) {
      await MealSearchHandler.instance.initialize();
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _onQueryChanged() async {
    final query = _controller.text.trim();
    widget.onQueryChanged?.call(query);

    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isSearching = true);

    try {
      final results = await MealSearchHandler.instance.searchMeals(
        query,
        limit: 10,
      );

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        debugPrint('Search error: $e');
        setState(() => _isSearching = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: 'Search Meal',
            hintText: 'e.g., Rice, Apple, Chicken',
            prefixIcon: const Icon(Icons.restaurant),
            suffixIcon: _isSearching
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _searchResults = []);
                        },
                      )
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        if (_searchResults.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final meal = _searchResults[index];
                  return ListTile(
                    onTap: () {
                      _controller.text = meal.name;
                      setState(() => _searchResults = []);
                      widget.onMealSelected?.call(meal);
                    },
                    title: Text(meal.name),
                    subtitle: Text(
                      '${meal.caloriesKcal.toStringAsFixed(0)} kcal • ${meal.proteinG.toStringAsFixed(1)}g protein',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.arrow_forward),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
