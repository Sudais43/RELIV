import 'package:flutter/material.dart';
import '../../../core/services/user_hive_scope.dart';
import 'package:health/health.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_system.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/services/notification_service.dart';
import '../../nutrition/models/food_model.dart';
import '../../workout/models/workout_log_model.dart';
import '../../profile/models/user_profile_model.dart';
import '../../profile/provider/profile_provider.dart';
import '../../logs/provider/meds_provider.dart';
import '../../ocr/screens/camera_screen.dart';
import '../../activity/models/activity_model.dart';
import '../../../core/services/health_service.dart';
import '../../analytics/screens/analytics_screen.dart';
import '../../logs/screens/logs_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  @override
  bool get wantKeepAlive => true;

  final HealthService _healthService = HealthService();
  int _steps = 0;
  double _heartRate = 0.0;
  bool _isFetchingHealth = false;
  bool _healthPermissionDenied = false;
  HealthConnectSdkStatus? _healthConnectStatus;
  bool? _hasHealthPermissions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestNotificationPermission();
    _initHealth();
  }

  Future<void> _initHealth() async {
    await _healthService.init();
    await _refreshHealthConnectStatus();
    await _refreshHealthPermissionStatus();
    await _fetchHealthData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _fetchHealthData();
    }
  }

  Future<void> _fetchHealthData({bool forcePermissionRequest = false}) async {
    if (_isFetchingHealth) return;
    _isFetchingHealth = true;

    final status = await _refreshHealthConnectStatus();
    if (status != null && status != HealthConnectSdkStatus.sdkAvailable) {
      if (mounted) {
        setState(() {
          _healthPermissionDenied = false;
          _steps = 0;
          _heartRate = 0.0;
        });
      }
      _isFetchingHealth = false;
      return;
    }

    await _refreshHealthPermissionStatus();
    if (_hasHealthPermissions == false && !forcePermissionRequest) {
      _isFetchingHealth = false;
      return;
    }

    if (_healthPermissionDenied && !forcePermissionRequest) {
      _isFetchingHealth = false;
      return;
    }

    final hasPermissions = await _healthService.requestPermissions();
    if (!hasPermissions) {
      if (mounted) {
        setState(() {
          _healthPermissionDenied = true;
          _steps = 0;
          _heartRate = 0.0;
        });
      }
      _isFetchingHealth = false;
      return;
    }

    final steps = await _healthService.getTodaySteps();
    final hr = await _healthService.getLatestHeartRate();
    if (mounted) {
      if (_steps != steps || _heartRate != hr) {
        setState(() {
          _healthPermissionDenied = false;
          _steps = steps;
          _heartRate = hr;
        });
      }
    }
    _isFetchingHealth = false;
  }

  Future<HealthConnectSdkStatus?> _refreshHealthConnectStatus({
    bool promptToInstall = false,
  }) async {
    final status = await _healthService.getHealthConnectStatus(
      promptToInstall: promptToInstall,
    );

    if (mounted) {
      setState(() {
        _healthConnectStatus = status;
      });
    }

    return status;
  }

  Future<void> _promptInstallHealthConnect() async {
    await _refreshHealthConnectStatus(promptToInstall: true);
  }

  Future<void> _refreshHealthPermissionStatus() async {
    final hasPermissions = await _healthService.hasPermissions();
    if (mounted) {
      setState(() {
        _hasHealthPermissions = hasPermissions;
        if (hasPermissions == false) {
          _healthPermissionDenied = true;
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _requestNotificationPermission() async {
    final granted = await NotificationService().requestNotificationPermission();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '⚠️ Notification permission denied. Medication reminders will not work.',
          ),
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
    final healthBanner = _buildHealthConnectBanner(palette);

    return Scaffold(
      backgroundColor: palette.background,
      body: Container(
        decoration: BoxDecoration(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header
                Selector<ProfileProvider, String>(
                  selector: (_, profileProvider) =>
                      profileProvider.profile?.name ?? 'User',
                  builder: (context, userName, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_greeting()}, $userName!',
                          style: AppTheme.header(
                            context: context,
                          ).copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Here's your health overview",
                          style: AppTheme.body(
                            context: context,
                          ).copyWith(color: palette.textSecondary),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                if (healthBanner != null) ...[
                  healthBanner,
                  const SizedBox(height: 8),
                ],

                // 2. Daily Streaks Card
                Selector<MedsProvider, int>(
                  selector: (_, provider) => provider.medications.length,
                  builder: (context, medCount, _) {
                    return ValueListenableBuilder(
                      valueListenable: UserHive.box<WorkoutLog>('workout_logs',
                      ).listenable(),
                      builder: (context, Box<WorkoutLog> workoutBox, _) {
                        return ValueListenableBuilder(
                          valueListenable: UserHive.box<FoodLog>(
                            'food_logs',
                          ).listenable(),
                          builder: (context, Box<FoodLog> foodBox, _) {
                            return _buildDailyStreaksCard(palette, medCount);
                          },
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 3. Today's Progress
                Text(
                  "Today's Progress",
                  style: AppTheme.subHeader(context: context),
                ),
                const SizedBox(height: 16),
                Selector<MedsProvider, int>(
                  selector: (_, provider) => provider.medications.length,
                  builder: (context, medCount, _) {
                    return _buildProgressSection(palette, medCount);
                  },
                ),
                const SizedBox(height: 24),

                // 4. Health Metrics
                Text(
                  "Health Metrics",
                  style: AppTheme.subHeader(context: context),
                ),
                const SizedBox(height: 16),
                Selector<ProfileProvider, UserProfile?>(
                  selector: (_, provider) => provider.profile,
                  builder: (context, profile, _) {
                    return _buildHealthMetricsGrid(palette, profile);
                  },
                ),
                const SizedBox(height: 24),

                // 5. Analytics Banner
                _buildAnalyticsBanner(palette),
                const SizedBox(height: 24),

                // 6. Add Prescription Button
                _buildAddPrescriptionButton(palette),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildHealthConnectBanner(ColorPalette palette) {
    final status = _healthConnectStatus;
    final needsInstall =
        status == HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;
    final unavailable = status == HealthConnectSdkStatus.sdkUnavailable;

    if (!needsInstall && !unavailable && !_healthPermissionDenied) {
      return null;
    }

    String title = 'Health Connect unavailable';
    String message = 'Health Connect is not available on this device.';
    IconData icon = Icons.link_off_rounded;

    if (needsInstall) {
      title = 'Install Health Connect';
      message =
          'Install or update Health Connect to enable steps and heart rate.';
      icon = Icons.download_rounded;
    } else if (_healthPermissionDenied) {
      title = 'Health permissions required';
      message =
          'Grant Health Connect permissions to show steps and heart rate.';
      icon = Icons.privacy_tip_outlined;
    }

    return GlassCard(
      color: palette.warning.withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: palette.warning, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.subHeader(
                    context: context,
                  ).copyWith(fontSize: 16, color: palette.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTheme.body(
              context: context,
            ).copyWith(color: palette.textSecondary),
          ),
          if (needsInstall) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _promptInstallHealthConnect,
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Install Health Connect'),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.primary,
                foregroundColor: palette.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
          if (_healthPermissionDenied && !needsInstall && !unavailable) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _fetchHealthData(forcePermissionRequest: true),
              icon: const Icon(Icons.lock_open_rounded),
              label: const Text('Grant Permissions'),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.primary,
                side: BorderSide(color: palette.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyStreaksCard(ColorPalette palette, int medCount) {
    // Calculate today's logs
    final today = DateTime.now();

    // Exercise logs
    final workoutBox = UserHive.box<WorkoutLog>('workout_logs');
    final exerciseCount = workoutBox.values
        .where(
          (log) =>
              log.timestamp.year == today.year &&
              log.timestamp.month == today.month &&
              log.timestamp.day == today.day,
        )
        .length;

    // Nutrition logs
    final foodBox = UserHive.box<FoodLog>('food_logs');
    final nutritionCount = foodBox.values
        .where(
          (log) =>
              log.timestamp.year == today.year &&
              log.timestamp.month == today.month &&
              log.timestamp.day == today.day,
        )
        .length;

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
                "Today's Logs 📊",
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
              _buildStreakItem(
                palette,
                "Medicine",
                "$medCount",
                Icons.medication_outlined,
              ),
              _buildStreakItem(
                palette,
                "Exercise",
                "$exerciseCount",
                Icons.fitness_center_outlined,
              ),
              _buildStreakItem(
                palette,
                "Nutrition",
                "$nutritionCount",
                Icons.apple_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakItem(
    ColorPalette palette,
    String label,
    String count,
    IconData icon,
  ) {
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

  Widget _buildProgressSection(ColorPalette palette, int medCount) {
    return Column(
      children: [
        // Medicine Progress
        _buildProgressCard(
          palette,
          icon: Icons.medication_outlined,
          iconColor: palette.medicationColor,
          iconBg: palette.medicationColor.withValues(alpha: 0.1),
          title: "Medicine Log",
          subtitle: "$medCount scheduled today",
          progress: medCount > 0 ? 1.0 : 0.0,
          progressLabel: medCount > 0 ? "100%" : "0%",
          tabIndex: 0,
        ),
        const SizedBox(height: 12),

        // Exercise Progress
        ValueListenableBuilder(
          valueListenable: UserHive.box<WorkoutLog>('workout_logs').listenable(),
          builder: (context, Box<WorkoutLog> box, _) {
            final today = DateTime.now();
            final todayLogs = box.values
                .where(
                  (log) =>
                      log.timestamp.year == today.year &&
                      log.timestamp.month == today.month &&
                      log.timestamp.day == today.day,
                )
                .length;

            return _buildProgressCard(
              palette,
              icon: Icons.fitness_center_outlined,
              iconColor: palette.primary,
              iconBg: palette.primary.withValues(alpha: 0.1),
              title: "Exercise Log",
              subtitle: "$todayLogs completed today",
              progress: todayLogs > 0 ? 1.0 : 0.0,
              progressLabel: todayLogs > 0 ? "100%" : "0%",
              tabIndex: 2,
            );
          },
        ),
        const SizedBox(height: 12),

        // Nutrition Progress
        ValueListenableBuilder(
          valueListenable: UserHive.box<FoodLog>('food_logs').listenable(),
          builder: (context, Box<FoodLog> box, _) {
            final today = DateTime.now();
            final nutritionLogs = box.values
                .where(
                  (log) =>
                      log.timestamp.year == today.year &&
                      log.timestamp.month == today.month &&
                      log.timestamp.day == today.day,
                )
                .length;

            return _buildProgressCard(
              palette,
              icon: Icons.apple_outlined,
              iconColor: palette.success,
              iconBg: palette.success.withValues(alpha: 0.1),
              title: "Meal Log",
              subtitle: "$nutritionLogs logged today",
              progress: nutritionLogs > 0 ? 1.0 : 0.0,
              progressLabel: nutritionLogs > 0 ? "100%" : "0%",
              tabIndex: 1,
            );
          },
        ),
      ],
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
      onTap: tabIndex != null
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LogsScreen(initialTabIndex: tabIndex),
                ),
              );
            }
          : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: palette.surfaceVariant.withValues(alpha: 0.5),
          ),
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
                    style: AppTheme.body(
                      context: context,
                    ).copyWith(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  Text(
                    subtitle,
                    style: AppTheme.caption(
                      context: context,
                    ).copyWith(color: palette.textSecondary),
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
      if (bmi < 18.5) {
        bmiColor = palette.info;
      } else if (bmi < 25) {
        bmiColor = palette.success;
      } else if (bmi < 30) {
        bmiColor = palette.warning;
      } else {
        bmiColor = palette.error;
      }
    }

    int calories = 0;

    // Calculate Calories Target (BMR based on Harris-Benedict Equation)
    int targetCalories = 2000; // Default
    if (profile != null &&
        profile.heightCm > 0 &&
        profile.weightKg > 0 &&
        profile.age > 0) {
      double bmr;
      if (profile.gender.toLowerCase() == 'male') {
        bmr =
            88.362 +
            (13.397 * profile.weightKg) +
            (4.799 * profile.heightCm) -
            (5.677 * profile.age);
      } else {
        bmr =
            447.593 +
            (9.247 * profile.weightKg) +
            (3.098 * profile.heightCm) -
            (4.330 * profile.age);
      }

      // Activity multiplier
      double multiplier = 1.2; // Sedentary
      switch (profile.activityLevel.toLowerCase()) {
        case 'low':
          multiplier = 1.2;
          break;
        case 'medium':
          multiplier = 1.55;
          break;
        case 'high':
          multiplier = 1.9;
          break;
      }
      targetCalories = (bmr * multiplier).toInt();
    }

    // Calculate Calories (Burned)
    int caloriesBurned = 0;
    final workoutBox = UserHive.box<WorkoutLog>('workout_logs');
    final activityBox = UserHive.box<ActivityLog>('activity_logs');
    final today = DateTime.now();

    for (var log in workoutBox.values) {
      if (log.timestamp.year == today.year &&
          log.timestamp.month == today.month &&
          log.timestamp.day == today.day) {
        caloriesBurned += log.caloriesBurned.toInt();
      }
    }

    for (var log in activityBox.values) {
      if (log.timestamp.year == today.year &&
          log.timestamp.month == today.month &&
          log.timestamp.day == today.day) {
        caloriesBurned += (log.caloriesBurned ?? 0).toInt();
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
          value: _heartRate > 0 ? "${_heartRate.toInt()} bpm" : "-- bpm",
          valueColor: palette.activityColor,
        ),
        _buildMetricCard(
          palette,
          icon: Icons.directions_walk_rounded,
          iconColor: palette.info,
          iconBg: palette.info.withValues(alpha: 0.1),
          label: "Daily Steps",
          value: _steps > 0
              ? _steps.toString().replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (Match m) => '${m[1]},',
                )
              : "0",
          valueColor: palette.info,
        ),
        _buildMetricCard(
          palette,
          icon: Icons.local_fire_department_rounded,
          iconColor: palette.medicationColor,
          iconBg: palette.medicationColor.withValues(alpha: 0.1),
          label: "Burned/Target",
          value: "$caloriesBurned kcal / $targetCalories",
          valueColor: palette.medicationColor,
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
        border: Border.all(
          color: palette.surfaceVariant.withValues(alpha: 0.5),
        ),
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
                  style: AppTheme.caption(
                    context: context,
                  ).copyWith(color: palette.textSecondary, fontSize: 11),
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
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
        );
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
