import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../features/activity/models/activity_model.dart';
import '../../features/ai/models/health_assistant_response.dart';
import '../../features/ai/services/health_assistant_service.dart';
import '../../features/analytics/models/cached_insights_model.dart';
import '../../features/medication/models/medication_model.dart';
import '../../features/nutrition/models/food_model.dart';
import '../../features/workout/models/workout_log_model.dart';
import 'sync_service.dart';
import 'user_hive_scope.dart';

/// Caches AI insights locally and only calls Genkit when logs change or the
/// user explicitly refreshes — reducing token burn.
class InsightsService {
  InsightsService._();

  static final InsightsService instance = InsightsService._();

  static const _cacheKey = 'latest_insights';

  CachedInsights? get cached {
    if (!UserHiveScope.isActive) return null;
    return UserHive.box<CachedInsights>('insights_cache').get(_cacheKey);
  }

  String computeLogFingerprint() {
    if (!UserHiveScope.isActive) return '';

    final parts = <String>[];

    void addFromBox<T>(String name, DateTime? Function(T item) ts) {
      try {
        final box = UserHive.box<T>(name);
        parts.add('$name:${box.length}');
        for (final item in box.values) {
          final t = ts(item);
          if (t != null) parts.add(t.toIso8601String());
        }
      } catch (_) {}
    }

    addFromBox<FoodLog>('food_logs', (f) => f.timestamp);
    addFromBox<WorkoutLog>('workout_logs', (w) => w.timestamp);
    addFromBox<Medication>('medications', (_) => null);
    addFromBox<ActivityLog>('activity_logs', (a) => a.timestamp);

    final digest = sha256.convert(utf8.encode(parts.join('|')));
    return digest.toString();
  }

  bool needsRefresh({bool force = false}) {
    if (force) return true;
    final current = computeLogFingerprint();
    final existing = cached;
    if (existing == null) return true;
    return existing.logFingerprint != current;
  }

  Future<CachedInsights> loadInsights({bool forceRefresh = false}) async {
    if (!needsRefresh(force: forceRefresh) && cached != null) {
      return cached!;
    }

    await SyncService.instance.syncNow();

    final response = await HealthAssistantService.instance.fetchDailyInsights(
      forceRefresh: forceRefresh,
    );

    final interactions = _parseDietDrugInteractions(response);
    final fingerprint = computeLogFingerprint();

    final cachedInsights = CachedInsights(
      chatResponse: response.chatResponse,
      hasSuggestion: response.hasSuggestion,
      suggestionCategory: response.suggestionCategory.name,
      suggestionTitle: response.suggestionData?.title,
      suggestionDescription: response.suggestionData?.description,
      suggestionItems: response.suggestionData?.items ?? [],
      suggestionMetrics: response.suggestionData?.metrics ?? {},
      logFingerprint: fingerprint,
      dietDrugInteractions: interactions,
    );

    await UserHive.box<CachedInsights>('insights_cache')
        .put(_cacheKey, cachedInsights);

    return cachedInsights;
  }

  List<DietDrugInteraction> _parseDietDrugInteractions(
    HealthAssistantResponse response,
  ) {
    final metrics = response.suggestionData?.metrics ?? {};
    final interactions = <DietDrugInteraction>[];

    for (var i = 0; i < 5; i++) {
      final med = metrics['interaction_${i}_med'];
      final food = metrics['interaction_${i}_food'];
      if (med == null || food == null) continue;
      interactions.add(
        DietDrugInteraction(
          medication: med,
          foodOrActivity: food,
          severity: metrics['interaction_${i}_severity'] ?? 'moderate',
          advice: metrics['interaction_${i}_advice'] ?? '',
        ),
      );
    }

    if (interactions.isEmpty &&
        response.suggestionCategory.name == 'healthSuggestion') {
      final items = response.suggestionData?.items ?? [];
      for (final item in items.take(3)) {
        interactions.add(
          DietDrugInteraction(
            medication: metrics['primaryMedication'] ?? 'Medication',
            foodOrActivity: item,
            severity: metrics['riskLevel'] ?? 'moderate',
            advice: response.suggestionData?.description ?? item,
          ),
        );
      }
    }

    return interactions;
  }
}
