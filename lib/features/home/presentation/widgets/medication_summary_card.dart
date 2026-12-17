import 'package:material_ui/material_ui.dart';

class MedicationSummaryCard extends StatelessWidget {
  const MedicationSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.medication, color: Colors.orange),
        ),
        title: const Text("Amoxicillin (500mg)"),
        subtitle: const Text("Scheduled for 2:00 PM"),
        trailing: const Icon(Icons.check_circle_outline, color: Colors.grey),
      ),
    );
  }
}
