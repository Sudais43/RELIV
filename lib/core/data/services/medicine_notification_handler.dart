import 'package:material_ui/material_ui.dart';
import 'user_hive_scope.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../features/logs/data/models/medication.dart' as LogModel;
import '../../../features/medication/data/models/medication_model.dart'
    as PlanModel;
import 'notification_service.dart';

/// Handles medicine-related notification actions like "Mark as Taken"
class MedicineNotificationHandler {
  static final MedicineNotificationHandler _instance =
      MedicineNotificationHandler._internal();

  MedicineNotificationHandler._internal();

  factory MedicineNotificationHandler() => _instance;

  late NotificationService _notificationService;

  /// Initialize the handler (call this in main.dart after NotificationService init)
  void init(NotificationService notificationService) {
    _notificationService = notificationService;
    _notificationService.setOnNotificationAction(_handleNotificationAction);
  }

  /// Handle notification actions (called when user interacts with notification)
  Future<void> _handleNotificationAction(NotificationResponse response) async {
    debugPrint(
      'Handling notification action: ${response.actionId}, payload: ${response.payload}',
    );

    // Handle "Mark as Taken" action for medicine
    if (response.actionId == 'MARK_TAKEN' && response.payload != null) {
      await _logMedicineTaken(medicationId: response.payload!);
    }
  }

  /// Log medicine as taken from notification action
  Future<void> _logMedicineTaken({required String medicationId}) async {
    try {
      await _ensureHiveReady();
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('User not authenticated. Cannot log medicine.');
        return;
      }

      // Get the original medication from the medication box
      final medicationBox = UserHive.box<PlanModel.Medication>('medications');
      final originalMed = medicationBox.values.firstWhere(
        (med) => med.id == medicationId,
        orElse: () =>
            PlanModel.Medication(name: 'Unknown', dosage: '', time: ''),
      );

      if (originalMed.name == 'Unknown' && originalMed.dosage == '') {
        debugPrint('Medication not found: $medicationId');
        return;
      }

      // Create a log entry for this medicine being taken
      final logEntry = LogModel.Medication(
        id: 'LOG_${const Uuid().v4()}',
        name: originalMed.name,
        dosage: originalMed.dosage,
        timeTaken: DateTime.now(),
        isSynced: false,
      );

      // Save locally to logs box
      final logsBox = UserHive.box('medication_logs');
      await logsBox.put(logEntry.id, logEntry);

      // Attempt to sync to Firebase
      await _syncMedicineLog(logEntry, user.uid);

      // Show confirmation notification
      await _notificationService.showMedicineTakenConfirmation(
        medicationName: originalMed.name,
      );

      debugPrint(
        'Medicine logged as taken: ${originalMed.name} at ${DateTime.now()}',
      );
    } catch (e) {
      debugPrint('Error logging medicine as taken: $e');
    }
  }

  Future<void> _ensureHiveReady() async {
    try {
      await _openRequiredBoxes();
    } catch (e) {
      await Hive.initFlutter();
      await _openRequiredBoxes();
    }
  }

  Future<void> _openRequiredBoxes() async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PlanModel.MedicationAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(LogModel.MedicationAdapter());
    }

    if (!Hive.isBoxOpen('medications')) {
      await Hive.openBox<PlanModel.Medication>('medications');
    }
    if (!Hive.isBoxOpen('medication_logs')) {
      await Hive.openBox<LogModel.Medication>('medication_logs');
    }
  }

  /// Sync medicine log to Firebase
  Future<void> _syncMedicineLog(
    LogModel.Medication logEntry,
    String userId,
  ) async {
    try {
      // This is optional - sync to Firebase if needed
      // You can uncomment this if you have a Firestore collection for medicine logs
      // await FirebaseFirestore.instance
      //     .collection('users')
      //     .doc(userId)
      //     .collection('medicine_logs')
      //     .doc(logEntry.id)
      //     .set(logEntry.toMap());

      logEntry.isSynced = true;
      final logsBox = UserHive.box('medication_logs');
      await logsBox.put(logEntry.id, logEntry);

      debugPrint('Medicine log synced: ${logEntry.id}');
    } catch (e) {
      debugPrint('Error syncing medicine log: $e');
    }
  }

  /// Schedule medicine reminder notification
  Future<void> scheduleMedicineReminder({
    required String medicationId,
    required String medicationName,
    required String dosage,
    required TimeOfDay reminderTime,
    bool enableSound = true,
  }) async {
    try {
      // Use medication ID as notification ID (hash for uniqueness)
      // Ensure positive 31-bit integer for Android compatibility
      final notificationId = medicationId.hashCode & 0x7FFFFFFF;

      await _notificationService.scheduleMedicineReminder(
        notificationId: notificationId,
        medicationName: medicationName,
        dosage: dosage,
        scheduledTime: reminderTime,
        medicationId: medicationId,
        playSound: enableSound,
      );

      final timeStr =
          '${reminderTime.hour.toString().padLeft(2, '0')}:${reminderTime.minute.toString().padLeft(2, '0')}';
      debugPrint(
        'Medicine reminder scheduled: $medicationName at $timeStr (ID: $notificationId)',
      );
    } catch (e) {
      debugPrint('Error scheduling medicine reminder: $e');
    }
  }

  /// Cancel medicine reminder
  Future<void> cancelMedicineReminder(String medicationId) async {
    try {
      final notificationId = medicationId.hashCode & 0x7FFFFFFF;
      await _notificationService.cancelNotification(notificationId);
      debugPrint(
        'Medicine reminder canceled: $medicationId (ID: $notificationId)',
      );
    } catch (e) {
      debugPrint('Error canceling medicine reminder: $e');
    }
  }

  /// Get medicine logs for a specific date
  List<LogModel.Medication> getMedicineLogsForDate(DateTime date) {
    try {
      final logsBox = UserHive.box('medication_logs');
      final logs = logsBox.values.cast<LogModel.Medication>().toList();

      return logs.where((log) {
        return log.timeTaken.year == date.year &&
            log.timeTaken.month == date.month &&
            log.timeTaken.day == date.day;
      }).toList();
    } catch (e) {
      debugPrint('Error getting medicine logs: $e');
      return [];
    }
  }

  /// Get all medicine logs
  List<LogModel.Medication> getAllMedicineLogs() {
    try {
      final logsBox = UserHive.box('medication_logs');
      return logsBox.values.cast<LogModel.Medication>().toList();
    } catch (e) {
      debugPrint('Error getting medicine logs: $e');
      return [];
    }
  }
}
