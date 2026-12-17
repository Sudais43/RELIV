import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'water_intake_service.dart';

typedef NotificationCallback = Future<void> Function(NotificationResponse);

bool _isWaterLogResponse(NotificationResponse response) {
  final isAction =
      response.notificationResponseType ==
      NotificationResponseType.selectedNotificationAction;
  return response.actionId == NotificationService.waterLogActionId ||
      (isAction && response.payload == 'water');
}

// ✅ Move this OUTSIDE the class, at the top level of the file
@pragma('vm:entry-point')
Future<void> handleBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  debugPrint('Background notification response: ${response.actionId}');
  // Note: You CANNOT access NotificationService._instance here directly
  // in a background isolate. Keep this minimal.
  if (_isWaterLogResponse(response)) {
    await WaterIntakeService.addGlassInBackground();
  }
}

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static const String waterLogActionId = 'LOG_WATER';
  static const int _waterIntakeBaseId = 32000;
  static const int _waterStartHour = 9;
  static const int _waterEndHour = 21;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  NotificationCallback? _onNotificationTap;
  NotificationCallback? _onNotificationAction;

  // Register callbacks for notification interactions
  void setOnNotificationTap(NotificationCallback callback) {
    _onNotificationTap = callback;
  }

  void setOnNotificationAction(NotificationCallback callback) {
    _onNotificationAction = callback;
  }

  Future<void> init() async {
    if (_initialized) return;

    // Android init with action buttons
    const AndroidInitializationSettings androidInitSettings =
        AndroidInitializationSettings('@drawable/not_icon');

    // iOS/macOS init
    const DarwinInitializationSettings darwinInitSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: darwinInitSettings,
      macOS: darwinInitSettings,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _handleNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          handleBackgroundNotificationResponse,
    );

    // Timezone initialization for zoned scheduling
    try {
      tz.initializeTimeZones();
      final Object timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final String timezoneName = _resolveTimezoneName(timezoneInfo);
      try {
        tz.setLocalLocation(tz.getLocation(timezoneName));
      } catch (e) {
        // Fall back if the device timezone isn't in the tz database.
        debugPrint('Unknown timezone "$timezoneName", defaulting to UTC: $e');
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    } catch (e) {
      debugPrint('Timezone initialization error: $e');
    }

    // Android 13+ requires runtime permission for notifications
    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
      await _createAndroidChannels(androidPlugin);
    }

    // iOS/macOS permissions were requested via DarwinInitializationSettings

    _initialized = true;
  }

  Future<bool> canScheduleExactAlarms() async {
    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await androidPlugin?.canScheduleExactNotifications() ?? false;
    }
    return true;
  }

  // Call this before scheduling and guide the user if false:
  Future<void> requestExactAlarmPermission() async {
    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestExactAlarmsPermission();
    }
  }

  String _resolveTimezoneName(Object timezoneInfo) {
    if (timezoneInfo is String) {
      return timezoneInfo;
    }

    try {
      final dynamic dyn = timezoneInfo;
      final identifier = dyn.identifier;
      if (identifier is String) {
        return identifier;
      }
    } catch (e) {
      debugPrint('Failed to read timezone identifier: $e');
    }

    return 'UTC';
  }

  Future<bool> _ensureSchedulingReady() async {
    if (!_initialized) {
      await init();
    }

    if (!_isNotificationsEnabled()) {
      debugPrint('Notifications disabled. Skipping schedule.');
      return false;
    }

    final granted = await requestNotificationPermission();
    if (!granted) {
      debugPrint('Notification permission denied. Skipping schedule.');
      return false;
    }

    if (Platform.isAndroid) {
      final canSchedule = await canScheduleExactAlarms();
      if (!canSchedule) {
        await requestExactAlarmPermission();
      }
    }

    return true;
  }

  bool _isNotificationsEnabled() {
    try {
      if (Hive.isBoxOpen('settings')) {
        return Hive.box(
              'settings',
            ).get('notifications_enabled', defaultValue: true) ==
            true;
      }
    } catch (e) {
      debugPrint('Notification setting read failed: $e');
    }
    return true;
  }

  Future<void> _createAndroidChannels(
    AndroidFlutterLocalNotificationsPlugin? androidPlugin,
  ) async {
    if (androidPlugin == null) return;

    const channels = <AndroidNotificationChannel>[
      AndroidNotificationChannel(
        'reliv_alarm_channel',
        'Medication Alarms',
        description: 'High priority notifications with sound',
        importance: Importance.max,
      ),
      AndroidNotificationChannel(
        'reliv_silent_channel',
        'Silent Reminders',
        description: 'Silent notifications',
        importance: Importance.low,
      ),
      AndroidNotificationChannel(
        'reliv_medicine_channel',
        'Medicine Reminders',
        description: 'High priority medicine reminders with sound',
        importance: Importance.max,
      ),
      AndroidNotificationChannel(
        'reliv_medicine_silent_channel',
        'Silent Medicine Reminders',
        description: 'Silent medicine reminders',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        'reliv_confirmation_channel',
        'Confirmations',
        description: 'Confirmation notifications',
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        'reliv_default_channel',
        'General',
        description: 'General notifications',
        importance: Importance.defaultImportance,
      ),
      AndroidNotificationChannel(
        'reliv_water_channel',
        'Water Intake Reminders',
        description: 'Hourly water intake reminders',
        importance: Importance.high,
      ),
    ];

    for (final channel in channels) {
      await androidPlugin.createNotificationChannel(channel);
    }
  }

  bool _isExactAlarmPermissionError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('exact') && text.contains('alarm');
  }

  Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    } on PlatformException catch (e) {
      if (Platform.isAndroid && _isExactAlarmPermissionError(e)) {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: matchDateTimeComponents,
          payload: payload,
        );
        return;
      }
      rethrow;
    }
  }

  // Handle notification responses (tap or action button)
  @pragma('vm:entry-point')
  Future<void> _handleNotificationResponse(
    NotificationResponse response,
  ) async {
    debugPrint('Notification response action: ${response.actionId}');
    debugPrint('Notification response payload: ${response.payload}');

    if (_isWaterLogResponse(response)) {
      await WaterIntakeService.addGlass();
      return;
    }

    if (response.actionId != null) {
      if (_instance._onNotificationAction != null) {
        await _instance._onNotificationAction!(response);
      }
    } else {
      if (_instance._onNotificationTap != null) {
        await _instance._onNotificationTap!(response);
      }
    }
  }

  Future<bool> requestNotificationPermission() async {
    if (!kIsWeb && Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final result = await androidPlugin?.requestNotificationsPermission();
      return result ?? true; // On older Android versions this may be null
    }

    if (Platform.isIOS) {
      final iOSPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final result = await iOSPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return result ?? false;
    }

    // if (!kIsWeb && Platform.isMacOS) {
    //   final macPlugin = _plugin
    //       .resolvePlatformSpecificImplementation<
    //         MacOSFlutterLocalNotificationsPlugin
    //       >();
    //   final result = await macPlugin?.requestPermissions(
    //     alert: true,
    //     badge: true,
    //     sound: true,
    //   );
    //   return result ?? false;
    // }

    return true; // Web or other platforms
  }

  Future<void> scheduleDailyCheckIn({bool skipToday = false}) async {
    if (!_initialized) {
      await init();
    }

    if (!_isNotificationsEnabled()) {
      debugPrint('Notifications disabled. Skipping daily check-in schedule.');
      return;
    }

    final now = tz.TZDateTime.now(tz.local);
    var schedule = tz.TZDateTime(tz.local, now.year, now.month, now.day, 12, 0);
    // var schedule = now.add(const Duration(minutes: 3));

    if (skipToday) {
      schedule = schedule.add(const Duration(days: 1));
    } else if (schedule.isBefore(now)) {
      schedule = schedule.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'reliv_daily_checkin',
          'Daily Check-In',
          channelDescription: 'Remind you to check your health status',
          importance: Importance.max,
          priority: Priority.max,
          channelShowBadge: true,
          playSound: true,
        );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    const int dailyCheckInId = 9999;

    await _plugin.zonedSchedule(
      id: dailyCheckInId,
      title: 'Good Afternoon ☀️',
      body:
          "You haven't checked in today. Open Reliv to see your daily health plan",
      scheduledDate: schedule,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    debugPrint(
      "Daily check-in scheduled for $schedule (skipToday: $skipToday)",
    );
  }

  Future<void> cancelDailyCheckIn() async {
    try {
      const int dailyCheckInId = 9999;
      await _plugin.cancel(id: dailyCheckInId);
      debugPrint("Daily check-in cancelled (App was opened)");
    } catch (e) {
      debugPrint("Daily check-in cancellation failed: $e");
    }
  }

  Future<void> scheduleMedicineReminder({
    required int notificationId,
    required String medicationName,
    required String dosage,
    required TimeOfDay scheduledTime,
    required String medicationId,
    bool playSound = true,
  }) async {
    if (!await _ensureSchedulingReady()) return;
    final now = DateTime.now();
    var scheduled = DateTime(
      now.year,
      now.month,
      now.day,
      scheduledTime.hour,
      scheduledTime.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final tzScheduled = tz.TZDateTime.from(scheduled, tz.local);

    // Create action for marking medicine as taken
    const markAsTakenAction = AndroidNotificationAction(
      'MARK_TAKEN',
      'Mark as Taken',
      titleColor: Colors.green,
    );

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          playSound
              ? 'reliv_medicine_channel'
              : 'reliv_medicine_silent_channel',
          playSound ? 'Medicine Reminders' : 'Silent Medicine Reminders',
          channelDescription: playSound
              ? 'High priority medicine reminders with sound'
              : 'Silent medicine reminders',
          importance: playSound ? Importance.max : Importance.high,
          priority: playSound ? Priority.high : Priority.high,
          playSound: playSound,
          enableVibration: playSound,
          actions: [markAsTakenAction],
          autoCancel: true,
        );

    final DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentSound: playSound,
      threadIdentifier: 'medicine_reminders',
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    await _zonedScheduleWithFallback(
      id: notificationId,
      title: '💊 Time for your medicine',
      body: '$medicationName - $dosage',
      scheduledDate: tzScheduled,
      notificationDetails: details,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
      payload: medicationId,
    );

    final timeStr =
        '${scheduledTime.hourOfPeriod}:${scheduledTime.minute.toString().padLeft(2, '0')} ${scheduledTime.period == DayPeriod.am ? 'AM' : 'PM'}';
    debugPrint(
      'Scheduled medicine reminder: $medicationName ($dosage) at $timeStr',
    );
  }

  Future<void> scheduleWaterIntakeReminders({
    int startHour = _waterStartHour,
    int endHour = _waterEndHour,
  }) async {
    if (!await _ensureSchedulingReady()) return;

    // Clear existing water reminders so action settings are updated.
    await cancelWaterIntakeReminders(startHour: startHour, endHour: endHour);

    final now = DateTime.now();

    const logWaterAction = AndroidNotificationAction(
      waterLogActionId,
      'Log Water',
      showsUserInterface: false,
      cancelNotification: true,
    );

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'reliv_water_channel',
          'Water Intake Reminders',
          channelDescription: 'Hourly water intake reminders',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          actions: [logWaterAction],
          autoCancel: true,
        );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    for (var hour = startHour; hour <= endHour; hour++) {
      var scheduled = DateTime(now.year, now.month, now.day, hour, 0);

      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final tzScheduled = tz.TZDateTime.from(scheduled, tz.local);
      final notificationId = _waterIntakeBaseId + hour;

      await _zonedScheduleWithFallback(
        id: notificationId,
        title: 'Time to drink water',
        body: 'Stay hydrated. Tap to log a glass.',
        scheduledDate: tzScheduled,
        notificationDetails: details,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'water',
      );
    }
  }

  Future<void> cancelWaterIntakeReminders({
    int startHour = _waterStartHour,
    int endHour = _waterEndHour,
  }) async {
    for (var hour = startHour; hour <= endHour; hour++) {
      await cancelNotification(_waterIntakeBaseId + hour);
    }
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay scheduledTime,
    bool playSound = true,
  }) async {
    // Ensure ID is positive
    if (id < 0) {
      throw ArgumentError('Notification ID must be positive. Got: $id');
    }

    if (!await _ensureSchedulingReady()) return;

    try {
      final now = DateTime.now();
      var scheduled = DateTime(
        now.year,
        now.month,
        now.day,
        scheduledTime.hour,
        scheduledTime.minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final tzScheduled = tz.TZDateTime.from(scheduled, tz.local);

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            playSound ? 'reliv_alarm_channel' : 'reliv_silent_channel',
            playSound ? 'Medication Alarms' : 'Silent Reminders',
            channelDescription: playSound
                ? 'High priority notifications with sound'
                : 'Silent notifications',
            importance: playSound ? Importance.max : Importance.low,
            priority: playSound ? Priority.high : Priority.low,
            playSound: playSound,
            enableVibration: playSound,
          );

      final DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
        presentSound: playSound,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );

      await _zonedScheduleWithFallback(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzScheduled,
        notificationDetails: details,
        matchDateTimeComponents: DateTimeComponents.time, // repeat daily
        payload: id.toString(),
      );

      final timeStr =
          '${scheduledTime.hourOfPeriod}:${scheduledTime.minute.toString().padLeft(2, '0')} ${scheduledTime.period == DayPeriod.am ? 'AM' : 'PM'}';
      debugPrint(
        'Successfully scheduled notification (ID: $id) for "$title" at $timeStr',
      );
    } catch (e, stackTrace) {
      debugPrint(
        'ERROR scheduling notification (ID: $id): $e\nStackTrace: $stackTrace',
      );
      rethrow;
    }
  }

  Future<void> cancelNotification(int id) async {
    if (id < 0) {
      debugPrint(
        'WARNING: Attempted to cancel notification with negative ID: $id',
      );
      return;
    }

    try {
      await _plugin.cancel(id: id);
      debugPrint('Successfully cancelled notification ID: $id');
    } catch (e) {
      debugPrint('ERROR cancelling notification ID $id: $e');
    }
  }

  Future<void> cancelAllMedicineNotifications() async {
    await _plugin.cancelAll();
  }

  /// Show confirmation that medicine was marked as taken
  Future<void> showMedicineTakenConfirmation({
    required String medicationName,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'reliv_confirmation_channel',
          'Confirmations',
          channelDescription: 'Confirmation notifications',
          importance: Importance.high,
          priority: Priority.high,
          playSound: false,
          enableVibration: true,
          color: Color.fromARGB(255, 76, 175, 80), // Green
        );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails();

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '✓ Marked as Taken',
      body: '$medicationName recorded successfully',
      notificationDetails: details,
    );
  }

  /// Handle medicine taken action - returns medication ID
  Future<String?> handleMedicineTakenAction(
    NotificationResponse response,
  ) async {
    if (response.actionId == 'MARK_TAKEN') {
      final medicationId = response.payload;
      if (medicationId != null && medicationId.isNotEmpty) {
        debugPrint('Medicine marked as taken: $medicationId');
        return medicationId;
      }
    }
    return null;
  }
}
