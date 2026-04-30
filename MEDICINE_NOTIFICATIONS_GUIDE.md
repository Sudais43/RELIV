/// MEDICINE NOTIFICATION SYSTEM - IMPLEMENTATION GUIDE
///
/// This document explains how to integrate medicine reminders with notifications.
///
/// ## Setup (Already Done in main.dart)
/// 1. ✓ NotificationService initialized
/// 2. ✓ MedicineNotificationHandler initialized
/// 3. ✓ Hive 'medication_logs' box opened
/// 4. ✓ Medication log adapter registered
///
/// ## Usage Examples
///
/// ### 1. Schedule a Medicine Reminder
/// ```dart
/// import 'core/services/medicine_notification_handler.dart';
///
/// final handler = MedicineNotificationHandler();
/// 
/// // Schedule a reminder for 9:00 AM
/// await handler.scheduleMedicineReminder(
///   medicationId: 'MED_12345',
///   medicationName: 'Aspirin',
///   dosage: '500mg',
///   reminderTime: TimeOfDay(hour: 9, minute: 0),
///   enableSound: true,
/// );
/// ```
///
/// ### 2. Cancel a Medicine Reminder
/// ```dart
/// final handler = MedicineNotificationHandler();
/// 
/// await handler.cancelMedicineReminder('MED_12345');
/// ```
///
/// ### 3. Get Medicine Logs
/// ```dart
/// final handler = MedicineNotificationHandler();
/// 
/// // Get today's logs
/// final todayLogs = handler.getMedicineLogsForDate(DateTime.now());
/// 
/// // Get all logs
/// final allLogs = handler.getAllMedicineLogs();
/// ```
///
/// ### 4. In UI - Schedule When Adding Medicine
/// ```dart
/// // In your medication creation/edit screen
/// Future<void> _addMedicineWithReminder() async {
///   final medication = // ... create medication
///   
///   // Add to provider
///   await Provider.of<MedsProvider>(context, listen: false)
///       .addMedication(medication);
///   
///   // Schedule reminder
///   final handler = MedicineNotificationHandler();
///   await handler.scheduleMedicineReminder(
///     medicationId: medication.id,
///     medicationName: medication.name,
///     dosage: medication.dosage,
///     reminderTime: TimeOfDay.fromString(medication.time),
///     enableSound: true,
///   );
/// }
/// ```
///
/// ## Notification Flow
///
/// 1. **User sees notification**: "💊 Time for your medicine - Aspirin - 500mg"
/// 2. **User taps "Mark as Taken"**: Notification action triggered
/// 3. **Handler creates log entry**: Saved to 'medication_logs' Hive box
/// 4. **Confirmation shown**: ✓ Marked as Taken - Aspirin recorded successfully
/// 5. **Optional Firebase sync**: Logs synced to Firestore
///
/// ## File Structure
/// - `core/services/notification_service.dart` - Base notification handling
/// - `core/services/medicine_notification_handler.dart` - Medicine-specific logic
/// - `features/logs/models/medication.dart` - Medicine log model
/// - `features/logs/repositories/meds_repository.dart` - Data access
///
/// ## Important Notes
///
/// ### Android Configuration (AndroidManifest.xml)
/// Ensure permissions are set:
/// ```xml
/// <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
/// ```
///
/// ### iOS Configuration (Info.plist)
/// Already configured via DarwinInitializationSettings
///
/// ### Build Runner
/// After modifying models, run:
/// ```bash
/// flutter pub run build_runner build --delete-conflicting-outputs
/// ```
///
/// ## Debugging
///
/// Check debug console for:
/// - `Scheduled medicine reminder: Aspirin (500mg) at 09:00`
/// - `Medicine marked as taken: MED_12345`
/// - `Medicine logged as taken: Aspirin at 2026-04-29 09:15:30.123456`
///
/// ## Features Implemented
///
/// ✓ Schedule daily medicine reminders
/// ✓ Show beautiful medicine notification with medicine details
/// ✓ Add "Mark as Taken" action button to notification
/// ✓ Handle action tap and log medicine automatically
/// ✓ Show confirmation notification when marked
/// ✓ Store logs locally in Hive
/// ✓ Optional Firebase sync
/// ✓ Query medicine logs by date
/// ✓ Cancel reminders
///
