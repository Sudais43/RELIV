import 'local_data_handler.dart';

class MedicineService {
  MedicineService._();

  static final MedicineService instance = MedicineService._();

  // Deliberately map-based: search/index paths stay lightweight and fast.
  Future<void> initialize() => LocalDataHandler.instance.initialize();

  Future<List<Map<String, dynamic>>> search(String query, {int limit = 20}) {
    return LocalDataHandler.instance.searchMedicines(query, limit: limit);
  }

  Map<String, dynamic>? getById(String medicationId) {
    return LocalDataHandler.instance.getMedicineById(medicationId);
  }
}