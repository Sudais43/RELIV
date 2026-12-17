import 'package:material_ui/material_ui.dart';
import 'package:reliv/core/data/services/medicine_notification_handler.dart';
import 'package:reliv/features/medication/data/models/medication_model.dart';

/// Utility class to easily manage medicine reminders from UI
class MedicineReminderHelper {
  static final MedicineReminderHelper _instance =
      MedicineReminderHelper._internal();

  factory MedicineReminderHelper() {
    return _instance;
  }

  MedicineReminderHelper._internal();

  /// Schedule a reminder for a medication
  ///
  /// Usage in UI:
  /// ```dart
  /// await MedicineReminderHelper().scheduleMedicineReminder(
  ///   medication: myMedication,
  ///   reminderTime: TimeOfDay(hour: 9, minute: 0),
  ///   enableSound: true,
  /// );
  /// ```
  Future<void> scheduleMedicineReminder({
    required Medication medication,
    required TimeOfDay reminderTime,
    bool enableSound = true,
  }) async {
    try {
      if (medication.id == null) {
        throw Exception('Medication ID cannot be null');
      }
      final handler = MedicineNotificationHandler();
      await handler.scheduleMedicineReminder(
        medicationId: medication.id!,
        medicationName: medication.name,
        dosage: medication.dosage,
        reminderTime: reminderTime,
        enableSound: enableSound,
      );
      debugPrint('✓ Medicine reminder scheduled: ${medication.name}');
    } catch (e) {
      debugPrint('✗ Error scheduling reminder: $e');
      rethrow;
    }
  }

  /// Cancel a reminder for a medication
  Future<void> cancelMedicineReminder(String medicationId) async {
    try {
      final handler = MedicineNotificationHandler();
      await handler.cancelMedicineReminder(medicationId);
      debugPrint('✓ Medicine reminder canceled: $medicationId');
    } catch (e) {
      debugPrint('✗ Error canceling reminder: $e');
      rethrow;
    }
  }

  /// Get today's medicine logs
  List<dynamic> getTodaysMedicineLogs() {
    try {
      final handler = MedicineNotificationHandler();
      final logs = handler.getMedicineLogsForDate(DateTime.now());
      debugPrint('✓ Retrieved ${logs.length} logs for today');
      return logs;
    } catch (e) {
      debugPrint('✗ Error getting logs: $e');
      return [];
    }
  }

  /// Get all medicine logs
  List<dynamic> getAllMedicineLogs() {
    try {
      final handler = MedicineNotificationHandler();
      final logs = handler.getAllMedicineLogs();
      debugPrint('✓ Retrieved ${logs.length} total logs');
      return logs;
    } catch (e) {
      debugPrint('✗ Error getting logs: $e');
      return [];
    }
  }
}
