import 'package:material_ui/material_ui.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/medication_model.dart';
import '../../../../core/data/services/notification_service.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../../../core/presentation/theme/app_theme.dart';

class MedicationListView extends StatelessWidget {
  const MedicationListView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return ValueListenableBuilder<Box<Medication>>(
      valueListenable: UserHive.box<Medication>('medications').listenable(),
      builder: (context, box, _) {
        final meds = box.values.toList();

        if (meds.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(
                    Icons.medication,
                    size: 64,
                    color: palette.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No medications yet",
                    style: AppTheme.body().copyWith(color: palette.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: meds.length,
          itemBuilder: (context, index) {
            final med = meds[index];
            return GlassCard(
              onTap: () {},
              child: Row(
                children: [
                  // Time badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      med.time,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: palette.primary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          med.name,
                          style: AppTheme.subHeader().copyWith(
                            fontSize: 16,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          med.dosage,
                          style: AppTheme.body().copyWith(color: palette.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  // Delete button
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: palette.error),
                    onPressed: () async {
                      await NotificationService().cancelNotification(med.key as int);
                      await med.delete();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Medication removed")),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
