import 'package:flutter_test/flutter_test.dart';
import 'dart:convert';
import 'dart:io';

import 'package:hive/hive.dart';
import 'package:reliv/core/data/services/local_data_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalDataHandler medicine search', () {
    setUpAll(() async {
      // Initialize Hive in a temporary directory to avoid platform plugins
      final tempDir = await Directory.systemTemp.createTemp('hive_test');
      Hive.init(tempDir.path);

      // Pre-populate the medicines box with the sample data so LocalDataHandler
      // sees the seeded flag and rebuilds its in-memory index.
      final box = await Hive.openBox<Map>('medicines_reference');
      final rawJson = await File('lib/sample_data/medicines_total.json').readAsString();
      final decoded = jsonDecode(rawJson);
      final list = decoded is Map ? (decoded['medicines'] as List? ?? const <dynamic>[]) : (decoded is List ? decoded : const <dynamic>[]);

      for (final med in list.whereType<Map<String, dynamic>>()) {
        final id = (med['medication_id'] ?? med['id'] ?? med['common_name'] ?? med['brand_name'])?.toString().trim() ?? '';
        if (id.isEmpty) continue;
        await box.put(id, med);
      }
      await box.put('_medicines_seeded', {'seeded': true});

      // Initialize the handler which will detect the seeded flag and rebuild
      // its in-memory index from the open box.
      await LocalDataHandler.instance.initialize();
    });

    tearDownAll(() async {
      await LocalDataHandler.instance.reset();
    });

    test('search returns results for A-Fantrine and Artemether', () async {
      final resA = await LocalDataHandler.instance.searchMedicines('A-Fantrine', limit: 10);
      final resB = await LocalDataHandler.instance.searchMedicines('Artemether', limit: 10);

      expect(resA, isNotNull);
      expect(resB, isNotNull);
      expect(resA.isNotEmpty || resB.isNotEmpty, true);
    });

    test('search handles compact queries and spacing', () async {
      final res1 = await LocalDataHandler.instance.searchMedicines('AFantrine', limit: 10);
      final res2 = await LocalDataHandler.instance.searchMedicines('A Fantrine', limit: 10);

      expect(res1, isNotNull);
      expect(res2, isNotNull);
      expect(res1.isNotEmpty || res2.isNotEmpty, true);
    });

    test('search finds medicines by multi-word generic names from the JSON catalog', () async {
      final results = await LocalDataHandler.instance.searchMedicines(
        'Artemether 80mg Lumefantrine',
        limit: 10,
      );

      expect(results, isNotEmpty);
      expect(
        results.any((med) {
          final commonName = (med['commonName'] ?? '').toString().toLowerCase();
          final brandName = (med['brandName'] ?? '').toString().toLowerCase();
          final genericName = (med['genericName'] ?? '').toString().toLowerCase();
          return commonName.contains('a-fantrine bd') ||
              brandName.contains('a-fantrine bd') ||
              genericName.contains('artemether (80mg) + lumefantrine (480mg)');
        }),
        true,
      );
    });
  });
}
