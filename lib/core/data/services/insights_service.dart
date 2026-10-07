import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../../features/ai/data/models/health_assistant_response.dart';
import '../../../features/ai/data/services/health_assistant_service.dart';
import '../../../features/analytics/data/models/cached_insights_model.dart';
import 'daily_health_summary_builder.dart';
import 'sync_service.dart';
import 'user_hive_scope.dart';

/// Caches AI insights locally; refreshes at most once per debounce window per day.
class InsightsService extends ChangeNotifier {
  InsightsService._();

  static final InsightsService instance = InsightsService._();

  static const _cacheKey = 'latest_insights';
  static const _debounceDuration = Duration(seconds: 50);

  bool _backgroundRefreshInProgress = false;
  Timer? _debounceTimer;
  String? _lastScheduledFingerprint;

  CachedInsights? get cached {
    if (!UserHiveScope.isActive) return null;
    return UserHive.box<CachedInsights>('insights_cache').get(_cacheKey);
  }

  String computeLogFingerprint() =>
      DailyHealthSummaryBuilder.instance.todayLogFingerprint();

  bool needsRefresh({bool force = false}) {
    if (force) return true;
    final existing = cached;
    if (existing == null) return true;
    return existing.logFingerprint != computeLogFingerprint();
  }

  /// Debounced — avoids replacing the whole daily summary on every single log tap.
  void scheduleRefreshAfterSync() {
    if (!UserHiveScope.isActive) return;
    final fp = computeLogFingerprint();
    if (!needsRefresh() && cached != null) return;
    if (_lastScheduledFingerprint == fp && _debounceTimer?.isActive == true) {
      return;
    }
    _lastScheduledFingerprint = fp;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      unawaited(refreshIfNeededInBackground(skipPush: true));
    });
  }

  void cancelPendingRefresh() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _lastScheduledFingerprint = null;
  }

  Future<void> refreshIfNeededInBackground({bool skipPush = false}) async {
    if (!UserHiveScope.isActive || _backgroundRefreshInProgress) return;
    if (!needsRefresh()) return;

    _backgroundRefreshInProgress = true;
    try {
      if (!skipPush) {
        await SyncService.instance.syncNow(triggerInsights: false);
      }
      await _fetchAndCacheInsights(forceRefresh: false);
      notifyListeners();
    } catch (e) {
      debugPrint('InsightsService background refresh failed: $e');
    } finally {
      _backgroundRefreshInProgress = false;
    }
  }

  Future<CachedInsights> loadInsights({bool forceRefresh = false}) async {
    if (!needsRefresh(force: forceRefresh) && cached != null) {
      return cached!;
    }

    await SyncService.instance.syncNow(triggerInsights: false);
    final result = await _fetchAndCacheInsights(forceRefresh: forceRefresh);
    notifyListeners();
    return result;
  }

  Future<CachedInsights> _fetchAndCacheInsights({
    required bool forceRefresh,
  }) async {
    final localSummary =
        DailyHealthSummaryBuilder.instance.buildMultiDaySummary(days: 3);
    final previous = cached;

    final response = await HealthAssistantService.instance.fetchDailyInsights(
      forceRefresh: forceRefresh,
      localHealthSummary: localSummary,
      previousSummary: previous?.chatResponse,
    );

    final interactions = _parseDietDrugInteractions(response, previous);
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
    CachedInsights? previous,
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

    if (interactions.isEmpty && previous != null) {
      return previous.dietDrugInteractions;
    }

    return interactions;
  }
}
