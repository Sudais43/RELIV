import 'package:material_ui/material_ui.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../medication/data/models/medication_model.dart';
import '../../../../core/data/services/notification_service.dart';

class ReminderSetupSheet extends StatefulWidget {
  const ReminderSetupSheet({super.key});

  @override
  State<ReminderSetupSheet> createState() => _ReminderSetupSheetState();
}

class _ReminderSetupSheetState extends State<ReminderSetupSheet> {
  bool _playAlarmSound = true;
  final Set<String> _selectedMedicationIds =
      {}; // Using name + time as ID for now if ID is null
  List<Medication> _medications = [];

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  void _loadMedications() {
    final box = UserHive.box<Medication>('medications');
    final settingsBox = Hive.box('settings');

    setState(() {
      _medications = box.values.toList();

      // Load saved preferences
      _playAlarmSound = settingsBox.get('play_alarm_sound', defaultValue: true);

      final List<dynamic>? savedIds = settingsBox.get('enabled_reminder_ids');
      final currentIds = _medications.map((m) => _getMedId(m)).toSet();

      _selectedMedicationIds.clear();

      if (savedIds != null) {
        _selectedMedicationIds.addAll(savedIds.cast<String>());
      }

      // Remove selections for meds that no longer exist.
      _selectedMedicationIds.removeWhere((id) => !currentIds.contains(id));
    });
  }

  String _getMedId(Medication med) {
    // Fallback unique ID generation since medicineId might be null or shared
    return "${med.name}_${med.time}";
  }

  /// Generate a positive notification ID (FlutterLocalNotifications requires positive int)
  int _generateNotificationId(Medication med) {
    final hash = _getMedId(med).hashCode;
    // Ensure positive ID by taking absolute value
    return (hash < 0 ? -hash : hash) &
        0x7FFFFFFF; // Ensure it's positive and within int range
  }

  TimeOfDay? _parseTimeOfDay(String raw) {
    try {
      final parsed = DateFormat.jm().parseStrict(raw.trim());
      return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
    } catch (_) {}

    try {
      final parsed = DateFormat.Hm().parseStrict(raw.trim());
      return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
    } catch (_) {}

    final match = RegExp(r'(\d{1,2})\D+(\d{2})').firstMatch(raw);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '');
    if (hour == null || minute == null) return null;

    final lower = raw.toLowerCase();
    if (lower.contains('pm') && hour < 12) {
      hour += 12;
    }
    if (lower.contains('am') && hour == 12) {
      hour = 0;
    }

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> _saveReminders() async {
    final notificationService = NotificationService();
    final settingsBox = Hive.box('settings');

    // Request permissions first
    final granted = await notificationService.requestNotificationPermission();
    if (!granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permissions denied')),
        );
      }
      return;
    }
    final canSchedule = await notificationService.canScheduleExactAlarms();
    if (!canSchedule) {
      await notificationService.requestExactAlarmPermission();
    }

    // Persist settings
    await settingsBox.put('play_alarm_sound', _playAlarmSound);
    await settingsBox.put(
      'enabled_reminder_ids',
      _selectedMedicationIds.toList(),
    );
    await settingsBox.put(
      'known_reminder_ids',
      _medications.map((med) => _getMedId(med)).toList(),
    );

    int scheduledCount = 0;
    int cancelledCount = 0;

    for (var med in _medications) {
      final notificationId = _generateNotificationId(med);

      if (_selectedMedicationIds.contains(_getMedId(med))) {
        // Parse time
        final parsedTime = _parseTimeOfDay(med.time);
        if (parsedTime != null) {
          try {
            await notificationService.scheduleMedicineReminder(
              notificationId: notificationId,
              medicationName: med.name,
              dosage: med.dosage,
              scheduledTime: parsedTime,
              medicationId: med.id ?? 'unknown',
              playSound: _playAlarmSound,
            );
            scheduledCount++;
          } catch (e) {
            debugPrint('Error scheduling notification for ${med.name}: $e');
          }
        } else {
          debugPrint(
            'Skipping reminder for ${med.name}: invalid time "${med.time}"',
          );
        }
      } else {
        // Cancel if deselected
        await notificationService.cancelNotification(notificationId);
        cancelledCount++;
      }
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved: $scheduledCount reminders active, $cancelledCount disabled',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Set Up Reminders',
            style: AppTheme.header(context: context).copyWith(fontSize: 20),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose medications to receive alerts for',
            style: AppTheme.body(
              context: context,
            ).copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: 24),

          // Alarm Sound Toggle
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: palette.warning.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_active,
                    color: palette.warning,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alarm Sound',
                        style: AppTheme.subHeader(
                          context: context,
                        ).copyWith(fontSize: 16),
                      ),
                      Text(
                        'Play sound with notification',
                        style: AppTheme.body(
                          context: context,
                        ).copyWith(color: palette.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _playAlarmSound,
                  onChanged: (val) {
                    setState(() => _playAlarmSound = val);
                  },
                  activeTrackColor: palette.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Medication List
          Expanded(
            child: _medications.isEmpty
                ? Center(
                    child: Text(
                      'No medications added yet',
                      style: TextStyle(color: palette.textSecondary),
                    ),
                  )
                : ListView.builder(
                    itemCount: _medications.length,
                    itemBuilder: (context, index) {
                      final med = _medications[index];
                      final id = _getMedId(med);
                      final isSelected = _selectedMedicationIds.contains(id);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedMedicationIds.remove(id);
                              } else {
                                _selectedMedicationIds.add(id);
                              }
                            });
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? palette.primary
                                    : palette.surfaceVariant,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true) {
                                        _selectedMedicationIds.add(id);
                                      } else {
                                        _selectedMedicationIds.remove(id);
                                      }
                                    });
                                  },
                                  activeColor: palette.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        med.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        '${med.dosage} • ${_formatTimeStr(med.time)}',
                                        style: TextStyle(
                                          color: palette.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveReminders,
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.surface,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Save Reminders',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeStr(String raw) {
    final tod = _parseTimeOfDay(raw);
    if (tod == null) return raw;
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
