/// Service for energy balance calculations using Mifflin-St Jeor formula.
///
/// Energy Balance = BMR (Resting) + Active Energy (Exercise)
/// BMR: What user burns just by existing (calculated once per day)
/// Active Energy: What user burns during logged workout (calculated per log)
class CalorieService {
  CalorieService._();

  static final CalorieService instance = CalorieService._();

  /// Calculates Basal Metabolic Rate (BMR) using Mifflin-St Jeor formula.
  ///
  /// BMR = (10 × weight_kg) + (6.25 × height_cm) − (5 × age) + C
  /// where C = 5 for men, −161 for women
  ///
  /// Inputs can be strings (from UI controllers) and are safely parsed.
  /// If parsing fails, returns a safe default.
  ///
  /// Returns BMR in kcal/day.
  double calculateBMR({
    String? weightStr,
    String? heightStr,
    String? ageStr,
    String? gender, // 'male' or 'female'
  }) {
    if (weightStr == null || heightStr == null || ageStr == null || gender == null) {
      return 0.0;
    }

    final weight = _safeParseDouble(weightStr);
    final height = _safeParseDouble(heightStr);
    final age = _safeParseInt(ageStr);

    if (weight <= 0 || height <= 0 || age <= 0) {
      return 0.0;
    }

    final normalizedGender = gender.toLowerCase().trim();
    final genderConstant = normalizedGender == 'female' ? -161.0 : 5.0;

    return (10 * weight) + (6.25 * height) - (5 * age) + genderConstant;
  }

  /// Calculates active energy burn using the MET formula.
  ///
  /// Active Energy = (MET × 3.5 × weight_kg / 200) × duration_mins
  ///
  /// This is the standard formula used in exercise science.
  /// - MET: Metabolic Equivalent of Task (intensity multiplier)
  /// - weight_kg: User's weight in kilograms
  /// - duration_mins: Exercise duration in minutes
  ///
  /// Inputs can be strings and are safely parsed.
  /// Returns calories burned during exercise.
  double calculateActiveBurn({
    String? metStr,
    String? weightStr,
    String? durationMinsStr,
  }) {
    if (metStr == null || weightStr == null || durationMinsStr == null) {
      return 0.0;
    }

    final met = _safeParseDouble(metStr);
    final weight = _safeParseDouble(weightStr);
    final durationMins = _safeParseInt(durationMinsStr);

    if (met <= 0 || weight <= 0 || durationMins <= 0) {
      return 0.0;
    }

    return (met * 3.5 * weight / 200) * durationMins;
  }

  /// Calculates total energy expenditure: BMR + Active Energy.
  ///
  /// This is the complete energy balance calculation.
  /// - BMR: Daily resting metabolic rate
  /// - Active Energy: Calories burned during exercise
  ///
  /// Useful for understanding total daily energy expenditure when
  /// combined with a day's logged exercises.
  ///
  /// Returns total calories in kcal.
  double calculateTotalBurn({
    String? weightStr,
    String? heightStr,
    String? ageStr,
    String? genderStr,
    String? metStr,
    String? durationMinsStr,
  }) {
    final bmr = calculateBMR(
      weightStr: weightStr,
      heightStr: heightStr,
      ageStr: ageStr,
      gender: genderStr,
    );

    final activeBurn = calculateActiveBurn(
      metStr: metStr,
      weightStr: weightStr,
      durationMinsStr: durationMinsStr,
    );

    if (bmr == 0.0 && activeBurn == 0.0) {
      return 0.0;
    }

    return bmr + activeBurn;
  }

  double calculateTotalBurned({
    String? weightStr,
    String? heightStr,
    String? ageStr,
    String? genderStr,
    String? metStr,
    String? durationMinsStr,
  }) {
    return calculateTotalBurn(
      weightStr: weightStr,
      heightStr: heightStr,
      ageStr: ageStr,
      genderStr: genderStr,
      metStr: metStr,
      durationMinsStr: durationMinsStr,
    );
  }

  /// Safe double parsing with fallback default.
  double _safeParseDouble(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    try {
      final parsed = double.parse(value.trim());
      return parsed.isNaN || parsed.isInfinite ? 0.0 : parsed;
    } catch (e) {
      return 0.0;
    }
  }

  /// Safe int parsing with fallback default.
  int _safeParseInt(String? value) {
    if (value == null || value.isEmpty) return 0;
    try {
      return int.parse(value.trim());
    } catch (e) {
      return 0;
    }
  }

  /// Validates that all inputs are reasonable before calculation.
  /// Useful for pre-flight checks in UI.
  ///
  /// Returns a map with validation results:
  /// ```dart
  /// {
  ///   'isValid': bool,
  ///   'errors': List<String>,
  /// }
  /// ```
  Map<String, dynamic> validateInputs({
    required String weightStr,
    required String heightStr,
    required String ageStr,
    required String genderStr,
    required String metStr,
    required String durationMinsStr,
  }) {
    final errors = <String>[];

    final weight = _safeParseDouble(weightStr);
    if (weight <= 0 || weight > 300) {
      errors.add('Weight must be between 1 and 300 kg.');
    }

    final height = _safeParseDouble(heightStr);
    if (height <= 0 || height > 300) {
      errors.add('Height must be between 1 and 300 cm.');
    }

    final age = _safeParseInt(ageStr);
    if (age < 1 || age > 150) {
      errors.add('Age must be between 1 and 150 years.');
    }

    if (!['male', 'female'].contains(genderStr.toLowerCase())) {
      errors.add('Gender must be "male" or "female".');
    }

    final met = _safeParseDouble(metStr);
    if (met <= 0 || met > 25) {
      errors.add('MET must be between 0.1 and 25.');
    }

    final durationMins = _safeParseInt(durationMinsStr);
    if (durationMins < 1 || durationMins > 1440) {
      errors.add('Duration must be between 1 and 1440 minutes.');
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }
}

class CalculationService {
  CalculationService._();

  static final CalculationService instance = CalculationService._();

  double calculateBMR({
    required String weightStr,
    required String heightStr,
    required String ageStr,
    required String gender,
  }) {
    return CalorieService.instance.calculateBMR(
      weightStr: weightStr,
      heightStr: heightStr,
      ageStr: ageStr,
      gender: gender,
    );
  }

  double calculateActiveBurn({
    required String metStr,
    required String weightStr,
    required String durationMinsStr,
  }) {
    return CalorieService.instance.calculateActiveBurn(
      metStr: metStr,
      weightStr: weightStr,
      durationMinsStr: durationMinsStr,
    );
  }

  double calculateTotalBurn({
    required String weightStr,
    required String heightStr,
    required String ageStr,
    required String genderStr,
    required String metStr,
    required String durationMinsStr,
  }) {
    return CalorieService.instance.calculateTotalBurn(
      weightStr: weightStr,
      heightStr: heightStr,
      ageStr: ageStr,
      genderStr: genderStr,
      metStr: metStr,
      durationMinsStr: durationMinsStr,
    );
  }

  Map<String, dynamic> validateInputs({
    required String weightStr,
    required String heightStr,
    required String ageStr,
    required String genderStr,
    required String metStr,
    required String durationMinsStr,
  }) {
    return CalorieService.instance.validateInputs(
      weightStr: weightStr,
      heightStr: heightStr,
      ageStr: ageStr,
      genderStr: genderStr,
      metStr: metStr,
      durationMinsStr: durationMinsStr,
    );
  }
}
