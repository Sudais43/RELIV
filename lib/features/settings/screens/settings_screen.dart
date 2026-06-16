import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../logs/provider/meds_provider.dart';
import '../../logs/provider/nutrition_provider.dart';
import '../../logs/provider/workout_provider.dart';
import 'package:reliv/core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../auth/services/auth_service.dart';
import '../../medication/models/medication_model.dart';
import '../../profile/screens/reliv_profile_screen.dart';
import '../../profile/screens/profile_setup_screen.dart';
import '../../profile/provider/profile_provider.dart';
import '../provider/theme_mode_provider.dart';
import '../../../auth_gate.dart';
import '../../../core/services/sync_service.dart';
import '../../../core/services/user_hive_scope.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final settingsBox = Hive.box('settings');
    if (!settingsBox.containsKey('notifications_enabled')) {
      await settingsBox.put('notifications_enabled', true);
    }

    final enabled =
        settingsBox.get('notifications_enabled', defaultValue: true) == true;
    if (mounted) {
      setState(() => _notificationsEnabled = enabled);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _getMedId(Medication med) {
    return "${med.name}_${med.time}";
  }

  int _generateNotificationId(Medication med) {
    final hash = _getMedId(med).hashCode;
    return (hash < 0 ? -hash : hash) & 0x7FFFFFFF;
  }

  TimeOfDay? _parseTimeOfDay(String raw) {
    try {
      final parsed = DateFormat.jm().parseStrict(raw.trim());
      return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
    } catch (_) {}

    try {
      final parsed = DateFormat.Hm().parseStrict(raw.trim());
      return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
    } catch (_) {}

    final match = RegExp(r'(\d{1,2})\D+(\d{2})').firstMatch(raw);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1) ?? '');
    final minute = int.tryParse(match.group(2) ?? '');
    if (hour == null || minute == null) return null;

    final lower = raw.toLowerCase();
    if (lower.contains('pm') && hour < 12) {
      hour += 12;
    }
    if (lower.contains('am') && hour == 12) {
      hour = 0;
    }

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> _rescheduleNotifications() async {
    final notificationService = NotificationService();
    final settingsBox = Hive.box('settings');

    await notificationService.cancelDailyCheckIn();
    await notificationService.scheduleDailyCheckIn(skipToday: true);
    await notificationService.scheduleWaterIntakeReminders();

    final playSound =
        settingsBox.get('play_alarm_sound', defaultValue: true) == true;
    final enabledIds =
        (settingsBox.get('enabled_reminder_ids') as List?)
            ?.cast<String>()
            .toSet() ??
        <String>{};

    if (enabledIds.isEmpty) return;

    final medsBox = UserHive.box<Medication>('medications');
    for (final med in medsBox.values) {
      if (!enabledIds.contains(_getMedId(med))) {
        continue;
      }

      final parsedTime = _parseTimeOfDay(med.time);
      if (parsedTime == null) {
        debugPrint('Skipping reminder for ${med.name}: invalid time');
        continue;
      }

      await notificationService.scheduleMedicineReminder(
        notificationId: _generateNotificationId(med),
        medicationName: med.name,
        dosage: med.dosage,
        scheduledTime: parsedTime,
        medicationId: med.id ?? 'unknown',
        playSound: playSound,
      );
    }
  }

  Future<void> _setNotificationsEnabled(bool value) async {
    final settingsBox = Hive.box('settings');

    if (value) {
      final granted = await NotificationService()
          .requestNotificationPermission();
      if (!granted) {
        _showSnack('Notification permission denied');
        return;
      }
    }

    if (mounted) {
      setState(() => _notificationsEnabled = value);
    }

    await settingsBox.put('notifications_enabled', value);

    if (value) {
      await _rescheduleNotifications();
    } else {
      await NotificationService().cancelAllMedicineNotifications();
    }
  }

  bool _hasUnsyncedData() {
    if (!UserHiveScope.isActive) return false;

    final boxesToCheck = UserHiveScope.userDataBoxNames;

    for (final boxName in boxesToCheck) {
      try {
        final box = UserHive.box(boxName);
        final hasUnsynced = box.values.any((e) {
          try {
            return (e as dynamic).isSynced == false;
          } catch (_) {
            return false;
          }
        });
        if (hasUnsynced) return true;
      } catch (e) {
        debugPrint('Error checking sync status for box $boxName: $e');
      }
    }
    return false;
  }

  Future<void> _clearAllLocalUserData() async {
    if (UserHiveScope.isActive) {
      await UserHiveScope.clearCurrentUserData();
    }
  }

  // 1. Logout Logic
  Future<void> _signOut() async {
    final palette = AppTheme.colors(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Log Out?", style: TextStyle(color: palette.textPrimary)),
        content: Text(
          "Are you sure you want to log out?",
          style: TextStyle(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Cancel",
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Log Out", style: TextStyle(color: palette.primary)),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    // Check if there is unsynced data
    if (_hasUnsyncedData()) {
      // Show loading indicator dialog while syncing
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: palette.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  "Syncing your data to cloud...",
                  style: TextStyle(color: palette.textPrimary),
                ),
              ),
            ],
          ),
        ),
      );

      try {
        // Trigger immediate sync
        await SyncService.instance.syncNow();
        // Wait for up to 5 seconds to let sync finish
        int waitTime = 0;
        while (_hasUnsyncedData() && waitTime < 5) {
          await Future.delayed(const Duration(seconds: 1));
          waitTime++;
        }
      } catch (e) {
        debugPrint('Logout sync failed: $e');
      }

      // Close the loading dialog
      if (!mounted) return;
      Navigator.of(context).pop();

      // If still unsynced (offline or sync failed), warn the user
      if (_hasUnsyncedData()) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: palette.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text("Unsynced Changes!", style: TextStyle(color: palette.error)),
            content: Text(
              "We couldn't sync all your latest data to the cloud. Logging out now will delete any unsynced data on this device permanently. Do you want to proceed?",
              style: TextStyle(color: palette.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  "Cancel",
                  style: TextStyle(color: palette.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text("Discard & Log Out", style: TextStyle(color: palette.error)),
              ),
            ],
          ),
        );

        if (!mounted || proceed != true) return;
      }
    }

    // Show a general clean/wipe progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                "Cleaning local cache...",
                style: TextStyle(color: palette.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );

    // Close user-scoped boxes (data stays on disk for this account)
    await UserHiveScope.logout();
    if (!mounted) return;

    // Sign out of auth providers
    final authService = AuthService();
    await authService.signOut();
    if (!mounted) return;

    // Close progress dialog
    Navigator.of(context).pop();

    // Force navigation back to AuthGate to reset the app state
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (route) => false,
    );
  }

  // 2. Clear Data Logic
  Future<void> _clearData() async {
    final palette = AppTheme.colors(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "Clear All Data?",
          style: TextStyle(color: palette.textPrimary),
        ),
        content: Text(
          "This will delete all your medications, food logs, and activity logs. This cannot be undone.",
          style: TextStyle(color: palette.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Cancel",
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Delete All", style: TextStyle(color: palette.error)),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    await UserHiveScope.clearCurrentUserData();
    context.read<MedsProvider>().reloadForCurrentUser();
    context.read<NutritionProvider>().reloadForCurrentUser();
    context.read<WorkoutProvider>().reloadForCurrentUser();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("✅ All data cleared successfully"),
          backgroundColor: palette.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get user profile data
    final profileProvider = context.watch<ProfileProvider>();
    final profile = profileProvider.profile;
    final themeModeProvider = context.watch<ThemeModeProvider>();
    final themeMode = themeModeProvider.themeMode;

    final userName = profile?.name ?? "User";
    final userAge = profile?.age;
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Header Card
              FadeInDown(
                duration: const Duration(milliseconds: 400),
                child: GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: palette.primary.withValues(alpha: 0.15),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: palette.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (userAge != null)
                                Text(
                                  "$userAge years old",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: palette.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Menu Items
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 100),
                child: GlassCard(
                  child: Column(
                    children: [
                      // Reliv Profile
                      _buildMenuItem(
                        icon: Icons.person_rounded,
                        iconColor: palette.primary,
                        title: "Reliv Profile",
                        subtitle: "View and edit your profile",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RelivProfileScreen(),
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: palette.textTertiary.withValues(alpha: 0.1),
                      ),

                      // Edit Medical Profile
                      _buildMenuItem(
                        icon: Icons.medical_information_rounded,
                        iconColor: palette.primary,
                        title: "Medical Profile",
                        subtitle: "Update your health information",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) {
                                final profile = context
                                    .read<ProfileProvider>()
                                    .profile;
                                return ProfileSetupScreen(
                                  existingProfile: profile,
                                );
                              },
                            ),
                          );
                        },
                      ),
                      Divider(
                        height: 1,
                        color: palette.textTertiary.withValues(alpha: 0.1),
                      ),

                      // Notifications Toggle
                      _buildMenuItemWithSwitch(
                        icon: Icons.notifications_rounded,
                        iconColor: palette.warning,
                        title: "Notifications",
                        subtitle: "Daily medication reminders",
                        value: _notificationsEnabled,
                        onChanged: _setNotificationsEnabled,
                      ),
                      Divider(
                        height: 1,
                        color: palette.textTertiary.withValues(alpha: 0.1),
                      ),

                      // Theme Toggle (Mock)
                      _buildMenuItem(
                        icon: Icons.dark_mode_rounded,
                        iconColor: palette.primary,
                        title: "Appearance",
                        subtitle: _themeModeLabel(themeMode),
                        onTap: () {
                          _showThemePicker(context, themeModeProvider);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Data Management
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 150),
                child: GlassCard(
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: Icons.delete_sweep_rounded,
                        iconColor: palette.error,
                        title: "Clear Data",
                        subtitle: "Delete all local health logs",
                        onTap: _clearData,
                      ),
                      Divider(
                        height: 1,
                        color: palette.textTertiary.withValues(alpha: 0.1),
                      ),
                      _buildMenuItem(
                        icon: Icons.logout_rounded,
                        iconColor: palette.error,
                        title: "Log Out",
                        subtitle: "Sign out of your account",
                        onTap: _signOut,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // App Info
              FadeInUp(
                duration: const Duration(milliseconds: 400),
                delay: const Duration(milliseconds: 200),
                child: GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "About Reliv",
                          style: AppTheme.subHeader(
                            context: context,
                          ).copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Reliv is an AI-first health intelligence system designed to bridge the gap between daily actions and medical insights.",
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Version",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "1.0.0 (MVP)",
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light mode';
      case ThemeMode.dark:
        return 'Dark mode';
      case ThemeMode.system:
        return 'System default';
    }
  }

  Future<void> _showThemePicker(
    BuildContext context,
    ThemeModeProvider themeModeProvider,
  ) async {
    final palette = AppTheme.colors(context);
    final currentMode = themeModeProvider.themeMode;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.textTertiary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose appearance',
                  style: AppTheme.subHeader(context: context),
                ),
                const SizedBox(height: 8),
                _buildThemeOptionTile(
                  context,
                  label: 'System default',
                  mode: ThemeMode.system,
                  selectedMode: currentMode,
                  onSelected: () async {
                    await themeModeProvider.setThemeMode(ThemeMode.system);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
                _buildThemeOptionTile(
                  context,
                  label: 'Light mode',
                  mode: ThemeMode.light,
                  selectedMode: currentMode,
                  onSelected: () async {
                    await themeModeProvider.setThemeMode(ThemeMode.light);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
                _buildThemeOptionTile(
                  context,
                  label: 'Dark mode',
                  mode: ThemeMode.dark,
                  selectedMode: currentMode,
                  onSelected: () async {
                    await themeModeProvider.setThemeMode(ThemeMode.dark);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeOptionTile(
    BuildContext context, {
    required String label,
    required ThemeMode mode,
    required ThemeMode selectedMode,
    required VoidCallback onSelected,
  }) {
    final palette = AppTheme.colors(context);
    final isSelected = mode == selectedMode;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: AppTheme.body(context: context).copyWith(
          color: palette.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: isSelected ? palette.primary : palette.textTertiary,
      ),
      onTap: onSelected,
    );
  }

  // Menu Item Builder
  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final palette = AppTheme.colors(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            // Icon Badge
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iconColor.withValues(alpha: 0.1),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 16),
            // Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Chevron
            Icon(
              Icons.chevron_right,
              color: palette.textTertiary.withValues(alpha: 0.5),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  // Menu Item with Switch
  Widget _buildMenuItemWithSwitch({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final palette = AppTheme.colors(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Icon Badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.1),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          // Title & Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13, color: palette.textSecondary),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: palette.primary.withValues(alpha: 0.5),
            activeThumbColor: palette.primary,
          ),
        ],
      ),
    );
  }
}
