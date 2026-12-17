import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:reliv/core/presentation/widgets/app_alert_box.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/data/services/medicine_service.dart';
import '../../../medication/data/models/medication_model.dart';
import '../../data/models/medication.dart' as LogModel;
import '../provider/meds_provider.dart';

class AddMedicineSheet extends StatefulWidget {
  const AddMedicineSheet({super.key});

  @override
  State<AddMedicineSheet> createState() => _AddMedicineSheetState();
}

class _AddMedicineSheetState extends State<AddMedicineSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _timeController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _durationController = TextEditingController();

  List<Map<String, dynamic>> _filteredMedicines = [];
  bool _isSearching = false;
  String? _selectedMedicineId;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isScheduled = true;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _preloadMedicines();
    _timeController.text = "09:00"; // Default
    _durationController.text = "7"; // Default duration (days)
  }

  Future<void> _preloadMedicines() async {
    await MedicineService.instance.initialize();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _filterMedicines(String query) async {
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() {
        _filteredMedicines = [];
        _isSearching = false;
      });
      return;
    }

    final searchToken = query.trim();
    _debounceTimer = Timer(const Duration(milliseconds: 120), () async {
      if (!mounted) return;
      setState(() {
        _isSearching = true;
      });

      final results = await MedicineService.instance.search(query, limit: 20);
      if (!mounted) return;

      // Ignore stale async responses when user has already typed a new query.
      if (_nameController.text.trim() != searchToken) {
        return;
      }

      setState(() {
        _filteredMedicines = results;
        _isSearching = false;
      });
    });
  }

  void _selectMedicine(Map<String, dynamic> med) {
    final commonName = (med['commonName'] ?? '').toString();
    final brandName = (med['brandName'] ?? '').toString();
    _nameController.text = commonName.isNotEmpty ? commonName : brandName;
    _selectedMedicineId = (med['id'] ?? '').toString();

    final extractedDosage = _resolveDosage(med);
    if (extractedDosage.isNotEmpty) {
      _dosageController.text = extractedDosage;
    }

    final instructions = (med['instructions'] ?? '').toString().trim();
    if (instructions.isNotEmpty) {
      _instructionsController.text = instructions;
    }

    setState(() {
      _isSearching = false;
      _filteredMedicines = [];
    });
    FocusScope.of(context).unfocus();
  }

  String _resolveDosage(Map<String, dynamic> med) {
    final direct = (med['dosage'] ?? '').toString().trim();
    if (direct.isNotEmpty && direct.toLowerCase() != 'null') {
      return direct;
    }

    final generic = (med['genericName'] ?? '').toString();
    if (generic.isEmpty) {
      return '';
    }

    final parenMatch = RegExp(r'\(([^)]+)\)').firstMatch(generic);
    if (parenMatch != null) {
      return parenMatch.group(1)?.trim() ?? '';
    }

    final mgMatch = RegExp(
      r'(\d+\s*mg[^,]*)',
      caseSensitive: false,
    ).firstMatch(generic);
    return mgMatch?.group(1)?.trim() ?? '';
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        final hour = picked.hour.toString().padLeft(2, '0');
        final minute = picked.minute.toString().padLeft(2, '0');
        _timeController.text = "$hour:$minute";
      });
    }
  }

  TimeOfDay? _parseTimeOfDay(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  DateTime _resolveLogTime() {
    final parsed = _parseTimeOfDay(_timeController.text);
    final now = DateTime.now();
    if (parsed == null) return now;
    return DateTime(now.year, now.month, now.day, parsed.hour, parsed.minute);
  }

  Future<void> _saveOneTimeLog() async {
    if (!Hive.isBoxOpen('medication_logs')) {
      await Hive.openBox<LogModel.Medication>('medication_logs');
    }

    final logEntry = LogModel.Medication(
      name: _nameController.text,
      dosage: _dosageController.text,
      timeTaken: _resolveLogTime(),
    );

    final logsBox = UserHive.box<LogModel.Medication>('medication_logs');
    await logsBox.put(logEntry.id, logEntry);
  }

  Future<void> _saveMedicine() async {
    if (_isSaving) {
      return;
    }
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      try {
        if (_isScheduled) {
          final durationDays = int.tryParse(_durationController.text.trim());
          final newMed = Medication(
            name: _nameController.text,
            dosage: _dosageController.text,
            time: _timeController.text,
            medicineId: _selectedMedicineId,
            instructions: _instructionsController.text,
            startDate: DateTime.now(),
            durationDays: durationDays,
            isScheduled: true,
          );

          await context.read<MedsProvider>().addMedication(newMed);
          if (mounted) {
            Navigator.pop(context);
            AppAlertBox.showSuccessDialog(
              context,
              title: "Medicine scheduled",
              message: "${newMed.name} is scheduled daily at ${newMed.time}.",
            );
          }
        } else {
          final oneTimeMed = Medication(
            name: _nameController.text,
            dosage: _dosageController.text,
            time: _timeController.text,
            medicineId: _selectedMedicineId,
            instructions: _instructionsController.text,
            startDate: _resolveLogTime(),
            isScheduled: false,
          );

          await context.read<MedsProvider>().addMedication(oneTimeMed);
          await _saveOneTimeLog();
          if (mounted) {
            Navigator.pop(context);
            AppAlertBox.showSuccessDialog(
              context,
              title: "Medicine logged",
              message:
                  "${_nameController.text} has been logged for today and will be removed tomorrow.",
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error adding medicine: $e')));
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _dosageController.dispose();
    _timeController.dispose();
    _instructionsController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          // Handle bar
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      'Add Medicine',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Search or enter details manually',
                      style: TextStyle(
                        fontSize: 14,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Schedule Toggle
                    SwitchListTile.adaptive(
                      value: _isScheduled,
                      onChanged: (value) {
                        setState(() {
                          _isScheduled = value;
                        });
                      },
                      title: Text(
                        _isScheduled
                            ? 'Schedule daily reminder'
                            : 'Log as one-time dose',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        _isScheduled
                            ? 'Adds this medicine to your daily schedule.'
                            : 'Logs a single dose for today only.',
                        style: TextStyle(color: palette.textSecondary),
                      ),
                      activeColor: palette.primary,
                      contentPadding: EdgeInsets.zero,
                    ),

                    const SizedBox(height: 16),

                    // Name Input with Search
                    TextFormField(
                      controller: _nameController,
                      onChanged: _filterMedicines,
                      decoration: InputDecoration(
                        labelText: 'Medicine Name',
                        hintText: 'e.g., Panadol',
                        prefixIcon: Icon(
                          Icons.medication,
                          color: palette.textTertiary,
                        ),
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: _isSearching
                            ? IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _nameController.clear();
                                  _filterMedicines('');
                                },
                              )
                            : null,
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter medicine name'
                          : null,
                    ),

                    if (_isLoading)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          backgroundColor: palette.surfaceVariant.withValues(
                            alpha: 0.4,
                          ),
                          color: palette.primary,
                        ),
                      ),

                    // Search Results List
                    if (_filteredMedicines.isNotEmpty)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: palette.surfaceVariant),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _filteredMedicines.length,
                          separatorBuilder: (context, index) =>
                              Divider(height: 1, color: palette.surfaceVariant),
                          itemBuilder: (context, index) {
                            final med = _filteredMedicines[index];
                            final commonName =
                                (med['commonName'] ?? med['brandName'] ?? '')
                                    .toString();
                            final genericName = (med['genericName'] ?? '')
                                .toString();
                            final company = (med['company'] ?? '').toString();
                            final subtitleParts = [
                              genericName,
                              company,
                            ].where((value) => value.isNotEmpty).toList();
                            final subtitle = subtitleParts.join(' | ');
                            return ListTile(
                              title: Text(
                                commonName,
                                style: TextStyle(color: palette.textPrimary),
                              ),
                              subtitle: Text(
                                subtitle,
                                style: TextStyle(
                                  color: palette.textSecondary,
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _selectMedicine(med),
                            );
                          },
                        ),
                      ),

                    if (_isScheduled) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Duration (days)',
                          hintText: 'e.g., 7',
                          prefixIcon: Icon(
                            Icons.calendar_today,
                            color: palette.textTertiary,
                          ),
                          filled: true,
                          fillColor: palette.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (!_isScheduled) return null;
                          if (value == null || value.trim().isEmpty) {
                            return 'Required';
                          }
                          final parsed = int.tryParse(value.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter valid days';
                          }
                          return null;
                        },
                      ),
                    ],

                    SizedBox(height: 16),

                    // Dosage
                    TextFormField(
                      controller: _dosageController,
                      decoration: InputDecoration(
                        labelText: 'Dosage',
                        hintText: 'e.g., 500mg',
                        prefixIcon: Icon(
                          Icons.scale,
                          color: palette.textTertiary,
                        ),
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),

                    const SizedBox(height: 16),

                    // Time
                    TextFormField(
                      controller: _timeController,
                      readOnly: true,
                      onTap: () => _selectTime(context),
                      decoration: InputDecoration(
                        labelText: _isScheduled
                            ? 'Reminder Time'
                            : 'Time Taken',
                        prefixIcon: Icon(
                          Icons.access_time,
                          color: palette.textTertiary,
                        ),
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Instructions
                    TextFormField(
                      controller: _instructionsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Instructions / Notes',
                        hintText: 'e.g., Take after food',
                        prefixIcon: Icon(
                          Icons.notes,
                          color: palette.textTertiary,
                        ),
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveMedicine,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2962FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Text(
                                'Add Medicine',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
