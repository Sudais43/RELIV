import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Offline-first medicine search using Hive + in-memory prefix index.
///
/// IMPORTANT:
/// We intentionally keep medicine records as maps.
/// This avoids unnecessary object allocation in hot search paths and keeps
/// normalization/indexing operations lightweight.
class LocalDataHandler {
  LocalDataHandler._();

  static final LocalDataHandler instance = LocalDataHandler._();

  static const String medicinesBoxName = 'medicines_reference';
  static const String seedAssetPath = 'lib/sample_data/medicines_total.json';
  static const String _seedFlagKey = '_medicines_seeded';

  late Box<Map<dynamic, dynamic>> _medicinesBox;

  // prefix -> medicine ids
  final Map<String, Set<String>> _searchIndex = <String, Set<String>>{};

  // id -> normalized medicine map
  final Map<String, Map<String, dynamic>> _medicinesById =
      <String, Map<String, dynamic>>{};

  // deterministic ordered keys for stable result ordering
  final List<String> _medicineOrder = <String>[];

  bool _initialized = false;
  Future<void>? _initFuture;

  Future<void> initialize() {
    if (_initialized) {
      return Future.value();
    }
    _initFuture ??= _doInitialize();
    return _initFuture!;
  }

  Future<void> _doInitialize() async {
    if (!Hive.isBoxOpen(medicinesBoxName)) {
      _medicinesBox = await Hive.openBox<Map<dynamic, dynamic>>(medicinesBoxName);
    } else {
      _medicinesBox = Hive.box<Map<dynamic, dynamic>>(medicinesBoxName);
    }

    await _seedIfNeeded();
    _initialized = true;
  }

  Future<void> _seedIfNeeded() async {
    final alreadySeeded = _medicinesBox.get(_seedFlagKey) != null;
    if (alreadySeeded && _medicinesBox.length > 1) {
      _rebuildMemoryIndex();
      return;
    }

    try {
      final rawJson = await rootBundle.loadString(seedAssetPath);
      final medicines = await compute(_parseMedicinesIsolateTask, rawJson);

      if (medicines.isEmpty) {
        debugPrint('Warning: No medicines loaded from $seedAssetPath');
        return;
      }

      for (final med in medicines) {
        final id = _asString(med['id']);
        if (id.isEmpty) {
          continue;
        }
        await _medicinesBox.put(id, med);
      }

      await _medicinesBox.put(_seedFlagKey, {'seeded': true});
      _rebuildMemoryIndex();
    } catch (e) {
      debugPrint('Error seeding medicines: $e');
    }
  }

  void _rebuildMemoryIndex() {
    _medicinesById.clear();
    _searchIndex.clear();
    _medicineOrder.clear();

    for (final entry in _medicinesBox.toMap().entries) {
      if (entry.key == _seedFlagKey) {
        continue;
      }

      final raw = entry.value;
      if (raw is! Map<dynamic, dynamic>) {
        continue;
      }

      final normalized = _normalizeMedicineRecord(raw);
      final id = _asString(normalized['id']);
      if (id.isEmpty) {
        continue;
      }

      _medicinesById[id] = normalized;
      _medicineOrder.add(id);
      _indexMedicine(normalized);
    }

    _medicineOrder.sort((a, b) {
      final aName = _asString(_medicinesById[a]?['commonName']);
      final bName = _asString(_medicinesById[b]?['commonName']);
      return aName.compareTo(bName);
    });
  }

  void _indexMedicine(Map<String, dynamic> med) {
    final id = _asString(med['id']);
    if (id.isEmpty) {
      return;
    }

    final fields = <String>[
      _asString(med['commonName']),
      _asString(med['brandName']),
      _asString(med['genericName']),
      _asString(med['company']),
    ];

    for (final field in fields) {
      final normalized = _normalizeSearchKey(field);
      if (normalized.isEmpty) {
        continue;
      }

      final compact = normalized.replaceAll(' ', '');
      final tokens = <String>{normalized, compact, ...normalized.split(' ')};
      for (final token in tokens) {
        if (token.isEmpty) {
          continue;
        }
        for (var i = 1; i <= token.length; i++) {
          final prefix = token.substring(0, i);
          _searchIndex.putIfAbsent(prefix, () => <String>{}).add(id);
        }
      }
    }
  }

  Future<List<Map<String, dynamic>>> searchMedicines(
    String query, {
    int limit = 20,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    final normalized = _normalizeSearchKey(query);
    if (normalized.isEmpty) {
      return const <Map<String, dynamic>>[];
    }

    final compact = normalized.replaceAll(' ', '');
    final ids = <String>{};
    ids.addAll(_searchIndex[normalized] ?? const <String>{});
    ids.addAll(_searchIndex[compact] ?? const <String>{});

    final results = _medicineOrder
        .where(ids.contains)
        .map((id) => _medicinesById[id])
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);

    results.sort((a, b) {
      final aCommon = _asString(a['commonName']);
      final bCommon = _asString(b['commonName']);
      final aBrand = _asString(a['brandName']);
      final bBrand = _asString(b['brandName']);

      // Normalize fields for reliable equality / prefix checks
      final aCommonNorm = _normalizeSearchKey(aCommon);
      final bCommonNorm = _normalizeSearchKey(bCommon);
      final aBrandNorm = _normalizeSearchKey(aBrand);
      final bBrandNorm = _normalizeSearchKey(bBrand);
      final compactNormalized = normalized.replaceAll(' ', '');

      final aExact = (aCommonNorm == normalized || aBrandNorm == normalized || aCommonNorm == compactNormalized || aBrandNorm == compactNormalized) ? 0 : 1;
      final bExact = (bCommonNorm == normalized || bBrandNorm == normalized || bCommonNorm == compactNormalized || bBrandNorm == compactNormalized) ? 0 : 1;
      if (aExact != bExact) {
        return aExact.compareTo(bExact);
      }

      final aStarts = (aCommonNorm.startsWith(normalized) || aBrandNorm.startsWith(normalized) || aCommonNorm.startsWith(compactNormalized) || aBrandNorm.startsWith(compactNormalized)) ? 0 : 1;
      final bStarts = (bCommonNorm.startsWith(normalized) || bBrandNorm.startsWith(normalized) || bCommonNorm.startsWith(compactNormalized) || bBrandNorm.startsWith(compactNormalized)) ? 0 : 1;
      if (aStarts != bStarts) {
        return aStarts.compareTo(bStarts);
      }

      // Fallback: alphabetical by normalized common name
      return aCommonNorm.compareTo(bCommonNorm);
    });

    return results.take(limit).toList(growable: false);
  }

  Map<String, dynamic>? getMedicineById(String medicationId) {
    if (!_initialized) {
      throw StateError('LocalDataHandler not initialized. Call initialize() first.');
    }
    return _medicinesById[medicationId];
  }

  int get medicinesCount => _medicinesById.length;

  Future<void> reset() async {
    _medicinesById.clear();
    _searchIndex.clear();
    _medicineOrder.clear();
    if (Hive.isBoxOpen(medicinesBoxName)) {
      await _medicinesBox.clear();
    }
    _initialized = false;
    _initFuture = null;
  }

  static Map<String, dynamic> _normalizeMedicineRecord(Map<dynamic, dynamic> med) {
    final id = _asString(
      med['id'] ?? med['medication_id'] ?? med['medicationId'] ?? med['common_name'] ?? med['brand_name'],
    );

    final commonName = _asString(
      med['commonName'] ?? med['common_name'] ?? med['brandName'] ?? med['brand_name'],
    );

    final brandName = _asString(med['brandName'] ?? med['brand_name'] ?? commonName);

    return {
      'id': id,
      'commonName': commonName,
      'brandName': brandName,
      'genericName': _asString(med['genericName'] ?? med['generic_name']),
      'company': _asString(med['company']),
      'form': _asString(med['form']),
      'dosage': _nullableString(med['dosage'] ?? med['prescribed_dosage']),
      'instructions': _nullableString(med['instructions'] ?? med['usage_instructions']),
      'indication': _nullableString(med['indication']),
      'source': _asString(med['source']).isEmpty ? 'medicines_total.json' : _asString(med['source']),
      'raw': med['raw'] is Map ? Map<String, dynamic>.from(med['raw'] as Map) : Map<String, dynamic>.from(med),
    };
  }

  static String _normalizeSearchKey(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _asString(dynamic value) {
    if (value == null) {
      return '';
    }
    return value.toString().trim();
  }

  static String? _nullableString(dynamic value) {
    final text = _asString(value);
    return text.isEmpty ? null : text;
  }
}

Future<List<Map<String, dynamic>>> _parseMedicinesIsolateTask(String rawJson) async {
  try {
    final decoded = jsonDecode(rawJson);
    final list = decoded is Map<String, dynamic>
        ? (decoded['medicines'] as List? ?? const <dynamic>[])
        : (decoded is List ? decoded : const <dynamic>[]);

    return list.whereType<Map<String, dynamic>>().map((med) {
      final id = (med['medication_id'] ?? med['id'] ?? med['common_name'] ?? med['brand_name'])
          ?.toString()
          .trim() ??
          '';

      final commonName = (med['common_name'] ?? med['brand_name'] ?? '').toString().trim();
      final brandName = (med['brand_name'] ?? commonName).toString().trim();

      return {
        'id': id,
        'commonName': commonName,
        'brandName': brandName,
        'genericName': (med['generic_name'] ?? '').toString().trim(),
        'company': (med['company'] ?? '').toString().trim(),
        'form': (med['form'] ?? '').toString().trim(),
        'dosage': (med['prescribed_dosage'] ?? '').toString().trim().isEmpty
            ? null
            : med['prescribed_dosage'].toString().trim(),
        'instructions': (med['usage_instructions'] ?? '').toString().trim().isEmpty
            ? null
            : med['usage_instructions'].toString().trim(),
        'indication': (med['indication'] ?? '').toString().trim().isEmpty
            ? null
            : med['indication'].toString().trim(),
        'source': 'medicines_total.json',
        'raw': med,
      };
    }).toList(growable: false);
  } catch (e) {
    debugPrint('Error parsing medicines JSON: $e');
    return <Map<String, dynamic>>[];
  }
}
