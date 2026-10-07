// lib/core/utils/system_diagnostics.dart
/// SYSTEM DIAGNOSTICS UTILITY
/// 
/// Purpose: Debug helper to verify all systems are working correctly
/// Usage: Call runSystemDiagnostics() from a button to print system health
/// 
/// ⚠️ IMPORTANT: Remove this file before production deployment
library;


import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../features/medication/data/models/medication_model.dart';
import '../../../features/nutrition/data/models/food_model.dart';
import '../../../features/activity/data/models/activity_model.dart';
import '../../../features/profile/data/models/user_profile_model.dart';

class SystemDiagnostics {
  static final _notificationsPlugin = FlutterLocalNotificationsPlugin();

  /// Run complete system diagnostics and print results to console
  static Future<void> run() async {
    debugPrint("\n╔═══════════════════════════════════════════════════════╗");
    debugPrint("║        RELIV SYSTEM DIAGNOSTICS REPORT               ║");
    debugPrint("╚═══════════════════════════════════════════════════════╝\n");

    // ════════════════════════════════════════════════════════════════
    // PART 1: HIVE BOX ANALYSIS
    // ════════════════════════════════════════════════════════════════
    debugPrint("📦 HIVE DATABASE STATUS:");
    debugPrint("═" * 55);

    try {
      // Check if Hive is initialized
      if (!Hive.isBoxOpen('medications')) {
        debugPrint("❌ CRITICAL: Hive boxes not opened!");
        return;
      }

      // Medications Box
      final medBox = Hive.box<Medication>('medications');
      debugPrint("💊 Medications Box: ${medBox.length} items");
      if (medBox.isNotEmpty) {
        debugPrint("   Sample data:");
        for (var i = 0; i < medBox.length && i < 3; i++) {
          final med = medBox.getAt(i);
          debugPrint("   [$i] ${med?.name} - ${med?.dosage} at ${med?.time}");
        }
      }

      // Food Logs Box
      final foodBox = Hive.box<FoodLog>('food_logs');
      debugPrint("🍎 Food Logs Box: ${foodBox.length} items");
      if (foodBox.isNotEmpty) {
        final recent = foodBox.getAt(foodBox.length - 1);
        debugPrint("   Latest: ${recent?.mealName} (${recent?.mealType}) - ${recent?.calories ?? 0} cal");
      }

      // Activity Logs Box
      final activityBox = Hive.box<ActivityLog>('activity_logs');
      debugPrint("🏃 Activity Logs Box: ${activityBox.length} items");
      if (activityBox.isNotEmpty) {
        final recent = activityBox.getAt(activityBox.length - 1);
        debugPrint("   Latest: ${recent?.activityName} - ${recent?.durationMinutes}min (${recent?.caloriesBurned ?? 0} cal)");
      }

      // User Profile Box
      final profileBox = Hive.box<UserProfile>('user_profile');
      debugPrint("👤 User Profile Box: ${profileBox.length} items");
      if (profileBox.isNotEmpty) {
        final profile = profileBox.get('current_user');
        debugPrint("   Name: ${profile?.name ?? 'Not Set'}");
        debugPrint("   Age: ${profile?.age ?? 'Not Set'}");
        debugPrint("   Height: ${profile?.heightCm ?? 0} cm");
        debugPrint("   Weight: ${profile?.weightKg ?? 0} kg");
        debugPrint("   Gender: ${profile?.gender ?? 'Not Set'}");
        debugPrint("   Allergies: ${profile?.allergies.join(', ') ?? 'None'}");
        debugPrint("   Conditions: ${profile?.conditions.join(', ') ?? 'None'}");
      }

      // Settings Box
      final settingsBox = Hive.box('settings');
      debugPrint("⚙️  Settings Box: ${settingsBox.length} items");
      final onboarded = settingsBox.get('onboarding_complete', defaultValue: false);
      debugPrint("   Onboarding Complete: $onboarded");

      debugPrint("");
    } catch (e) {
      debugPrint("❌ ERROR reading Hive boxes: $e");
    }

    // ════════════════════════════════════════════════════════════════
    // PART 2: FIREBASE AUTH STATUS
    // ════════════════════════════════════════════════════════════════
    debugPrint("🔐 FIREBASE AUTH STATUS:");
    debugPrint("═" * 55);

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        debugPrint("❌ NOT AUTHENTICATED");
        debugPrint("   No active user found");
      } else {
        debugPrint("✅ AUTHENTICATED");
        debugPrint("   User ID: ${user.uid}");
        debugPrint("   Email: ${user.email ?? 'No email'}");
        debugPrint("   Is Email Verified: ${user.emailVerified}");
        debugPrint("   Metadata: ${user.metadata}");
      }

      debugPrint("");
    } catch (e) {
      debugPrint("❌ ERROR checking Firebase auth: $e");
    }

    // ════════════════════════════════════════════════════════════════
    // PART 3: NOTIFICATION STATUS
    // ════════════════════════════════════════════════════════════════
    debugPrint("🔔 NOTIFICATION SYSTEM STATUS:");
    debugPrint("═" * 55);

    try {
      // Get pending notifications
      final pendingNotifications = await _notificationsPlugin.pendingNotificationRequests();
      
      debugPrint("Pending Notifications: ${pendingNotifications.length}");
      
      if (pendingNotifications.isEmpty) {
        debugPrint("   ⚠️  No scheduled notifications found");
        debugPrint("   This is NORMAL if no medications are added");
      } else {
        debugPrint("   Scheduled reminders:");
        for (var notification in pendingNotifications) {
          debugPrint("   [ID ${notification.id}] ${notification.title}");
          debugPrint("      Body: ${notification.body}");
        }
      }

      // Check permission status (Android 13+)
      final activeNotifications = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.getActiveNotifications();

      if (activeNotifications != null) {
        debugPrint("   Active Notifications: ${activeNotifications.length}");
      }

      debugPrint("");
    } catch (e) {
      debugPrint("❌ ERROR checking notifications: $e");
      debugPrint("   Note: Some features require device-specific permissions");
    }

    // ════════════════════════════════════════════════════════════════
    // PART 4: DATA CONSISTENCY CHECKS
    // ════════════════════════════════════════════════════════════════
    debugPrint("🔍 DATA CONSISTENCY CHECKS:");
    debugPrint("═" * 55);

    try {
      final medBox = Hive.box<Medication>('medications');
      final pendingNotifications = await _notificationsPlugin.pendingNotificationRequests();

      // Check: Every medication should have a notification
      final orphanedMeds = <String>[];
      final notificationIds = pendingNotifications.map((n) => n.id).toSet();

      for (var i = 0; i < medBox.length; i++) {
        if (!notificationIds.contains(i)) {
          final med = medBox.getAt(i);
          orphanedMeds.add("${med?.name} (ID: $i)");
        }
      }

      if (orphanedMeds.isEmpty) {
        debugPrint("✅ All medications have scheduled notifications");
      } else {
        debugPrint("⚠️  Medications WITHOUT notifications:");
        for (var med in orphanedMeds) {
          debugPrint("   - $med");
        }
        debugPrint("   → This may happen if notifications were cancelled manually");
      }

      // Check: Notification IDs should match medication indices
      final extraNotifications = <int>[];
      for (var notification in pendingNotifications) {
        if (notification.id >= medBox.length) {
          extraNotifications.add(notification.id);
        }
      }

      if (extraNotifications.isEmpty) {
        debugPrint("✅ All notifications have corresponding medications");
      } else {
        debugPrint("⚠️  Notifications WITHOUT medications:");
        for (var id in extraNotifications) {
          debugPrint("   - Notification ID: $id");
        }
        debugPrint("   → These should be cleaned up");
      }

      debugPrint("");
    } catch (e) {
      debugPrint("❌ ERROR during consistency checks: $e");
    }

    // ════════════════════════════════════════════════════════════════
    // SUMMARY
    // ════════════════════════════════════════════════════════════════
    debugPrint("╔═══════════════════════════════════════════════════════╗");
    debugPrint("║              END OF DIAGNOSTICS REPORT                ║");
    debugPrint("╚═══════════════════════════════════════════════════════╝\n");
  }

  /// Quick health check - returns true if all critical systems are working
  static Future<bool> healthCheck() async {
    try {
      // Check 1: Hive boxes are open
      if (!Hive.isBoxOpen('medications')) return false;
      if (!Hive.isBoxOpen('moods')) return false;
      if (!Hive.isBoxOpen('food_logs')) return false;
      if (!Hive.isBoxOpen('activity_logs')) return false;
      if (!Hive.isBoxOpen('user_profile')) return false;
      if (!Hive.isBoxOpen('settings')) return false;

      // Check 2: Can read from boxes
      final _ = Hive.box<Medication>('medications').length;

      // Check 3: Firebase is initialized
      final _ = FirebaseAuth.instance.currentUser;
      // User can be null if not logged in, that's OK

      return true;
    } catch (e) {
      debugPrint("❌ Health check failed: $e");
      return false;
    }
  }
}
