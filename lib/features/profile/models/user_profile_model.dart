import 'package:hive/hive.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 4)
class UserProfile extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int age;

  @HiveField(2)
  final String gender;

  @HiveField(3)
  final double weightKg;

  @HiveField(4)
  final double heightCm;

  @HiveField(5)
  final List<String> allergies;

  @HiveField(6)
  final List<String> conditions;

  @HiveField(7)
  final String? ethnicity;

  @HiveField(8)
  final String activityLevel;

  @HiveField(9)
  final String? sleepWindow;

  @HiveField(10)
  final List<String>? mealTimings;

  @HiveField(11)
  final String? stressLevel;

  @HiveField(12, defaultValue: false)
  bool isSynced;

  @HiveField(13)
  final String? healthGoal;

  @HiveField(14)
  final double? targetWeightKg;

  @HiveField(15)
  final double? bmi;

  @HiveField(16)
  final String? email;

  bool get needsSync => !isSynced;

  set needsSync(bool value) => isSynced = !value;

  double get computedBmi {
    if (heightCm <= 0) return bmi ?? 0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  String get bmiCategory {
    final value = bmi ?? computedBmi;
    if (value < 18.5) return 'Underweight';
    if (value < 25) return 'Normal';
    if (value < 30) return 'Overweight';
    return 'Obese';
  }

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
    this.healthGoal,
    this.targetWeightKg,
    double? bmi,
    this.email,
  })  : age = _clampInt(age, 1, 120),
        weightKg = _clampDouble(weightKg, 30, 300),
        heightCm = _clampDouble(heightCm, 100, 250),
        bmi = bmi ??
            _computeBmi(
              _clampDouble(weightKg, 30, 300),
              _clampDouble(heightCm, 100, 250),
            );

  Map<String, dynamic> toMap() {
    final bmiValue = bmi ?? computedBmi;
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
      'healthGoal': healthGoal,
      'targetWeightKg': targetWeightKg,
      'bmi': double.parse(bmiValue.toStringAsFixed(1)),
      'email': email,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final weight = (map['weightKg'] as num?)?.toDouble() ?? 70.0;
    final height = (map['heightCm'] as num?)?.toDouble() ?? 170.0;
    return UserProfile(
      name: map['name'] ?? '',
      age: (map['age'] as num?)?.round() ?? 30,
      gender: map['gender'] ?? '',
      weightKg: weight,
      heightCm: height,
      allergies: List<String>.from(map['allergies'] ?? []),
      conditions: List<String>.from(map['conditions'] ?? []),
      ethnicity: map['ethnicity'],
      activityLevel: map['activityLevel'] ?? 'Medium',
      sleepWindow: map['sleepWindow'],
      mealTimings: map['mealTimings'] != null
          ? List<String>.from(map['mealTimings'])
          : null,
      stressLevel: map['stressLevel'],
      isSynced: map['isSynced'] ?? false,
      healthGoal: map['healthGoal'] as String?,
      targetWeightKg: (map['targetWeightKg'] as num?)?.toDouble(),
      bmi: (map['bmi'] as num?)?.toDouble(),
      email: map['email'] as String?,
    );
  }

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    double? weightKg,
    double? heightCm,
    List<String>? allergies,
    List<String>? conditions,
    String? ethnicity,
    String? activityLevel,
    String? sleepWindow,
    List<String>? mealTimings,
    String? stressLevel,
    bool? isSynced,
    String? healthGoal,
    double? targetWeightKg,
    String? email,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      allergies: allergies ?? List.from(this.allergies),
      conditions: conditions ?? List.from(this.conditions),
      ethnicity: ethnicity ?? this.ethnicity,
      activityLevel: activityLevel ?? this.activityLevel,
      sleepWindow: sleepWindow ?? this.sleepWindow,
      mealTimings: mealTimings ?? this.mealTimings?.toList(),
      stressLevel: stressLevel ?? this.stressLevel,
      isSynced: isSynced ?? this.isSynced,
      healthGoal: healthGoal ?? this.healthGoal,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      email: email ?? this.email,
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

  static double _computeBmi(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }
}
