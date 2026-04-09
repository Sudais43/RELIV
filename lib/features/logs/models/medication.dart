import 'package:hive_flutter/hive_flutter.dart';

@HiveType(typeId: 0)
class Medication extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String dosage;
  @HiveField(3)
  final DateTime timeTaken;
  @HiveField(4)
  bool isSynced;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.timeTaken,
    this.isSynced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'timeTaken': timeTaken.toIso8601String(),
      'isSynced': true,
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'],
      name: map['name'],
      dosage: map['dosage'],
      timeTaken: DateTime.parse(map['timeTaken']),
      isSynced: true,
    );
  }
}
