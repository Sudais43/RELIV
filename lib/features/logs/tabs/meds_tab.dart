import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../medication/models/medication_model.dart';
import '../widgets/medication_card.dart';
import '../widgets/add_prescription_sheet.dart';
import '../widgets/add_medicine_sheet.dart';
import '../widgets/reminder_setup_sheet.dart';

class MedsTab extends StatelessWidget {
  const MedsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      // Removed FAB as per screenshot design (Add button is in header)
      body: CustomScrollView(
        slivers: [
          // 1. Header Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prescriptions',
                        style: AppTheme.header(context: context).copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your medications',
                        style: AppTheme.body(context: context).copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  // Add Button (Blue Circle)
                  InkWell(
                    onTap: () => _showAddOptions(context, palette),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 28),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Medication List
          ValueListenableBuilder(
            valueListenable: Hive.box<Medication>('medications').listenable(),
            builder: (context, Box<Medication> box, _) {
              // Mock Data for Demo if Empty
              if (box.isEmpty) {
                return SliverList(
                  delegate: SliverChildListDelegate([
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: MedicationCard(
                        medication: Medication(name: 'Amoxicillin', dosage: '500mg', time: '08:00'),
                        prescriber: 'Dr. Emily Chen',
                        startDate: '2025-12-20',
                        refills: '1',
                        instructions: 'Take with food every 8 hours',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: MedicationCard(
                        medication: Medication(name: 'Lisinopril', dosage: '10mg', time: '09:00'),
                        prescriber: 'Dr. Mark Smith',
                        startDate: '2025-11-15',
                        refills: '3',
                        instructions: 'Take once daily in the morning',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: MedicationCard(
                        medication: Medication(name: 'Atorvastatin', dosage: '20mg', time: '20:00'),
                        prescriber: 'Dr. Sarah Johnson',
                        startDate: '2025-10-01',
                        refills: '2',
                        instructions: 'Take once daily at bedtime',
                      ),
                    ),
                    // Reminder Card at the bottom
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: _buildReminderCard(context, palette),
                    ),
                  ]),
                );
              }

              final medications = box.values.toList();

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == medications.length) {
                      // 3. Bottom CTA - Reminder Card
                      return Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: _buildReminderCard(context, palette),
                      );
                    }
                    
                    final med = medications[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: MedicationCard(medication: med),
                    );
                  },
                  childCount: medications.length + 1, // +1 for the reminder card
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(BuildContext context, dynamic palette) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF2962FF), // Strong Blue
            const Color(0xFF448AFF), // Lighter Blue
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Medication Reminder',
            style: AppTheme.subHeader(context: context).copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Never miss a dose with AI reminders',
            style: AppTheme.body(context: context).copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const ReminderSetupSheet(),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF2962FF),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Set Up Reminders',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddOptions(BuildContext context, dynamic palette) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add Medication',
              style: AppTheme.header(context: context).copyWith(fontSize: 20),
            ),
            const SizedBox(height: 24),
            _buildOptionTile(
              context,
              icon: Icons.search_rounded,
              title: 'Search Medicine',
              subtitle: 'Find from our database',
              color: palette.primary,
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const AddMedicineSheet(),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildOptionTile(
              context,
              icon: Icons.document_scanner_rounded,
              title: 'Scan Prescription',
              subtitle: 'Extract details from image',
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const AddPrescriptionSheet(),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final palette = AppTheme.colors(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.surfaceVariant),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.body(context: context).copyWith(
                      color: palette.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: palette.textTertiary),
          ],
        ),
      ),
    );
  }
}
