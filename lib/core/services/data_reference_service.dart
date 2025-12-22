/// Data Reference Service
/// Provides common Pakistani foods with calorie information
class DataReferenceService {
  static final List<Map<String, dynamic>> commonFoods = [
    // Pakistani Staples
    {'name': 'Chicken Biryani (1 plate)', 'calories': 450},
    {'name': 'Mutton Biryani (1 plate)', 'calories': 550},
    {'name': 'Vegetable Biryani (1 plate)', 'calories': 350},
    {'name': 'Plain Rice (1 cup)', 'calories': 200},
    {'name': 'Roti (1 piece)', 'calories': 70},
    {'name': 'Naan (1 piece)', 'calories': 130},
    {'name': 'Paratha (1 piece)', 'calories': 180},
    
    // Curries & Gravies
    {'name': 'Chicken Karahi (1 bowl)', 'calories': 350},
    {'name': 'Mutton Karahi (1 bowl)', 'calories': 450},
    {'name': 'Chicken Tikka Masala (1 bowl)', 'calories': 380},
    {'name': 'Dal Chawal (1 plate)', 'calories': 300},
    {'name': 'Chana Masala (1 bowl)', 'calories': 250},
    {'name': 'Palak Paneer (1 bowl)', 'calories': 280},
    {'name': 'Nihari (1 bowl)', 'calories': 400},
    {'name': 'Haleem (1 bowl)', 'calories': 380},
    
    // Breakfast Items
    {'name': 'Paratha with Anda (1 serving)', 'calories': 320},
    {'name': 'Halwa Puri (1 plate)', 'calories': 450},
    {'name': 'Chana Puri (1 plate)', 'calories': 420},
    {'name': 'Omelette (2 eggs)', 'calories': 180},
    {'name': 'Anda Paratha (1 piece)', 'calories': 290},
    
    // Snacks
    {'name': 'Samosa (1 piece)', 'calories': 130},
    {'name': 'Pakora (3 pieces)', 'calories': 150},
    {'name': 'Biscuit (1 packet)', 'calories': 120},
    {'name': 'Chips (small packet)', 'calories': 150},
    
    // Beverages
    {'name': 'Chai (1 cup with sugar)', 'calories': 80},
    {'name': 'Chai (1 cup without sugar)', 'calories': 20},
    {'name': 'Lassi (1 glass)', 'calories': 150},
    {'name': 'Mango Juice (1 glass)', 'calories': 120},
    {'name': 'Soft Drink (1 can)', 'calories': 140},
    
    // Desserts
    {'name': 'Gulab Jamun (2 pieces)', 'calories': 180},
    {'name': 'Jalebi (3 pieces)', 'calories': 200},
    {'name': 'Kheer (1 bowl)', 'calories': 220},
    {'name': 'Gajar Halwa (1 bowl)', 'calories': 280},
    
    // Common Western/Fast Food
    {'name': 'Burger (chicken)', 'calories': 350},
    {'name': 'Pizza (1 slice)', 'calories': 280},
    {'name': 'Pasta (1 bowl)', 'calories': 320},
    {'name': 'Fried Chicken (1 piece)', 'calories': 250},
    {'name': 'French Fries (medium)', 'calories': 340},
    
    // Fruits
    {'name': 'Banana (1 medium)', 'calories': 105},
    {'name': 'Apple (1 medium)', 'calories': 95},
    {'name': 'Mango (1 medium)', 'calories': 150},
    {'name': 'Orange (1 medium)', 'calories': 62},
    {'name': 'Watermelon (1 cup)', 'calories': 46},
  ];

  /// Search foods by query
  static List<Map<String, dynamic>> searchFoods(String query) {
    if (query.isEmpty) return commonFoods;
    
    final lowerQuery = query.toLowerCase();
    return commonFoods.where((food) {
      final name = (food['name'] as String).toLowerCase();
      return name.contains(lowerQuery);
    }).toList();
  }

  /// Get food by exact name
  static Map<String, dynamic>? getFoodByName(String name) {
    try {
      return commonFoods.firstWhere(
        (food) => food['name'] == name,
      );
    } catch (e) {
      return null;
    }
  }

  // ============= ACTIVITY DATA =============
  
  /// Common activities with MET (Metabolic Equivalent of Task) values
  static final List<Map<String, dynamic>> commonActivities = [
    {'name': 'Walking', 'met': 3.5},
    {'name': 'Running', 'met': 8.0},
    {'name': 'Gym', 'met': 5.0},
    {'name': 'Cricket', 'met': 6.0},
    {'name': 'Yoga', 'met': 2.5},
    {'name': 'Cycling', 'met': 7.0},
    {'name': 'Swimming', 'met': 7.5},
    {'name': 'Football', 'met': 7.0},
    {'name': 'Badminton', 'met': 5.5},
    {'name': 'Dancing', 'met': 4.5},
  ];

  /// Search activities by query
  static List<Map<String, dynamic>> searchActivities(String query) {
    if (query.isEmpty) return commonActivities;
    
    final lowerQuery = query.toLowerCase();
    return commonActivities.where((activity) {
      final name = (activity['name'] as String).toLowerCase();
      return name.contains(lowerQuery);
    }).toList();
  }

  /// Calculate calories burned using MET formula
  /// Formula: Calories = MET × Weight (kg) × Duration (hours)
  /// Assumes average weight of 70kg if not provided
  static int calculateCaloriesBurned({
    required String activityName,
    required int durationMinutes,
    double? weightKg,
  }) {
    // Find MET value for activity
    double met = 5.0; // Default moderate intensity
    
    try {
      final activity = commonActivities.firstWhere(
        (a) => (a['name'] as String).toLowerCase() == activityName.toLowerCase(),
      );
      met = activity['met'] as double;
    } catch (e) {
      // Use default if activity not found
    }
    
    // Use provided weight or default to 70kg (average adult)
    final weight = weightKg ?? 70.0;
    
    // Convert minutes to hours
    final hours = durationMinutes / 60.0;
    
    // Calculate calories: MET × weight × hours
    final calories = (met * weight * hours).round();
    
    return calories;
  }
}
