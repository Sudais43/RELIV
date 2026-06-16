import 'package:hive/hive.dart';

part 'cached_insights_model.g.dart';

@HiveType(typeId: 21)
class CachedInsights extends HiveObject {
  @HiveField(0)
  final String chatResponse;

  @HiveField(1)
  final bool hasSuggestion;

  @HiveField(2)
  final String suggestionCategory;

  @HiveField(3)
  final String? suggestionTitle;

  @HiveField(4)
  final String? suggestionDescription;

  @HiveField(5)
  final List<String> suggestionItems;

  @HiveField(6)
  final Map<String, String> suggestionMetrics;

  @HiveField(7)
  final String logFingerprint;

  @HiveField(8)
  final DateTime cachedAt;

  @HiveField(9)
  final List<DietDrugInteraction> dietDrugInteractions;

  CachedInsights({
    required this.chatResponse,
    this.hasSuggestion = false,
    this.suggestionCategory = 'none',
    this.suggestionTitle,
    this.suggestionDescription,
    this.suggestionItems = const [],
    this.suggestionMetrics = const {},
    required this.logFingerprint,
    DateTime? cachedAt,
    this.dietDrugInteractions = const [],
  }) : cachedAt = cachedAt ?? DateTime.now();
}

@HiveType(typeId: 22)
class DietDrugInteraction extends HiveObject {
  @HiveField(0)
  final String medication;

  @HiveField(1)
  final String foodOrActivity;

  @HiveField(2)
  final String severity; // low | moderate | high

  @HiveField(3)
  final String advice;

  DietDrugInteraction({
    required this.medication,
    required this.foodOrActivity,
    required this.severity,
    required this.advice,
  });
}
