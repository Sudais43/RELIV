import 'package:material_ui/material_ui.dart';

class MoodSummaryCard extends StatelessWidget {
  const MoodSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildMoodIcon(Icons.sentiment_very_dissatisfied, Colors.red, "Bad"),
            _buildMoodIcon(Icons.sentiment_neutral, Colors.amber, "Okay"),
            _buildMoodIcon(Icons.sentiment_very_satisfied, Colors.green, "Great"),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodIcon(IconData icon, Color color, String label) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
