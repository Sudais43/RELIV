import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../../../core/data/services/notification_service.dart';
import '../../../logs/presentation/provider/meds_provider.dart';
import '../../data/models/medication_model.dart';

class AddMedicationScreen extends StatefulWidget {
  final String? initialMedicationName;
  final String? initialDosage;
  final Medication? existingMedication;

  const AddMedicationScreen({
    super.key,
    this.initialMedicationName,
    this.initialDosage,
    this.existingMedication,
  });

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    // Pre-fill medication name if provided (from OCR scan)
    if (widget.initialMedicationName != null) {
      _nameController.text = widget.initialMedicationName!;
    }
    if (widget.initialDosage != null && widget.initialDosage!.isNotEmpty) {
      _dosageController.text = widget.initialDosage!;
    }
    // Pre-fill existing medication data if editing
    if (widget.existingMedication != null) {
      _nameController.text = widget.existingMedication!.name;
      _dosageController.text = widget.existingMedication!.dosage;
      // Parse time from existing medication
      final parsedTime = _parseTimeOfDay(widget.existingMedication!.time);
      if (parsedTime != null) {
        _selectedTime = parsedTime;
      }
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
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

  void _saveMedication() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Please enter medication name"),
          backgroundColor: AppTheme.colors(context).error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    final medsProvider = context.read<MedsProvider>();

    // Create/Update medication object
    final medToSave = Medication(
      id: widget.existingMedication?.id, // Keep same ID if editing
      name: _nameController.text,
      dosage: _dosageController.text.isEmpty
          ? '1 pill'
          : _dosageController.text,
      time: _formatTimeOfDay(_selectedTime),
      isSynced: widget.existingMedication?.isSynced ?? false,
      startDate: widget.existingMedication?.startDate ?? DateTime.now(),
    );

    try {
      // Use MedsProvider for both adding and updating
      // addMedication in our provider uses _repository.saveMedicationLocally(med) which is put(med.id, med)
      // This works for both new (new UUID) and existing (same ID)
      await medsProvider.addMedication(medToSave);

      // Schedule Notification
      bool notificationScheduled = true;
      try {
        // Generate positive notification ID
        int notificationId = medToSave.id.hashCode;
        if (notificationId < 0) {
          notificationId = -notificationId;
        }
        notificationId =
            notificationId &
            0x7FFFFFFF; // Ensure it's positive and within range

        await NotificationService().scheduleNotification(
          id: notificationId,
          title: "Time for your meds!",
          body: "Take ${medToSave.name} (${medToSave.dosage})",
          scheduledTime: _selectedTime,
        );
      } catch (e) {
        notificationScheduled = false;
        debugPrint('⚠️ Failed to schedule notification: $e');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingMedication != null
                  ? "✅ Medication updated!"
                  : (notificationScheduled
                        ? "✅ Medication added & Reminder set!"
                        : "✅ Medication added (Check alarm permissions)"),
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving medication: $e')));
      }
    }
  }

  Future<void> _pickTime() async {
    final palette = AppTheme.colors(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: palette.primary,
              onSurface: palette.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingMedication != null
              ? "Edit Medication"
              : "Add Medication",
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Icon
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: palette.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.medication,
                        size: 64,
                        color: palette.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.existingMedication != null
                          ? 'Edit Medication'
                          : 'Add Medication',
                      style: AppTheme.header(
                        context: context,
                      ).copyWith(fontSize: 28, color: palette.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.existingMedication != null
                          ? 'Update your medication details'
                          : 'Set a reminder to never miss a dose',
                      style: AppTheme.body(
                        context: context,
                      ).copyWith(color: palette.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Form in GlassCard
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 100),
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Medication Name Input
                      Text(
                        'Medication Name',
                        style: AppTheme.subHeader(
                          context: context,
                        ).copyWith(fontSize: 16, color: palette.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameController,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'e.g., Panadol, Aspirin',
                          prefixIcon: Icon(
                            Icons.medication_liquid,
                            color: palette.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: palette.surfaceVariant,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: palette.surfaceVariant,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: palette.primary,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: palette.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        style: AppTheme.body(
                          context: context,
                        ).copyWith(fontSize: 16, color: palette.textPrimary),
                      ),

                      const SizedBox(height: 24),

                      // Dosage Input
                      Text(
                        'Dosage',
                        style: AppTheme.subHeader(
                          context: context,
                        ).copyWith(fontSize: 16, color: palette.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _dosageController,
                        decoration: InputDecoration(
                          hintText: 'e.g., 500mg, 2 tablets',
                          prefixIcon: Icon(
                            Icons.medical_information,
                            color: palette.primary,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: palette.surfaceVariant,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: palette.surfaceVariant,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: palette.primary,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: palette.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        style: AppTheme.body(
                          context: context,
                        ).copyWith(fontSize: 16, color: palette.textPrimary),
                      ),

                      const SizedBox(height: 24),

                      // Time Picker Row
                      Text(
                        'Reminder Time',
                        style: AppTheme.subHeader(
                          context: context,
                        ).copyWith(fontSize: 16, color: palette.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: palette.surfaceVariant,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: palette.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.access_time,
                                  color: palette.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daily Reminder',
                                      style: AppTheme.body(context: context)
                                          .copyWith(
                                            fontSize: 13,
                                            color: palette.textSecondary,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatTimeOfDay(_selectedTime),
                                      style:
                                          AppTheme.subHeader(
                                            context: context,
                                          ).copyWith(
                                            fontSize: 20,
                                            color: palette.primary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: palette.textSecondary.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 200),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveMedication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Save Medication',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }
}
