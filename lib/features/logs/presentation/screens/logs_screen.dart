import 'package:material_ui/material_ui.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../tabs/meds_tab.dart';
import '../tabs/nutrition_tab.dart';
import '../tabs/workout_tab.dart';
import '../tabs/prescriptions_tab.dart';

class LogsScreen extends StatefulWidget {
  final int initialTabIndex;

  const LogsScreen({super.key, this.initialTabIndex = 0});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.surface,
        elevation: 0,
        title: Text(
          'Health Logs',
          style: AppTheme.header(context: context).copyWith(fontSize: 20),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: palette.primary,
          unselectedLabelColor: palette.textTertiary,
          indicatorColor: palette.primary,
          indicatorWeight: 3,
          labelStyle: AppTheme.subHeader(
            context: context,
          ).copyWith(fontSize: 14),
          unselectedLabelStyle: AppTheme.body(
            context: context,
          ).copyWith(fontSize: 14),
          tabs: const [
            Tab(text: 'Meds'),
            Tab(text: 'Nutrition'),
            Tab(text: 'Workout'),
            Tab(text: 'Records'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          MedsTab(),
          NutritionTab(),
          WorkoutTab(),
          PrescriptionsTab(),
        ],
      ),
    );
  }
}
