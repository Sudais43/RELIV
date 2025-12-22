import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../tabs/meds_tab.dart';
import '../tabs/nutrition_tab.dart';
import '../tabs/workout_tab.dart';

class LogsScreen extends StatelessWidget {
  final int initialTabIndex;
  
  const LogsScreen({super.key, this.initialTabIndex = 0});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      initialIndex: initialTabIndex,
      child: Scaffold(
        backgroundColor: palette.background,
        appBar: AppBar(
          backgroundColor: palette.surface,
          elevation: 0,
          title: Text(
            'Health Logs',
            style: AppTheme.header(context: context).copyWith(fontSize: 20),
          ),
          bottom: TabBar(
            isScrollable: true,
            labelColor: palette.primary,
            unselectedLabelColor: palette.textTertiary,
            indicatorColor: palette.primary,
            indicatorWeight: 3,
            labelStyle: AppTheme.subHeader(context: context).copyWith(fontSize: 14),
            unselectedLabelStyle: AppTheme.body(context: context).copyWith(fontSize: 14),
            tabs: const [
              Tab(text: 'Meds'),
              Tab(text: 'Nutrition'),
              Tab(text: 'Workout'),
            ],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(

          ),
          child: const TabBarView(
            children: [
            MedsTab(),
            NutritionTab(),
            WorkoutTab(),
          ],
        ),
        ),
      ),
    );
  }
}
