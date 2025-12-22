import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../medication/models/medication_model.dart';
import '../../../core/services/notification_service.dart';

class ReminderSetupSheet extends StatefulWidget {
  const ReminderSetupSheet({super.key});

  @override
  State<ReminderSetupSheet> createState() => _ReminderSetupSheetState();
}

class _ReminderSetupSheetState extends State<ReminderSetupSheet> {
  bool _playAlarmSound = true;
  final Set<String> _selectedMedicationIds = {}; // Using name + time as ID for now if ID is null
  List<Medication> _medications = [];

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  void _loadMedications() {
    final box = Hive.box<Medication>('medications');
    setState(() {
      _medications = box.values.toList();
      // Select all by default
      _selectedMedicationIds.addAll(
        _medications.map((m) => _getMedId(m)),
      );
    });
  }

  String _getMedId(Medication med) {
    // Fallback unique ID generation since medicineId might be null or shared
    return "${med.name}_${med.time}";
  }

  Future<void> _saveReminders() async {
    final notificationService = NotificationService();
    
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

    int scheduledCount = 0;

    for (var med in _medications) {
      if (_selectedMedicationIds.contains(_getMedId(med))) {
        // Parse time
        final parts = med.time.split(':');
        if (parts.length == 2) {
          final hour = int.tryParse(parts[0]);
          final minute = int.tryParse(parts[1]);

          if (hour != null && minute != null) {
            // Generate a unique integer ID for the notification
            final notificationId = _getMedId(med).hashCode;
            
            await notificationService.scheduleNotification(
              id: notificationId,
              title: 'Time for ${med.name}',
              body: med.instructions ?? 'Take your medication now',
              scheduledTime: TimeOfDay(hour: hour, minute: minute),
              playSound: _playAlarmSound,
            );
            scheduledCount++;
          }
        }
      } else {
        // Cancel if deselected
        final notificationId = _getMedId(med).hashCode;
        await notificationService.cancelNotification(notificationId);
      }
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scheduled $scheduledCount reminders')),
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
                color: Colors.grey.withValues(alpha: 0.3),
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
            style: AppTheme.body(context: context).copyWith(
              color: palette.textSecondary,
            ),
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
                    color: Colors.orange.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_active, color: Colors.orange),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alarm Sound',
                        style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
                      ),
                      Text(
                        'Play sound with notification',
                        style: AppTheme.body(context: context).copyWith(
                          color: palette.textSecondary,
                          fontSize: 12,
                        ),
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
                                color: isSelected ? palette.primary : palette.border,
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        med.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        '${med.dosage} • ${med.time}',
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
                foregroundColor: Colors.white,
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
}
