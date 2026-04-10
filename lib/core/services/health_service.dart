import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthService {
  final Health _health = Health();

  static final List<HealthDataType> types = [
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
    HealthDataType.ACTIVE_ENERGY_BURNED,
  ];

  final List<HealthDataAccess> permissions = [
    HealthDataAccess.READ,
    HealthDataAccess.READ,
    HealthDataAccess.READ,
  ];

  Future<bool> requestPermissions() async {
    // Permission handler for Android 13+ and iOS
    await Permission.activityRecognition.request();
    await Permission.sensors.request();

    bool? hasPermissions = await _health.hasPermissions(types, permissions: permissions);
    
    if (hasPermissions != true) {
      hasPermissions = await _health.requestAuthorization(types, permissions: permissions);
    }
    
    return hasPermissions ?? false;
  }

  Future<int> getTodaySteps() async {
    bool hasPermissions = await requestPermissions();
    if (!hasPermissions) return 0;

    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      int? steps = await _health.getTotalStepsInInterval(midnight, now);
      return steps ?? 0;
    } catch (e) {
      print("Error fetching steps: $e");
      return 0;
    }
  }

  Future<double> getLatestHeartRate() async {
    bool hasPermissions = await requestPermissions();
    if (!hasPermissions) return 0.0;

    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    try {
      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: [HealthDataType.HEART_RATE],
      );

      if (healthData.isEmpty) return 0.0;
      
      // Get the latest one
      healthData.sort((a, b) => b.dateTo.compareTo(a.dateTo));
      final latest = healthData.first.value as NumericHealthValue;
      return latest.numericValue.toDouble();
    } catch (e) {
      print("Error fetching heart rate: $e");
      return 0.0;
    }
  }
}
