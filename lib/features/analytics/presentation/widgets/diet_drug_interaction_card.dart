import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../data/models/cached_insights_model.dart';

class DietDrugInteractionCard extends StatelessWidget {
  final List<DietDrugInteraction> interactions;

  const DietDrugInteractionCard({super.key, required this.interactions});

  @override
  Widget build(BuildContext context) {
    if (interactions.isEmpty) return const SizedBox.shrink();

    final palette = AppTheme.colors(context);
    final severityCounts = {'high': 0, 'moderate': 0, 'low': 0};
    for (final i in interactions) {
      final key = i.severity.toLowerCase();
      severityCounts[key] = (severityCounts[key] ?? 0) + 1;
    }

    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: palette.warning),
                const SizedBox(width: 8),
                Text(
                  'Diet–Drug Interactions',
                  style: AppTheme.subHeader(context: context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 140,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: [
                    _pieSection('High', severityCounts['high']!, const Color(0xFFE53935)),
                    _pieSection('Moderate', severityCounts['moderate']!, const Color(0xFFFF9800)),
                    _pieSection('Low', severityCounts['low']!, const Color(0xFF43A047)),
                  ].where((s) => s.value > 0).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...interactions.take(4).map(
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _severityColor(i.severity).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _severityColor(i.severity).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _severityColor(i.severity),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  i.severity.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${i.medication} ↔ ${i.foodOrActivity}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          if (i.advice.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              i.advice,
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  PieChartSectionData _pieSection(String label, int count, Color color) {
    return PieChartSectionData(
      value: count.toDouble(),
      title: count > 0 ? '$label\n$count' : '',
      color: color,
      radius: 48,
      titleStyle: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'low':
        return const Color(0xFF43A047);
      default:
        return const Color(0xFFFF9800);
    }
  }
}
