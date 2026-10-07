import 'dart:convert';

enum HealthSuggestionCategory {
  none,
  healthSuggestion,
  mealPlan,
  exercisePlan,
}

extension HealthSuggestionCategoryX on HealthSuggestionCategory {
  static HealthSuggestionCategory fromString(String? value) {
    switch ((value ?? '').trim()) {
      case 'healthSuggestion':
        return HealthSuggestionCategory.healthSuggestion;
      case 'mealPlan':
        return HealthSuggestionCategory.mealPlan;
      case 'exercisePlan':
        return HealthSuggestionCategory.exercisePlan;
      default:
        return HealthSuggestionCategory.none;
    }
  }

  String get apiValue {
    switch (this) {
      case HealthSuggestionCategory.healthSuggestion:
        return 'healthSuggestion';
      case HealthSuggestionCategory.mealPlan:
        return 'mealPlan';
      case HealthSuggestionCategory.exercisePlan:
        return 'exercisePlan';
      case HealthSuggestionCategory.none:
        return 'none';
    }
  }

  String get label {
    switch (this) {
      case HealthSuggestionCategory.healthSuggestion:
        return 'Health guidance';
      case HealthSuggestionCategory.mealPlan:
        return 'Meal plan';
      case HealthSuggestionCategory.exercisePlan:
        return 'Exercise plan';
      case HealthSuggestionCategory.none:
        return 'No suggestion';
    }
  }
}

class HealthAssistantSuggestionData {
  final String title;
  final String description;
  final List<String> items;
  final Map<String, String> metrics;

  const HealthAssistantSuggestionData({
    required this.title,
    required this.description,
    required this.items,
    required this.metrics,
  });

  factory HealthAssistantSuggestionData.fromMap(Map<String, dynamic> map) {
    return HealthAssistantSuggestionData(
      title: _stringify(map['title']).isNotEmpty
          ? _stringify(map['title'])
          : 'Suggested plan',
      description: _stringify(map['description']),
      items: (map['items'] as List? ?? const [])
          .map(_stringify)
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false),
      metrics: (map['metrics'] as Map? ?? const {})
          .map((key, value) => MapEntry(key.toString().trim(), _stringify(value).trim()))
        ..removeWhere((key, value) => key.isEmpty && value.isEmpty),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'items': items,
      'metrics': metrics,
    };
  }

  String? metricValue(Iterable<String> keys) {
    for (final key in keys) {
      final value = metrics[key];
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }

  bool get hasRiskMetrics {
    return metrics.keys.any(_isRiskMetricKey);
  }

  List<MapEntry<String, String>> get highlightedMetrics {
    final entries = metrics.entries.toList();
    entries.sort((left, right) {
      final leftScore = _metricPriority(left.key);
      final rightScore = _metricPriority(right.key);
      if (leftScore != rightScore) {
        return leftScore.compareTo(rightScore);
      }
      return left.key.compareTo(right.key);
    });
    return entries;
  }

  static bool _isRiskMetricKey(String key) {
    final lower = key.toLowerCase();
    return lower.contains('risk') ||
        lower.contains('confidence') ||
        lower.contains('warning') ||
        lower.contains('avoid') ||
        lower.contains('caution') ||
        lower.contains('nextstep') ||
        lower.contains('contraindicat') ||
        lower.contains('interaction') ||
        lower.contains('severity');
  }

  static int _metricPriority(String key) {
    final lower = key.toLowerCase();
    if (lower.contains('risk') || lower.contains('severity')) return 0;
    if (lower.contains('confidence')) return 1;
    if (lower.contains('warning') || lower.contains('caution')) return 2;
    if (lower.contains('avoid') || lower.contains('contraindicat')) return 3;
    if (lower.contains('nextstep') || lower.contains('next step')) return 4;
    return 5;
  }

  static String _stringify(dynamic value) {
    if (value == null) return '';
    if (value is String) return value.trim();
    if (value is num || value is bool) return value.toString();
    if (value is Map || value is List) return jsonEncode(value);
    return value.toString().trim();
  }
}

class HealthAssistantResponse {
  final String chatResponse;
  final bool hasSuggestion;
  final HealthSuggestionCategory suggestionCategory;
  final HealthAssistantSuggestionData? suggestionData;

  const HealthAssistantResponse({
    required this.chatResponse,
    required this.hasSuggestion,
    required this.suggestionCategory,
    required this.suggestionData,
  });

  factory HealthAssistantResponse.fromMap(Map<String, dynamic> map) {
    final rawSuggestionData = map['suggestionData'];
    return HealthAssistantResponse(
      chatResponse: HealthAssistantSuggestionData._stringify(map['chatResponse']),
      hasSuggestion: map['hasSuggestion'] == true,
      suggestionCategory: HealthSuggestionCategoryX.fromString(
        map['suggestionCategory']?.toString(),
      ),
      suggestionData: rawSuggestionData is Map<String, dynamic>
          ? HealthAssistantSuggestionData.fromMap(rawSuggestionData)
          : rawSuggestionData is Map
              ? HealthAssistantSuggestionData.fromMap(
                  Map<String, dynamic>.from(rawSuggestionData),
                )
              : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'chatResponse': chatResponse,
      'hasSuggestion': hasSuggestion,
      'suggestionCategory': suggestionCategory.apiValue,
      'suggestionData': suggestionData?.toMap(),
    };
  }

  bool get hasStructuredSuggestion => hasSuggestion && suggestionData != null;

  bool get isMealPlan => suggestionCategory == HealthSuggestionCategory.mealPlan;

  bool get isExercisePlan =>
      suggestionCategory == HealthSuggestionCategory.exercisePlan;

  bool get isHealthSuggestion =>
      suggestionCategory == HealthSuggestionCategory.healthSuggestion;

  bool get isEmptySuggestion => !hasStructuredSuggestion;

  String? get riskLevel => suggestionData?.metricValue([
        'riskLevel',
        'risk',
        'severity',
      ]);

  String? get confidence => suggestionData?.metricValue([
        'confidence',
        'confidenceScore',
        'certainty',
      ]);

  List<MapEntry<String, String>> get highlightedMetrics =>
      suggestionData?.highlightedMetrics ?? const [];
}