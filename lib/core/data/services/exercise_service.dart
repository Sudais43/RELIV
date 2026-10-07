import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../features/exercise/data/models/exercise_model.dart';

/// Background isolate task: Parse exercises JSON.
///
/// This is run via compute() to keep UI responsive during JSON parsing.
Future<List<Map<String, dynamic>>> _parseExercisesIsolateTask(
  String rawJson,
) async {
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw StateError('Expected root to be a List, got ${decoded.runtimeType}');
    }
    return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
  } catch (e) {
    debugPrint('Error parsing exercises JSON: $e');
    return <Map<String, dynamic>>[];
  }
}

class ExerciseService {
  ExerciseService._();

  static final ExerciseService instance = ExerciseService._();

  static const String exercisesBoxName = 'exercises';
  static const String seedAssetPath = 'lib/sample_data/exercises.json';

  late Box<Exercise> _exercisesBox;

  Box<Exercise> get exercisesBox => _exercisesBox;

  final Map<String, Exercise> _exerciseById = {};
  final Map<String, List<String>> _searchIndex = {};
  final List<String> _exerciseOrder = [];
  bool _initialized = false;
  Future<void>? _initFuture;

  Future<void> init() {
    if (_initialized) {
      return Future.value();
    }

    _initFuture ??= _initialize();
    return _initFuture!;
  }

  Future<void> _initialize() async {
    // Open the box if not already open
    if (!Hive.isBoxOpen(exercisesBoxName)) {
      _exercisesBox = await Hive.openBox<Exercise>(exercisesBoxName);
    } else {
      _exercisesBox = Hive.box<Exercise>(exercisesBoxName);
    }
    
    await _seedIfNeeded();
    _rebuildCache();
    _initialized = true;
  }

  Future<void> resetAndSeed() async {
    _initialized = false;
    _initFuture = null;
    _exerciseById.clear();
    _searchIndex.clear();
    _exerciseOrder.clear();
    
    // Clear the box to force re-seeding
    if (Hive.isBoxOpen(exercisesBoxName)) {
      await _exercisesBox.clear();
    }
    
    await init();
  }

  Future<void> _seedIfNeeded() async {
    if (exercisesBox.isNotEmpty) {
      return;
    }

    try {
      final rawData = await rootBundle.loadString(seedAssetPath);
      
      // Parse JSON in background isolate to avoid UI lag
      final items = await compute(_parseExercisesIsolateTask, rawData);

      if (items.isEmpty) {
        debugPrint('Warning: No exercises loaded from $seedAssetPath');
        return;
      }

      final uniqueExercises = <String, Exercise>{};
      for (final item in items) {
        final exercise = _normalizeExercise(item);
        uniqueExercises[exercise.id] = exercise;
      }

      await exercisesBox.putAll(uniqueExercises);
      debugPrint('Seeded ${uniqueExercises.length} exercises from $seedAssetPath');
    } catch (e) {
      debugPrint('Error seeding exercises: $e');
    }
  }

  void _rebuildCache() {
    _exerciseById
      ..clear()
      ..addEntries(exercisesBox.values.map((exercise) => MapEntry(exercise.id, exercise)));

    _exerciseOrder
      ..clear()
      ..addAll(exercisesBox.keys.cast<String>());

    _searchIndex.clear();
    for (final exercise in exercisesBox.values) {
      for (final keyword in exercise.keywords) {
        final normalized = _normalizeSearchKey(keyword);
        if (normalized.isEmpty) {
          continue;
        }
        _searchIndex.putIfAbsent(normalized, () => <String>[]).add(exercise.id);
      }
    }
  }

  Exercise _normalizeExercise(Map<String, dynamic> item) {
    final name = (item['name'] ?? '').toString().trim();
    final category = (item['category'] ?? 'general').toString().trim();
    final met = (item['met'] as num?)?.toDouble() ?? 1.0;
    final isEstimated = item['isEstimated'] as bool? ?? false;
    final id = _slugify('$name $category');

    return Exercise(
      id: id,
      name: name,
      met: met,
      category: category,
      keywords: _buildKeywords(name, category),
      isEstimated: isEstimated,
    );
  }

  List<String> _buildKeywords(String name, String category) {
    final terms = <String>{};

    void addVariants(String text) {
      final normalized = _normalizeSearchKey(text);
      if (normalized.isEmpty) {
        return;
      }

      final compact = normalized.replaceAll(' ', '');
      for (var i = 1; i <= normalized.length; i++) {
        terms.add(normalized.substring(0, i));
      }
      for (var i = 1; i <= compact.length; i++) {
        terms.add(compact.substring(0, i));
      }
      terms.add(normalized);
      terms.add(compact);
    }

    addVariants(name);
    addVariants(category);
    addVariants('$name $category');

    return terms.toList(growable: false);
  }

  String _normalizeSearchKey(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _slugify(String text) {
    return _normalizeSearchKey(text).replaceAll(' ', '-');
  }

  List<Exercise> search(String query, {int limit = 20}) {
    final normalized = _normalizeSearchKey(query);
    if (normalized.isEmpty) {
      return _exerciseOrder
          .map((id) => _exerciseById[id])
          .whereType<Exercise>()
          .take(limit)
          .toList(growable: false);
    }

    final compact = normalized.replaceAll(' ', '');
    final ids = <String>{};
    final directMatches = _searchIndex[normalized];
    if (directMatches != null) {
      ids.addAll(directMatches);
    }
    final compactMatches = _searchIndex[compact];
    if (compactMatches != null) {
      ids.addAll(compactMatches);
    }

    return _exerciseOrder
        .where(ids.contains)
        .map((id) => _exerciseById[id])
        .whereType<Exercise>()
        .take(limit)
        .toList(growable: false);
  }

  Exercise? getById(String id) => _exerciseById[id];

  bool hasExercise(String id) => _exerciseById.containsKey(id);

  List<Exercise> getAll({int limit = 20}) {
    return _exerciseOrder
        .map((id) => _exerciseById[id])
        .whereType<Exercise>()
        .take(limit)
        .toList(growable: false);
  }
}