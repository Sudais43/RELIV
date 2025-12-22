import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MacroSummaryCard extends StatelessWidget {
  final int consumedCalories;
  final int goalCalories;
  final int protein;
  final int carbs;
  final int fat;

  const MacroSummaryCard({
    super.key,
    required this.consumedCalories,
    required this.goalCalories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final double progress = (consumedCalories / goalCalories).clamp(0.0, 1.0);

    return Column(
      children: [
        // Calories Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.local_fire_department_rounded, color: Colors.orange),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calories',
                            style: AppTheme.subHeader(context: context),
                          ),
                          Text(
                            '$consumedCalories / $goalCalories kcal',
                            style: AppTheme.body(context: context).copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${goalCalories - consumedCalories}',
                        style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        'remaining',
                        style: AppTheme.caption(context: context),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.withValues(alpha: 0.1),
                color: Colors.orange,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Macros Row
        Row(
          children: [
            Expanded(child: _buildMacroCard(context, 'Protein', '${protein}g', 'of 150g', protein / 150, const Color(0xFF2962FF))),
            const SizedBox(width: 12),
            Expanded(child: _buildMacroCard(context, 'Carbs', '${carbs}g', 'of 200g', carbs / 200, Colors.green)),
            const SizedBox(width: 12),
            Expanded(child: _buildMacroCard(context, 'Fat', '${fat}g', 'of 65g', fat / 65, Colors.purple)),
          ],
        ),
      ],
    );
  }

  Widget _buildMacroCard(BuildContext context, String label, String value, String subValue, double progress, Color color) {
    final palette = AppTheme.colors(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.caption(context: context)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          Text(subValue, style: AppTheme.caption(context: context).copyWith(fontSize: 11)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.1),
            color: color,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}
