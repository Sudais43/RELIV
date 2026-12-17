import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/data/services/user_hive_scope.dart';
import '../../../../core/data/services/water_intake_service.dart';
import '../../data/models/water_intake_log.dart';

class WaterIntakeWidget extends StatefulWidget {
  const WaterIntakeWidget({super.key});

  @override
  State<WaterIntakeWidget> createState() => _WaterIntakeWidgetState();
}

class _WaterIntakeWidgetState extends State<WaterIntakeWidget> {
  final int _goal = 8;
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    _scheduleMidnightRefresh();
    _loadRemoteLogs();
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return ValueListenableBuilder<Box<WaterIntakeLog>>(
      valueListenable: UserHive.box<WaterIntakeLog>(
        WaterIntakeService.boxName,
      ).listenable(),
      builder: (context, box, child) {
        final today = DateTime.now();
        final logs = box.values
            .where((log) => _isSameDay(log.timestamp, today))
            .toList(growable: false);
        final glasses = logs.fold<int>(0, (sum, log) => sum + log.amount);

        return Container(
          padding: const EdgeInsets.all(16),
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
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.water_drop_rounded,
                          color: palette.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Water Intake',
                            style: AppTheme.subHeader(
                              context: context,
                            ).copyWith(fontSize: 16),
                          ),
                          Text(
                            '$glasses / $_goal glasses',
                            style: AppTheme.body(
                              context: context,
                            ).copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: glasses < _goal ? () => _addGlasses(1) : null,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.primary,
                      foregroundColor: palette.surface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: List.generate(_goal, (index) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _setGlasses(index + 1, logs),
                      child: Container(
                        height: 30,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        alignment: Alignment.bottomCenter,
                        decoration: BoxDecoration(
                          color: palette.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          heightFactor: index < glasses ? 1.0 : 0.0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: palette.primary,
                              borderRadius: BorderRadius.circular(4),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  palette.primary,
                                  palette.primary.withValues(alpha: 0.7),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addGlasses(int count) async {
    await WaterIntakeService.addGlass(amount: count);
  }

  Future<void> _loadRemoteLogs() async {
    await WaterIntakeService.fetchAndSaveFromFirebase();
  }

  Future<void> _setGlasses(int target, List<WaterIntakeLog> todayLogs) async {
    final current = todayLogs.fold<int>(0, (sum, log) => sum + log.amount);
    if (target == current) return;

    if (target > current) {
      await _addGlasses(target - current);
      return;
    }

    final sortedLogs = [...todayLogs]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final toRemove = sortedLogs.take(current - target);
    for (final log in toRemove) {
      await log.delete();
    }
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextDay = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final delay = nextDay.difference(now) + const Duration(seconds: 1);
    _midnightTimer = Timer(delay, () {
      if (!mounted) return;
      setState(() {});
      _scheduleMidnightRefresh();
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
