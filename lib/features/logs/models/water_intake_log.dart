import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'water_intake_log.g.dart';

@HiveType(typeId: 12)
class WaterIntakeLog extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final int amount; // Number of glasses

  @HiveField(3, defaultValue: false)
  bool isSynced;

  WaterIntakeLog({
    String? id,
    required this.timestamp,
    this.amount = 1,
    this.isSynced = false,
  }) : id = id ?? 'WTR_${const Uuid().v4()}';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'amount': amount,
      'isSynced': isSynced,
    };
  }

  factory WaterIntakeLog.fromMap(Map<String, dynamic> map) {
    return WaterIntakeLog(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      amount: map['amount'] ?? 1,
      isSynced: map['isSynced'] ?? false,
    );
  }
}
