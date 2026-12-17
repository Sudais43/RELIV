import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../medication/data/models/medication_model.dart';
import '../../../medication/presentation/screens/add_medication_screen.dart';
import '../provider/meds_provider.dart';

class MedicationCard extends StatelessWidget {
  final Medication medication;
  final String? prescriber;
  final String? startDate;
  final String? refills;
  final String? instructions;

  const MedicationCard({
    super.key,
    required this.medication,
    this.prescriber,
    this.startDate,
    this.refills,
    this.instructions,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final displayInstructions = instructions ?? medication.instructions;
    final displayStartDate =
        startDate ?? _formatStartDate(medication.startDate);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // 1. Header Section (Icon + Name + Status)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.medication_rounded,
                    color: palette.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medication.name,
                        style: AppTheme.subHeader(
                          context: context,
                        ).copyWith(fontWeight: FontWeight.bold, fontSize: 17),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${medication.dosage} • ${medication.time}',
                        style: AppTheme.body(
                          context: context,
                        ).copyWith(color: palette.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                _buildStatusPill(
                  context,
                  medication.isSynced ? 'Synced' : 'Local',
                  palette,
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: palette.textSecondary),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editMedication(context);
                    } else if (value == 'delete') {
                      _deleteMedication(context);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20, color: palette.primary),
                          const SizedBox(width: 12),
                          const Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: palette.error),
                          const SizedBox(width: 12),
                          const Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Bento Grid for Details (Start Date & Instructions)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                // Start Date Box
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: palette.textTertiary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Started",
                              style: AppTheme.caption(context: context)
                                  .copyWith(
                                    color: palette.textTertiary,
                                    fontSize: 11,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          displayStartDate,
                          style: AppTheme.body(
                            context: context,
                          ).copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Instructions Box
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: palette.textTertiary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Instructions",
                              style: AppTheme.caption(context: context)
                                  .copyWith(
                                    color: palette.textTertiary,
                                    fontSize: 11,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          displayInstructions ?? 'Take with food',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(
                            context: context,
                          ).copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. Footer Action (Details)
          InkWell(
            onTap: () =>
                _showDetailsDialog(context, palette, displayInstructions),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.05),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Center(
                child: Text(
                  "View Details & Usage",
                  style: TextStyle(
                    color: palette.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editMedication(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddMedicationScreen(existingMedication: medication),
      ),
    );
  }

  void _deleteMedication(BuildContext context) {
    final palette = AppTheme.colors(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        title: Text(
          'Delete Medication?',
          style: TextStyle(color: palette.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "${medication.name}"?',
          style: TextStyle(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              await context.read<MedsProvider>().deleteMedication(medication);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${medication.name} deleted'),
                    backgroundColor: palette.error,
                  ),
                );
              }
            },
            child: Text('Delete', style: TextStyle(color: palette.error)),
          ),
        ],
      ),
    );
  }

  void _showDetailsDialog(
    BuildContext context,
    dynamic palette,
    String? displayInstructions,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.medication, color: palette.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medication.name,
                          style: AppTheme.header(
                            context: context,
                          ).copyWith(fontSize: 18),
                        ),
                        Text(
                          '${medication.dosage} • ${medication.time}',
                          style: AppTheme.body(
                            context: context,
                          ).copyWith(color: palette.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDialogSection(
                context,
                'Why you are taking it',
                'Prescribed to maintain healthy levels and support overall well-being.',
                palette,
              ),
              const SizedBox(height: 16),
              _buildDialogSection(
                context,
                'Instructions',
                displayInstructions ?? 'Take with food in the morning',
                palette,
              ),
              const SizedBox(height: 16),
              _buildDialogSection(
                context,
                'Prescriber',
                prescriber ?? 'Dr. Sarah',
                palette,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatStartDate(DateTime? date) {
    if (date == null) {
      return 'Not set';
    }
    return DateFormat.yMMMd().format(date.toLocal());
  }

  Widget _buildDialogSection(
    BuildContext context,
    String title,
    String content,
    dynamic palette,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.caption(
            context: context,
          ).copyWith(color: palette.textTertiary, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: AppTheme.body(context: context).copyWith(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildStatusPill(
    BuildContext context,
    String status,
    dynamic palette,
  ) {
    final bool isSynced = status == 'Synced';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isSynced ? Colors.green : Colors.orange).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: AppTheme.overline(context: context).copyWith(
          color: isSynced ? Colors.green : Colors.orange,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
