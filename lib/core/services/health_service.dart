import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

class HealthService {
  final Health _health = Health();
  bool _configured = false;
  Future<bool>? _permissionRequest;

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

  void _log(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  Future<bool> _ensureHealthConnectAvailable({
    bool promptToInstall = false,
  }) async {
    final status = await getHealthConnectStatus(
      promptToInstall: promptToInstall,
    );

    if (status == null) return true;
    return status == HealthConnectSdkStatus.sdkAvailable;
  }

  Future<HealthConnectSdkStatus?> getHealthConnectStatus({
    bool promptToInstall = false,
  }) async {
    await _ensureConfigured();
    if (!_isAndroid) return null;

    final status = await _health.getHealthConnectSdkStatus();
    _log('Health Connect status: $status');

    if (promptToInstall &&
        status == HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
      await _health.installHealthConnect();
    }

    return status;
  }

  Future<bool> requestPermissions() async {
    if (_permissionRequest != null) {
      return _permissionRequest!;
    }

    final requestFuture = _requestPermissionsInternal();
    _permissionRequest = requestFuture;
    try {
      return await requestFuture;
    } finally {
      _permissionRequest = null;
    }
  }

  Future<bool> _requestPermissionsInternal() async {
    await _ensureConfigured();
    final healthConnectReady = await _ensureHealthConnectAvailable(
      promptToInstall: true,
    );
    if (!healthConnectReady) {
      _log('Health Connect not available; cannot request permissions.');
      return false;
    }

    try {
      bool? hasPermissions = await _health.hasPermissions(
        types,
        permissions: permissions,
      );

      if (hasPermissions != true) {
        hasPermissions = await _health.requestAuthorization(
          types,
          permissions: permissions,
        );
      }

      final granted = hasPermissions ?? false;
      _log('Health permissions granted: $granted');
      return granted;
    } catch (e) {
      _log('Error requesting health permissions: $e');
      return false;
    }
  }

  Future<int> getTodaySteps({bool ensurePermissions = true}) async {
    await _ensureConfigured();
    if (!await _ensureHealthConnectAvailable()) {
      _log('Health Connect not available; returning 0 steps.');
      return 0;
    }

    if (ensurePermissions) {
      final hasPermissions = await requestPermissions();
      if (!hasPermissions) return 0;
    }

    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      final steps = await _health.getTotalStepsInInterval(midnight, now);
      if (steps != null && steps > 0) {
        _log('Steps from total interval: $steps');
        return steps;
      }

      // Fallback: sum raw step points if the aggregate API returns 0.
      final points = await _health.getHealthDataFromTypes(
        startTime: midnight,
        endTime: now,
        types: [HealthDataType.STEPS],
      );

      final total = points.fold<int>(0, (sum, point) {
        final value = point.value;
        if (value is NumericHealthValue) {
          return sum + value.numericValue.toInt();
        }
        return sum;
      });

      _log('Steps fallback points: ${points.length}, summed: $total');
      return total;
    } catch (e) {
      _log('Error fetching steps: $e');
      return 0;
    }
  }

  Future<double> getLatestHeartRate({
    bool ensurePermissions = true,
    int lookbackDays = 1,
  }) async {
    await _ensureConfigured();
    if (!await _ensureHealthConnectAvailable()) {
      _log('Health Connect not available; returning 0.0 heart rate.');
      return 0.0;
    }

    if (ensurePermissions) {
      final hasPermissions = await requestPermissions();
      if (!hasPermissions) return 0.0;
    }

    final now = DateTime.now();
    final start = now.subtract(Duration(days: lookbackDays));

    try {
      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        startTime: start,
        endTime: now,
        types: [HealthDataType.HEART_RATE],
      );

      if (healthData.isEmpty && lookbackDays < 7) {
        _log('No heart rate data for last $lookbackDays day(s), expanding');
        return getLatestHeartRate(ensurePermissions: false, lookbackDays: 7);
      }

      if (healthData.isEmpty) return 0.0;

      // Get the latest one
      healthData.sort((a, b) => b.dateTo.compareTo(a.dateTo));
      final latest = healthData.first.value as NumericHealthValue;
      final bpm = latest.numericValue.toDouble();
      _log('Latest heart rate: $bpm bpm');
      return bpm;
    } catch (e) {
      _log('Error fetching heart rate: $e');
      return 0.0;
    }
  }
}
