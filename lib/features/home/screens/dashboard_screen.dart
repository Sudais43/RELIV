import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_system.dart';
import '../../../core/services/notification_service.dart';
import '../../medication/models/medication_model.dart';
import '../../nutrition/models/food_model.dart';
import '../../profile/models/user_profile_model.dart';
import '../../workout/models/workout_log_model.dart';
import '../../ocr/screens/camera_screen.dart';
import '../../analytics/screens/analytics_screen.dart';
import '../../logs/screens/logs_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _requestNotificationPermission();
  }

  Future<void> _requestNotificationPermission() async {
    final granted = await NotificationService().requestNotificationPermission();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⚠️ Notification permission denied. Medication reminders will not work.'),
          backgroundColor: AppTheme.colors(context).warning,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SafeArea(
          child: ValueListenableBuilder(
          valueListenable: Hive.box<UserProfile>('user_profile').listenable(),
          builder: (context, Box<UserProfile> profileBox, _) {
            final profile = profileBox.get('current_user');
            final userName = profile?.name ?? 'User';

            return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header
                  Text(
                    '${_greeting()}, $userName!',
                    style: AppTheme.header(context: context).copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Here's your health overview",
                    style: AppTheme.body(context: context).copyWith(color: palette.textSecondary),
                  ),
                  const SizedBox(height: 24),

                  // 2. Daily Streaks Card
                  _buildDailyStreaksCard(palette),
                  const SizedBox(height: 24),

                  // 3. Today's Progress
                  Text("Today's Progress", style: AppTheme.subHeader(context: context)),
                  const SizedBox(height: 16),
                  _buildProgressSection(),
                  const SizedBox(height: 24),

                  // 4. Health Metrics
                  Text("Health Metrics", style: AppTheme.subHeader(context: context)),
                  const SizedBox(height: 16),
                  _buildHealthMetricsGrid(palette, profile),
                  const SizedBox(height: 24),

                  // 5. Analytics Banner
                  _buildAnalyticsBanner(palette),
                  const SizedBox(height: 24),

                  // 6. Add Prescription Button
                  _buildAddPrescriptionButton(palette),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
        ),
      ),
    );
  }

  Widget _buildDailyStreaksCard(ColorPalette palette) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Medication>('medications').listenable(),
      builder: (context, Box<Medication> medBox, _) {
        return ValueListenableBuilder(
          valueListenable: Hive.box<WorkoutLog>('workout_logs').listenable(),
          builder: (context, Box<WorkoutLog> workoutBox, _) {
            return ValueListenableBuilder(
              valueListenable: Hive.box<FoodLog>('food_logs').listenable(),
              builder: (context, Box<FoodLog> foodBox, _) {
                final today = DateTime.now();
                final medCount = medBox.length;
                final exerciseCount = workoutBox.values.where((log) =>
                  log.timestamp.year == today.year &&
                  log.timestamp.month == today.month &&
                  log.timestamp.day == today.day
                ).length;
                final nutritionCount = foodBox.values.where((log) =>
                  log.timestamp.year == today.year &&
                  log.timestamp.month == today.month &&
                  log.timestamp.day == today.day
                ).length;

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [palette.primary, palette.primary.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.verified_outlined, color: palette.surface, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "Today's Logs",
                            style: GoogleFonts.poppins(
                              color: palette.surface,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStreakItem(palette, "Medicine", "$medCount", Icons.medication_outlined),
                          _buildStreakItem(palette, "Exercise", "$exerciseCount", Icons.fitness_center_outlined),
                          _buildStreakItem(palette, "Nutrition", "$nutritionCount", Icons.apple_outlined),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStreakItem(ColorPalette palette, String label, String count, IconData icon) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: palette.surface, size: 20),
          const SizedBox(height: 8),
          Text(
            count,
            style: GoogleFonts.poppins(
              color: palette.surface,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: palette.surface.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Medication>('medications').listenable(),
      builder: (context, Box<Medication> medBox, _) {
        return ValueListenableBuilder(
          valueListenable: Hive.box<WorkoutLog>('workout_logs').listenable(),
          builder: (context, Box<WorkoutLog> workoutBox, _) {
            return ValueListenableBuilder(
              valueListenable: Hive.box<FoodLog>('food_logs').listenable(),
              builder: (context, Box<FoodLog> foodBox, _) {
                final palette = AppTheme.colors(context);
                final today = DateTime.now();
                final medTotal = medBox.length;
                
                final exerciseLogs = workoutBox.values.where((log) => 
                  log.timestamp.year == today.year && 
                  log.timestamp.month == today.month && 
                  log.timestamp.day == today.day
                ).length;
                
                final nutritionLogs = foodBox.values.where((log) => 
                  log.timestamp.year == today.year && 
                  log.timestamp.month == today.month && 
                  log.timestamp.day == today.day
                ).length;
                
                return Column(
                  children: [
                    // Medicine Progress
                    _buildProgressCard(
                      palette,
                      icon: Icons.medication_outlined,
                      iconColor: palette.info,
                      iconBg: palette.info.withValues(alpha: 0.1),
                      title: "Medicine Log",
                      subtitle: "$medTotal scheduled today",
                      progress: medTotal > 0 ? 1.0 : 0.0,
                      progressLabel: medTotal > 0 ? "100%" : "0%",
                      tabIndex: 0, // Navigate to Meds tab
                    ),
                    const SizedBox(height: 12),
                    
                    // Exercise Progress
                    _buildProgressCard(
                      palette,
                      icon: Icons.fitness_center_outlined,
                      iconColor: palette.primary,
                      iconBg: palette.primary.withValues(alpha: 0.1),
                      title: "Exercise Log",
                      subtitle: "$exerciseLogs completed today",
                      progress: exerciseLogs > 0 ? 1.0 : 0.0,
                      progressLabel: exerciseLogs > 0 ? "100%" : "0%",
                      tabIndex: 2, // Navigate to Workout tab
                    ),
                    const SizedBox(height: 12),

                    // Nutrition Progress
                    _buildProgressCard(
                      palette,
                      icon: Icons.apple_outlined,
                      iconColor: palette.success,
                      iconBg: palette.success.withValues(alpha: 0.1),
                      title: "Meal Log",
                      subtitle: "$nutritionLogs logged today",
                      progress: nutritionLogs > 0 ? 1.0 : 0.0,
                      progressLabel: nutritionLogs > 0 ? "100%" : "0%",
                      tabIndex: 1, // Navigate to Nutrition tab
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildProgressCard(
    ColorPalette palette, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required double progress,
    required String progressLabel,
    int? tabIndex,
  }) {
    return InkWell(
      onTap: tabIndex != null ? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LogsScreen(initialTabIndex: tabIndex),
          ),
        );
      } : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.surfaceVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.body(context: context).copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTheme.caption(context: context).copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  backgroundColor: iconBg,
                  valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                  strokeWidth: 4,
                ),
                Text(
                  progressLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.chevron_right, color: palette.textTertiary),
        ],
      ),
      ),
    );
  }

  Widget _buildHealthMetricsGrid(ColorPalette palette, UserProfile? profile) {
    // Calculate BMI if profile exists
    String bmiValue = "--";
    Color bmiColor = palette.textPrimary;
    
    if (profile != null && profile.heightCm > 0 && profile.weightKg > 0) {
      final heightM = profile.heightCm / 100;
      final bmi = profile.weightKg / (heightM * heightM);
      bmiValue = bmi.toStringAsFixed(1);
      if (bmi < 18.5) bmiColor = palette.info;
      else if (bmi < 25) bmiColor = palette.success;
      else if (bmi < 30) bmiColor = palette.warning;
      else bmiColor = palette.error;
    }

    // Calculate Calories
    int calories = 0;
    final foodBox = Hive.box<FoodLog>('food_logs');
    final today = DateTime.now();
    for (var log in foodBox.values) {
      if (log.timestamp.year == today.year && 
          log.timestamp.month == today.month && 
          log.timestamp.day == today.day) {
        calories += log.calories ?? 0;
      }
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildMetricCard(
          palette,
          icon: Icons.favorite_rounded,
          iconColor: palette.primary,
          iconBg: palette.primary.withValues(alpha: 0.1),
          label: "Heart Rate",
          value: "72 bpm", // Mock
          valueColor: palette.primary,
        ),
        _buildMetricCard(
          palette,
          icon: Icons.directions_walk_rounded,
          iconColor: palette.info,
          iconBg: palette.info.withValues(alpha: 0.1),
          label: "Daily Steps",
          value: "8,432", // Mock
          valueColor: palette.info,
        ),
        _buildMetricCard(
          palette,
          icon: Icons.local_fire_department_rounded,
          iconColor: palette.info,
          iconBg: palette.info.withValues(alpha: 0.1),
          label: "Calories",
          value: "$calories/2000",
          valueColor: palette.info,
        ),
        _buildMetricCard(
          palette,
          icon: Icons.trending_up_rounded,
          iconColor: palette.success,
          iconBg: palette.success.withValues(alpha: 0.1),
          label: "BMI",
          value: bmiValue,
          valueColor: bmiColor,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    ColorPalette palette, {
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.surfaceVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTheme.caption(context: context).copyWith(
                    color: palette.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTheme.body(context: context).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: valueColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsBanner(ColorPalette palette) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen()));
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [palette.primary, palette.primary.withValues(alpha: 0.8)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "View Analytics",
                  style: GoogleFonts.poppins(
                    color: palette.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Track your progress over time",
                  style: GoogleFonts.poppins(
                    color: palette.surface.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            Icon(Icons.arrow_forward_ios, color: palette.surface, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildAddPrescriptionButton(ColorPalette palette) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CameraScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: palette.primary.withValues(alpha: 0.5),
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined, color: palette.primary),
            const SizedBox(width: 12),
            Text(
              "Add Prescription",
              style: AppTheme.body(context: context).copyWith(
                color: palette.primary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
