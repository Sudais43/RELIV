import 'package:hive/hive.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 4) // Unique ID
class UserProfile extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int age;

  @HiveField(2)
  final String gender; // "Male", "Female", "Other"

  @HiveField(3)
  final double weightKg;

  @HiveField(4)
  final double heightCm;

  @HiveField(5)
  final List<String> allergies; // e.g., ["Peanuts", "Penicillin"]

  @HiveField(6)
  final List<String> conditions; // e.g., ["Diabetes"]

  @HiveField(7)
  final String? ethnicity;

  @HiveField(8)
  final String activityLevel; // "Low", "Medium", "High"

  @HiveField(9)
  final String? sleepWindow; // e.g. "22:00-06:00"

  @HiveField(10)
  final List<String>? mealTimings; // e.g. ["08:00", "13:00", "19:00"]

  @HiveField(11)
  final String? stressLevel; // "Low", "Moderate", "High"

  @HiveField(12, defaultValue: false)
  bool isSynced;

  bool get needsSync => !isSynced;

  set needsSync(bool value) => isSynced = !value;

  UserProfile({
    required this.name,
    required int age,
    required this.gender,
    required double weightKg,
    required double heightCm,
    required this.allergies,
    required this.conditions,
    this.ethnicity,
    this.activityLevel = 'Medium',
    this.sleepWindow,
    this.mealTimings,
    this.stressLevel,
    this.isSynced = false,
  })  : age = _clampInt(age, 1, 120),
        weightKg = _clampDouble(weightKg, 30, 300),
        heightCm = _clampDouble(heightCm, 100, 250);

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'weightKg': weightKg,
      'heightCm': heightCm,
      'allergies': allergies,
      'conditions': conditions,
      'ethnicity': ethnicity,
      'activityLevel': activityLevel,
      'sleepWindow': sleepWindow,
      'mealTimings': mealTimings,
      'stressLevel': stressLevel,
      'isSynced': isSynced,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      age: (map['age'] as num?)?.round() ?? 30,
      gender: map['gender'] ?? '',
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 70.0,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 170.0,
      allergies: List<String>.from(map['allergies'] ?? []),
      conditions: List<String>.from(map['conditions'] ?? []),
      ethnicity: map['ethnicity'],
      activityLevel: map['activityLevel'] ?? 'Medium',
      sleepWindow: map['sleepWindow'],
      mealTimings: map['mealTimings'] != null ? List<String>.from(map['mealTimings']) : null,
      stressLevel: map['stressLevel'],
      isSynced: map['isSynced'] ?? false,
    );
  }

  static int _clampInt(int value, int min, int max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  static double _clampDouble(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }
}
