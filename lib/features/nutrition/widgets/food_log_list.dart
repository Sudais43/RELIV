import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../models/food_model.dart';

class FoodLogList extends StatelessWidget {
  const FoodLogList({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<FoodLog>>(
      valueListenable: Hive.box<FoodLog>('food_logs').listenable(),
      builder: (context, box, _) {
        if (box.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                "No meals logged yet.\nTap 'Food' to log your first meal!",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.colors(context).textSecondary),
              ),
            ),
          );
        }

        final logs = box.values.toList().reversed.toList();

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: logs.length > 5 ? 5 : logs.length,
          itemBuilder: (context, index) {
            final log = logs[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: GlassCard(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getMealColor(context, log.mealType),
                    child: Icon(_getMealIcon(log.mealType), color: AppTheme.colors(context).surface),
                  ),
                  title: Text(
                    log.mealName,
                    style: AppTheme.body().copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.colors(context).textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    "${log.mealType} • ${DateFormat('MMM dd, hh:mm a').format(log.timestamp)}",
                    style: AppTheme.body().copyWith(
                      fontSize: 12,
                      color: AppTheme.colors(context).textSecondary,
                    ),
                  ),
                  trailing: log.calories != null
                      ? Chip(
                          label: Text(
                            "${log.calories} cal",
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.colors(context).primary,
                            ),
                          ),
                          backgroundColor: AppTheme.colors(context).primary.withValues(alpha: 0.1),
                          side: BorderSide.none,
                        )
                      : null,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getMealColor(BuildContext context, String type) {
    final palette = AppTheme.colors(context);
    switch (type) {
      case 'Breakfast':
        return palette.warning; // Orange-ish usually
      case 'Lunch':
        return palette.primary;
      case 'Dinner':
        return palette.info; // Purple-ish usually
      case 'Snack':
        return palette.success;
      default:
        return palette.surfaceVariant;
    }
  }

  IconData _getMealIcon(String type) {
    switch (type) {
      case 'Breakfast':
        return Icons.free_breakfast;
      case 'Lunch':
        return Icons.lunch_dining;
      case 'Dinner':
        return Icons.dinner_dining;
      case 'Snack':
        return Icons.cookie;
      default:
        return Icons.restaurant;
    }
  }
}
