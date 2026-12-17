import 'package:material_ui/material_ui.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../data/models/workout_model.dart';

class WorkoutCard extends StatelessWidget {
  final WorkoutPlan plan;
  final VoidCallback onTap;
  final VoidCallback? onStart;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const WorkoutCard({
    super.key,
    required this.plan,
    required this.onTap,
    this.onStart,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    
    Color difficultyColor;
    switch (plan.difficulty.toLowerCase()) {
      case 'beginner':
        difficultyColor = palette.success;
        break;
      case 'intermediate':
        difficultyColor = palette.warning;
        break;
      case 'advanced':
        difficultyColor = palette.error;
        break;
      default:
        difficultyColor = palette.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.fitness_center, color: palette.primary, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 14, color: palette.textTertiary),
                          const SizedBox(width: 4),
                          Text('${plan.durationMinutes} min', style: AppTheme.caption(context: context)),
                          const SizedBox(width: 12),
                          Icon(Icons.local_fire_department, size: 14, color: palette.warning),
                          const SizedBox(width: 4),
                          Text('${plan.caloriesBurned} kcal', style: AppTheme.caption(context: context)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: palette.textSecondary, size: 20),
                    color: palette.surface,
                    onSelected: (value) {
                      if (value == 'edit' && onEdit != null) {
                        onEdit!();
                      } else if (value == 'delete' && onDelete != null) {
                        onDelete!();
                      }
                    },
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 18, color: palette.primary),
                              const SizedBox(width: 8),
                              Text('Edit', style: TextStyle(color: palette.textPrimary)),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 18, color: palette.error),
                              const SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: palette.textPrimary)),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: difficultyColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                plan.difficulty,
                style: TextStyle(
                  color: difficultyColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${plan.exercises.length} exercises',
              style: AppTheme.caption(context: context),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: plan.exercises.take(3).map((e) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(e.name, style: TextStyle(color: palette.textSecondary, fontSize: 13)),
                  ],
                ),
              )).toList(),
            ),
            if (plan.exercises.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 12),
                child: Text('+${plan.exercises.length - 3} more', style: TextStyle(color: palette.textTertiary, fontSize: 12)),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start Workout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: palette.surface,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
