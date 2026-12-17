import 'package:material_ui/material_ui.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import 'dashboard_screen.dart';
import '../../../analytics/presentation/screens/analytics_screen.dart';
import '../../../logs/presentation/screens/logs_screen.dart';
import '../../../ai/presentation/screens/ai_chat_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // REQUIRED NAVIGATION STRUCTURE: Home | Logs | Insights | AI | Settings
  final List<Widget> _screens = [
    const DashboardScreen(),    // Home
    const LogsScreen(),         // Logs
    const AnalyticsScreen(),    // Insights
    const AIChatScreen(),       // AI
    const SettingsScreen(),     // Settings
  ];

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: _RelivBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}

class _RelivBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _RelivBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavButton(
                index: 0,
                currentIndex: currentIndex,
                icon: Icons.home_rounded,
                label: 'Home',
                onTap: onTap,
              ),
              _NavButton(
                index: 1,
                currentIndex: currentIndex,
                icon: Icons.assignment_rounded,
                label: 'Logs',
                onTap: onTap,
              ),
              _NavButton(
                index: 2,
                currentIndex: currentIndex,
                icon: Icons.insights_rounded,
                label: 'Insights',
                onTap: onTap,
              ),
              _NavButton(
                index: 3,
                currentIndex: currentIndex,
                icon: Icons.psychology_rounded,
                label: 'AI',
                onTap: onTap,
              ),
              _NavButton(
                index: 4,
                currentIndex: currentIndex,
                icon: Icons.settings_rounded,
                label: 'Settings',
                onTap: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final String label;
  final ValueChanged<int> onTap;

  const _NavButton({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    final palette = AppTheme.colors(context);

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                icon,
                color: isSelected ? palette.primary : palette.textTertiary,
                size: 26,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? palette.primary : palette.textTertiary,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
