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

  UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.weightKg,
    required this.heightCm,
    required this.allergies,
    required this.conditions,
    this.ethnicity,
    this.activityLevel = 'Medium',
    this.sleepWindow,
    this.mealTimings,
    this.stressLevel,
  });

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
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] ?? '',
      age: map['age'] ?? 0,
      gender: map['gender'] ?? '',
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 0.0,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 0.0,
      allergies: List<String>.from(map['allergies'] ?? []),
      conditions: List<String>.from(map['conditions'] ?? []),
      ethnicity: map['ethnicity'],
      activityLevel: map['activityLevel'] ?? 'Medium',
      sleepWindow: map['sleepWindow'],
      mealTimings: map['mealTimings'] != null ? List<String>.from(map['mealTimings']) : null,
      stressLevel: map['stressLevel'],
    );
  }
}
