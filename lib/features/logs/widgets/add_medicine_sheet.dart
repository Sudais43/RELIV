import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../medication/models/medication_model.dart';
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

  List<dynamic> _allMedicines = [];
  List<dynamic> _filteredMedicines = [];
  bool _isSearching = false;
  String? _selectedMedicineId;

  @override
  void initState() {
    super.initState();
    _loadMedicinesData();
    _timeController.text = "09:00"; // Default
  }

  Future<void> _loadMedicinesData() async {
    try {
      final String response = await rootBundle.loadString('lib/sample_data/medicines_total.json');
      final data = json.decode(response);
      setState(() {
        if (data is Map<String, dynamic>) {
          _allMedicines = (data['medicines'] as List<dynamic>? ?? []);
        } else if (data is List<dynamic>) {
          _allMedicines = data;
        } else {
          _allMedicines = [];
        }
      });
    } catch (e) {
      debugPrint('Error loading medicines_total.json: $e');
    }
  }

  void _filterMedicines(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredMedicines = [];
        _isSearching = false;
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _filteredMedicines = _allMedicines.where((med) {
        final name = (med['common_name'] ?? med['brand_name'] ?? '').toString().toLowerCase();
        final generic = (med['generic_name'] ?? '').toString().toLowerCase();
        final company = (med['company'] ?? '').toString().toLowerCase();
        final q = query.toLowerCase();
        return name.contains(q) || generic.contains(q) || company.contains(q);
      }).toList();
    });
  }

  void _selectMedicine(dynamic med) {
    _nameController.text = (med['common_name'] ?? med['brand_name'] ?? '').toString();
    _selectedMedicineId = (med['medication_id'] ?? med['id'])?.toString();
    
    setState(() {
      _isSearching = false;
      _filteredMedicines = [];
    });
    FocusScope.of(context).unfocus();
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

  Future<void> _saveMedicine() async {
    if (_formKey.currentState!.validate()) {
      final newMed = Medication(
        name: _nameController.text,
        dosage: _dosageController.text,
        time: _timeController.text,
        medicineId: _selectedMedicineId,
        instructions: _instructionsController.text,
      );

      try {
        await context.read<MedsProvider>().addMedication(newMed);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Medicine added successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error adding medicine: $e')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _timeController.dispose();
    _instructionsController.dispose();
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

                    // Name Input with Search
                    TextFormField(
                      controller: _nameController,
                      onChanged: _filterMedicines,
                      decoration: InputDecoration(
                        labelText: 'Medicine Name',
                        hintText: 'e.g., Panadol',
                        prefixIcon: Icon(Icons.medication, color: palette.textTertiary),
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
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please enter medicine name' : null,
                    ),
                    
                    // Search Results List
                    if (_isSearching && _filteredMedicines.isNotEmpty)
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
                          separatorBuilder: (context, index) => Divider(height: 1, color: palette.surfaceVariant),
                          itemBuilder: (context, index) {
                            final med = _filteredMedicines[index];
                            final commonName = (med['common_name'] ?? med['brand_name'] ?? '').toString();
                            final genericName = (med['generic_name'] ?? '').toString();
                            final company = (med['company'] ?? '').toString();
                            final subtitleParts = [genericName, company].where((value) => value.isNotEmpty).toList();
                            final subtitle = subtitleParts.join(' | ');
                            return ListTile(
                              title: Text(commonName, style: TextStyle(color: palette.textPrimary)),
                              subtitle: Text(
                                subtitle,
                                style: TextStyle(color: palette.textSecondary, fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _selectMedicine(med),
                            );
                          },
                        ),
                      ),
                    
                    const SizedBox(height: 16),

                    // Dosage
                    TextFormField(
                      controller: _dosageController,
                      decoration: InputDecoration(
                        labelText: 'Dosage',
                        hintText: 'e.g., 500mg',
                        prefixIcon: Icon(Icons.scale, color: palette.textTertiary),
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
                        labelText: 'Time',
                        prefixIcon: Icon(Icons.access_time, color: palette.textTertiary),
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
                        prefixIcon: Icon(Icons.notes, color: palette.textTertiary),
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
                        onPressed: _saveMedicine,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2962FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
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
