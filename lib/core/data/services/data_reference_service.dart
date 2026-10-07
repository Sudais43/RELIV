import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Data Reference Service
/// Provides meal reference data with calorie and macro information.
class DataReferenceService {
  static const String _mealAssetPath = 'lib/sample_data/meals_data.json.json';
  static const String _medicineAssetPath = 'lib/sample_data/medicines_total.json';
  static const int _maxIndexPrefixLength = 24;

  static final List<Map<String, dynamic>> commonFoods = [
    // Pakistani Staples
    {'name': 'Chicken Biryani (1 plate)', 'calories': 450},
    {'name': 'Mutton Biryani (1 plate)', 'calories': 550},
    {'name': 'Vegetable Biryani (1 plate)', 'calories': 350},
    {'name': 'Plain Rice (1 cup)', 'calories': 200},
    {'name': 'Roti (1 piece)', 'calories': 70},
    {'name': 'Naan (1 piece)', 'calories': 130},
    {'name': 'Paratha (1 piece)', 'calories': 180},
    
    // Curries & Gravies
    {'name': 'Chicken Karahi (1 bowl)', 'calories': 350},
    {'name': 'Mutton Karahi (1 bowl)', 'calories': 450},
    {'name': 'Chicken Tikka Masala (1 bowl)', 'calories': 380},
    {'name': 'Dal Chawal (1 plate)', 'calories': 300},
    {'name': 'Chana Masala (1 bowl)', 'calories': 250},
    {'name': 'Palak Paneer (1 bowl)', 'calories': 280},
    {'name': 'Nihari (1 bowl)', 'calories': 400},
    {'name': 'Haleem (1 bowl)', 'calories': 380},
    
    // Breakfast Items
    {'name': 'Paratha with Anda (1 serving)', 'calories': 320},
    {'name': 'Halwa Puri (1 plate)', 'calories': 450},
    {'name': 'Chana Puri (1 plate)', 'calories': 420},
    {'name': 'Omelette (2 eggs)', 'calories': 180},
    {'name': 'Anda Paratha (1 piece)', 'calories': 290},
    
    // Snacks
    {'name': 'Samosa (1 piece)', 'calories': 130},
    {'name': 'Pakora (3 pieces)', 'calories': 150},
    {'name': 'Biscuit (1 packet)', 'calories': 120},
    {'name': 'Chips (small packet)', 'calories': 150},
    
    // Beverages
    {'name': 'Chai (1 cup with sugar)', 'calories': 80},
    {'name': 'Chai (1 cup without sugar)', 'calories': 20},
    {'name': 'Lassi (1 glass)', 'calories': 150},
    {'name': 'Mango Juice (1 glass)', 'calories': 120},
    {'name': 'Soft Drink (1 can)', 'calories': 140},
    
    // Desserts
    {'name': 'Gulab Jamun (2 pieces)', 'calories': 180},
    {'name': 'Jalebi (3 pieces)', 'calories': 200},
    {'name': 'Kheer (1 bowl)', 'calories': 220},
    {'name': 'Gajar Halwa (1 bowl)', 'calories': 280},
    
    // Common Western/Fast Food
    {'name': 'Burger (chicken)', 'calories': 350},
    {'name': 'Pizza (1 slice)', 'calories': 280},
    {'name': 'Pasta (1 bowl)', 'calories': 320},
    {'name': 'Fried Chicken (1 piece)', 'calories': 250},
    {'name': 'French Fries (medium)', 'calories': 340},
    
    // Fruits
    {'name': 'Banana (1 medium)', 'calories': 105},
    {'name': 'Apple (1 medium)', 'calories': 95},
    {'name': 'Mango (1 medium)', 'calories': 150},
    {'name': 'Orange (1 medium)', 'calories': 62},
    {'name': 'Watermelon (1 cup)', 'calories': 46},
  ];

  static final List<Map<String, dynamic>> _mealDataCache = [];
  static bool _mealDataLoaded = false;
  static Future<void>? _mealDataLoading;

  static final List<Map<String, dynamic>> _medicineDataCache = [];
  static bool _medicineDataLoaded = false;
  static Future<void>? _medicineDataLoading;

  static final Map<String, Map<String, dynamic>> _foodById = {};
  static final List<String> _foodOrder = [];
  static final Map<String, Set<String>> _foodSearchIndex = {};

  static final Map<String, Map<String, dynamic>> _medicineById = {};
  static final List<String> _medicineOrder = [];
  static final Map<String, Set<String>> _medicineSearchIndex = {};

  static Future<void> preloadMealData() {
    if (_mealDataLoaded) {
      return Future.value();
    }

    _mealDataLoading ??= _loadMealData();
    return _mealDataLoading!;
  }

  static Future<void> preloadReferenceData() async {
    await Future.wait([
      preloadMealData(),
      preloadMedicineData(),
    ]);
  }

  static Future<void> preloadMedicineData() {
    if (_medicineDataLoaded) {
      return Future.value();
    }

    _medicineDataLoading ??= _loadMedicineData();
    return _medicineDataLoading!;
  }

  static Future<void> _loadMealData() async {
    try {
      final rawData = await rootBundle.loadString(_mealAssetPath);
      final decoded = jsonDecode(rawData);

      if (decoded is List) {
        _mealDataCache
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(_normalizeMealRecord)
                .toList(),
          );
        _mealDataLoaded = true;
        _buildFoodIndex(_mealDataCache);
        return;
      }

      throw StateError('Meal data asset is not a JSON list.');
    } catch (e) {
      debugPrint('Meal data preload failed: $e');
      _mealDataCache
        ..clear()
        ..addAll(commonFoods);
      _mealDataLoaded = true;
      _buildFoodIndex(_mealDataCache);
    }
  }

  static Future<void> _loadMedicineData() async {
    try {
      final rawData = await rootBundle.loadString(_medicineAssetPath);
      final decoded = jsonDecode(rawData);

      if (decoded is Map<String, dynamic> && decoded['medicines'] is List) {
        _medicineDataCache
          ..clear()
          ..addAll(
            (decoded['medicines'] as List)
                .whereType<Map<String, dynamic>>()
                .map(_normalizeMedicineRecord)
                .toList(),
          );
        _medicineDataLoaded = true;
        _buildMedicineIndex(_medicineDataCache);
        return;
      }

      if (decoded is List) {
        _medicineDataCache
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(_normalizeMedicineRecord)
                .toList(),
          );
        _medicineDataLoaded = true;
        _buildMedicineIndex(_medicineDataCache);
        return;
      }

      throw StateError('Medicine data asset is not a JSON list.');
    } catch (e) {
      debugPrint('Medicine data preload failed: $e');
      _medicineDataCache.clear();
      _medicineDataLoaded = true;
      _buildMedicineIndex(_medicineDataCache);
    }
  }

  static Map<String, dynamic> _normalizeMealRecord(Map<String, dynamic> meal) {
    return {
      'id': meal['id'] ?? meal['name'],
      'name': meal['name'],
      'category': meal['category'],
      'calories': _toInt(meal['calories_kcal'] ?? meal['calories']),
      'carbs': _toInt(meal['carbohydrates_g'] ?? meal['carbs_g'] ?? meal['carbs']),
      'protein': _toInt(meal['protein_g'] ?? meal['protein']),
      'fat': _toInt(meal['fats_g'] ?? meal['fat_g'] ?? meal['fat']),
      'fiber': _toInt(meal['fibre_g'] ?? meal['fiber_g'] ?? meal['fiber']),
      'sugar': _toInt(meal['free_sugar_g'] ?? meal['sugar_g'] ?? meal['sugar']),
      'sodium': _toInt(meal['sodium_mg'] ?? meal['sodium']),
      'servingSize': meal['serving_size_grams'],
      'region': meal['region'],
      'isVeg': meal['is_veg'],
      'isTraditionalPakistani': meal['is_traditional_pakistani'],
      'source': 'meals_data.json.json',
      'raw': meal,
    };
  }

  // Intentionally map-based for medicine search/index performance.
  // Using Map<String, dynamic> keeps normalization and prefix indexing lightweight
  // and avoids model object churn in the autocomplete path.
  static Map<String, dynamic> _normalizeMedicineRecord(Map<String, dynamic> med) {
    final id = _asString(
      med['medication_id'] ?? med['id'] ?? med['common_name'] ?? med['brand_name'],
    );
    final commonName = _asString(med['common_name'] ?? med['brand_name']);
    final brandName = _asString(med['brand_name'] ?? commonName);

    return {
      'id': id,
      'commonName': commonName,
      'brandName': brandName,
      'genericName': _asString(med['generic_name']),
      'company': _asString(med['company']),
      'form': _asString(med['form']),
      'dosage': _nullableString(med['prescribed_dosage']),
      'instructions': _nullableString(med['usage_instructions']),
      'indication': _nullableString(med['indication']),
      'source': 'medicines_total.json',
      'raw': Map<String, dynamic>.from(med),
    };
  }

  static String _asString(dynamic value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static String? _nullableString(dynamic value) {
    final text = _asString(value);
    return text.isEmpty ? null : text;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    return double.tryParse(value.toString())?.round() ?? 0;
  }

  static void _ensureFoodIndex() {
    if (_foodOrder.isNotEmpty) {
      return;
    }

    if (_mealDataCache.isNotEmpty) {
      _buildFoodIndex(_mealDataCache);
      return;
    }

    _buildFoodIndex(commonFoods);
  }

  static void _ensureMedicineIndex() {
    if (_medicineOrder.isNotEmpty) {
      return;
    }

    _buildMedicineIndex(_medicineDataCache);
  }

  /// Search foods by query
  static List<Map<String, dynamic>> searchFoods(String query, {int limit = 20}) {
    _ensureFoodIndex();
    final normalized = _normalizeSearchKey(query);
    if (normalized.isEmpty) {
      return const [];
    }

    final compact = normalized.replaceAll(' ', '');
    final ids = <String>{};
    ids.addAll(_foodSearchIndex[normalized] ?? const <String>{});
    ids.addAll(_foodSearchIndex[compact] ?? const <String>{});

    return _foodOrder
        .where(ids.contains)
        .map((id) => _foodById[id])
        .whereType<Map<String, dynamic>>()
        .take(limit)
        .toList(growable: false);
  }

  /// Get food by exact name
  static Map<String, dynamic>? getFoodByName(String name) {
    _ensureFoodIndex();
    try {
      return _foodById.values.firstWhere(
        (food) => food['name'] == name,
      );
    } catch (e) {
      return null;
    }
  }

  static void _buildFoodIndex(List<Map<String, dynamic>> foods) {
    _foodById.clear();
    _foodOrder.clear();
    _foodSearchIndex.clear();

    for (final item in foods) {
      final normalized = item.containsKey('source') ? item : _normalizeMealRecord(item);
      final id = (normalized['id'] ?? normalized['name'] ?? '').toString();
      final name = (normalized['name'] ?? '').toString();
      if (id.isEmpty || name.isEmpty) {
        continue;
      }

      _foodById[id] = normalized;
      _foodOrder.add(id);

      _indexRecord(
        _foodSearchIndex,
        id,
        [
          name,
          normalized['category']?.toString(),
          normalized['region']?.toString(),
        ],
      );
    }

    _foodOrder.sort((a, b) {
      final aName = (_foodById[a]?['name'] ?? '').toString();
      final bName = (_foodById[b]?['name'] ?? '').toString();
      return aName.compareTo(bName);
    });
  }

  static void _buildMedicineIndex(List<Map<String, dynamic>> meds) {
    _medicineById.clear();
    _medicineOrder.clear();
    _medicineSearchIndex.clear();

    for (final item in meds) {
      final normalized = item.containsKey('source') ? item : _normalizeMedicineRecord(item);
      final id = (normalized['id'] ?? '').toString();
      final name = (normalized['commonName'] ?? normalized['brandName'] ?? '').toString();
      if (id.isEmpty || name.isEmpty) {
        continue;
      }

      _medicineById[id] = normalized;
      _medicineOrder.add(id);

      _indexRecord(
        _medicineSearchIndex,
        id,
        [
          name,
          normalized['brandName']?.toString(),
          normalized['genericName']?.toString(),
          normalized['company']?.toString(),
        ],
      );
    }

    _medicineOrder.sort((a, b) {
      final aName = (_medicineById[a]?['commonName'] ?? '').toString();
      final bName = (_medicineById[b]?['commonName'] ?? '').toString();
      return aName.compareTo(bName);
    });
  }

  static void _indexRecord(
    Map<String, Set<String>> index,
    String id,
    List<String?> fields,
  ) {
    for (final field in fields) {
      final normalized = _normalizeSearchKey(field ?? '');
      if (normalized.isEmpty) {
        continue;
      }

      final compact = normalized.replaceAll(' ', '');
      final tokens = <String>{normalized, compact, ...normalized.split(' ')};
      for (final token in tokens) {
        if (token.isEmpty) {
          continue;
        }
        final max = token.length > _maxIndexPrefixLength
            ? _maxIndexPrefixLength
            : token.length;
        for (var i = 1; i <= max; i++) {
          final prefix = token.substring(0, i);
          index.putIfAbsent(prefix, () => <String>{}).add(id);
        }
      }
    }
  }

  static String _normalizeSearchKey(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<Map<String, dynamic>> searchMedicines(String query, {int limit = 20}) {
    _ensureMedicineIndex();
    final normalized = _normalizeSearchKey(query);
    if (normalized.isEmpty) {
      return const [];
    }

    final compact = normalized.replaceAll(' ', '');
    final ids = <String>{};
    ids.addAll(_medicineSearchIndex[normalized] ?? const <String>{});
    ids.addAll(_medicineSearchIndex[compact] ?? const <String>{});

    return _medicineOrder
        .where(ids.contains)
        .map((id) => _medicineById[id])
        .whereType<Map<String, dynamic>>()
        .take(limit)
        .toList(growable: false);
  }

  static Map<String, dynamic>? getMedicineById(String id) {
    _ensureMedicineIndex();
    return _medicineById[id];
  }

  // ============= ACTIVITY DATA =============
  
  /// Common activities with MET (Metabolic Equivalent of Task) values
  static final List<Map<String, dynamic>> commonActivities = [
    {'name': 'Walking', 'met': 3.5},
    {'name': 'Running', 'met': 8.0},
    {'name': 'Gym', 'met': 5.0},
    {'name': 'Cricket', 'met': 6.0},
    {'name': 'Yoga', 'met': 2.5},
    {'name': 'Cycling', 'met': 7.0},
    {'name': 'Swimming', 'met': 7.5},
    {'name': 'Football', 'met': 7.0},
    {'name': 'Badminton', 'met': 5.5},
    {'name': 'Dancing', 'met': 4.5},
  ];

  /// Search activities by query
  static List<Map<String, dynamic>> searchActivities(String query) {
    if (query.isEmpty) return commonActivities;
    
    final lowerQuery = query.toLowerCase();
    return commonActivities.where((activity) {
      final name = (activity['name'] as String).toLowerCase();
      return name.contains(lowerQuery);
    }).toList();
  }

  /// Calculate calories burned using MET formula
  /// Formula: Calories = MET × Weight (kg) × Duration (hours)
  /// Assumes average weight of 70kg if not provided
  static int calculateCaloriesBurned({
    required String activityName,
    required int durationMinutes,
    double? weightKg,
  }) {
    // Find MET value for activity
    double met = 5.0; // Default moderate intensity
    
    try {
      final activity = commonActivities.firstWhere(
        (a) => (a['name'] as String).toLowerCase() == activityName.toLowerCase(),
      );
      met = activity['met'] as double;
    } catch (e) {
      // Use default if activity not found
    }
    
    // Use provided weight or default to 70kg (average adult)
    final weight = weightKg ?? 70.0;
    
    // Convert minutes to hours
    final hours = durationMinutes / 60.0;
    
    // Calculate calories: MET × weight × hours
    final calories = (met * weight * hours).round();
    
    return calories;
  }
}
