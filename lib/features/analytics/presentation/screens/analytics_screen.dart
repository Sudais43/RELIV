import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'package:reliv/features/ai/data/models/health_assistant_response.dart';
import 'package:reliv/core/data/services/daily_health_summary_builder.dart';
import 'package:reliv/core/data/services/insights_service.dart';
import 'package:reliv/core/data/services/user_hive_scope.dart';
import 'package:reliv/features/analytics/data/models/cached_insights_model.dart';
import 'package:reliv/features/analytics/presentation/widgets/insights_dashboard_widgets.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../activity/data/models/activity_model.dart';
import '../../../nutrition/data/models/food_model.dart';
import '../../../workout/data/models/workout_log_model.dart';
import '../../../profile/presentation/provider/profile_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  Future<CachedInsights>? _insightsFuture;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadInsights(forceRefresh: false);
    InsightsService.instance.addListener(_onInsightsUpdated);
  }

  @override
  void dispose() {
    InsightsService.instance.removeListener(_onInsightsUpdated);
    super.dispose();
  }

  void _onInsightsUpdated() {
    if (!mounted) return;
    final cached = InsightsService.instance.cached;
    if (cached != null) {
      setState(() {
        _insightsFuture = Future.value(cached);
      });
    }
  }

  void _loadInsights({required bool forceRefresh}) {
    setState(() {
      _insightsFuture = InsightsService.instance.loadInsights(
        forceRefresh: forceRefresh,
      );
    });
  }

  Future<void> _refreshInsights() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      _loadInsights(forceRefresh: true);
      await _insightsFuture;
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  double _calculateTodayFoodCalories(List<FoodLog> foods) {
    final now = DateTime.now();
    return foods
        .where((f) => _isSameDay(f.timestamp, now))
        .fold<double>(0, (sum, f) => sum + (f.calories ?? 0));
  }

  double _calculateTodayBurn(
    List<ActivityLog> activities,
    List<WorkoutLog> workouts,
  ) {
    final now = DateTime.now();
    final activityBurn = activities
        .where((a) => _isSameDay(a.timestamp, now))
        .fold<double>(0, (sum, a) => sum + (a.caloriesBurned ?? 0));
    final workoutBurn = workouts
        .where((w) => _isSameDay(w.timestamp, now))
        .fold<double>(0, (sum, w) => sum + w.caloriesBurned);
    return activityBurn + workoutBurn;
  }

  double _mealAdherence() => DailyHealthSummaryBuilder.mealAdherenceLast7Days();

  double _exerciseAdherence() =>
      DailyHealthSummaryBuilder.exerciseAdherenceLast7Days();

  ({int score, String message}) _healthScore(
    double todayFood,
    double todayBurn,
    bool hasProfile,
  ) {
    var score = 60.0;
    if (todayFood > 0) score += 10;
    if (todayBurn > 0) score += 15;
    if (hasProfile) score += 10;
    if (todayFood > 1500 && todayFood < 2500) score += 5;
    score = score.clamp(0, 100);

    final message = switch (score) {
      > 90 => 'Outstanding! Your health habits are exemplary today.',
      > 80 => 'Great job staying consistent with your goals.',
      > 70 => 'Good progress. Keep logging for sharper insights.',
      _ => 'Log meals and activity to unlock deeper insights.',
    };
    return (score: score.toInt(), message: message);
  }

  HealthAssistantResponse _toResponse(CachedInsights cached) {
    return HealthAssistantResponse(
      chatResponse: cached.chatResponse,
      hasSuggestion: cached.hasSuggestion,
      suggestionCategory: HealthSuggestionCategoryX.fromString(
        cached.suggestionCategory,
      ),
      suggestionData: cached.hasSuggestion
          ? HealthAssistantSuggestionData(
              title: cached.suggestionTitle ?? '',
              description: cached.suggestionDescription ?? '',
              items: cached.suggestionItems,
              metrics: cached.suggestionMetrics,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!UserHiveScope.isActive) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final foodBox = UserHive.box<FoodLog>('food_logs');
    final activityBox = UserHive.box<ActivityLog>('activity_logs');
    final workoutBox = UserHive.box<WorkoutLog>('workout_logs');
    final palette = AppTheme.colors(context);
    final profile = context.watch<ProfileProvider>().profile;

    return Scaffold(
      backgroundColor: palette.background,
      body: ValueListenableBuilder(
        valueListenable: foodBox.listenable(),
        builder: (context, Box<FoodLog> fBox, _) {
          return ValueListenableBuilder(
            valueListenable: activityBox.listenable(),
            builder: (context, Box<ActivityLog> aBox, _) {
              return ValueListenableBuilder(
                valueListenable: workoutBox.listenable(),
                builder: (context, Box<WorkoutLog> wBox, _) {
                  final foods = fBox.values.toList();
                  final activities = aBox.values.toList();
                  final workouts = wBox.values.toList();

                      final totalFood = _calculateTodayFoodCalories(foods);
                      final totalBurn = _calculateTodayBurn(
                        activities,
                        workouts,
                      );
                      final mealAdherence = _mealAdherence();
                      final exerciseAdherence = _exerciseAdherence();
                      final last7Days = List.generate(
                        7,
                        (i) => DateTime.now().subtract(Duration(days: 6 - i)),
                      );
                      final workoutCounts = last7Days
                          .map(
                            (date) => workouts
                                .where((w) => _isSameDay(w.timestamp, date))
                                .length,
                          )
                          .toList();

                      final health = _healthScore(
                        totalFood,
                        totalBurn,
                        profile != null,
                      );

                      return CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverAppBar.large(
                            backgroundColor: palette.background,
                            surfaceTintColor: Colors.transparent,
                            pinned: true,
                            title: Text(
                              'Insights',
                              style: AppTheme.header(context: context),
                            ),
                            actions: [
                              IconButton.filledTonal(
                                onPressed:
                                    _isRefreshing ? null : _refreshInsights,
                                icon: _isRefreshing
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: palette.primary,
                                        ),
                                      )
                                    : const Icon(Icons.sync_rounded),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                Text(
                                  'AI-driven analysis of your health patterns',
                                  style: AppTheme.body(context: context)
                                      .copyWith(color: palette.textSecondary),
                                ),
                                const SizedBox(height: 20),
                                InsightsHealthScoreBanner(
                                  score: health.score,
                                  message: health.message,
                                  onRefresh: _refreshInsights,
                                  isRefreshing: _isRefreshing,
                                ),
                                const SizedBox(height: 20),
                                FutureBuilder<CachedInsights>(
                                  future: _insightsFuture,
                                  builder: (context, snapshot) {
                                    final isLoading =
                                        snapshot.connectionState ==
                                                ConnectionState.waiting &&
                                            snapshot.data == null;
                                    final cached = snapshot.data ??
                                        InsightsService.instance.cached;

                                    return Column(
                                      children: [
                                        InsightsAiSummarySection(
                                          insights: cached,
                                          isLoading: isLoading,
                                          onReadMore: () {
                                            if (cached == null) return;
                                            showInsightsAiDetailSheet(
                                              context,
                                              _toResponse(cached),
                                              localSections:
                                                  DailyHealthSummaryBuilder
                                                      .instance
                                                      .buildDetailSections(),
                                              interactions:
                                                  cached.dietDrugInteractions,
                                            );
                                          },
                                        ),
                                        if (cached != null &&
                                            cached.dietDrugInteractions
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 16),
                                          InsightsInteractionsSection(
                                            interactions:
                                                cached.dietDrugInteractions,
                                            onViewAll: () =>
                                                showInteractionsDetailSheet(
                                              context,
                                              cached.dietDrugInteractions,
                                            ),
                                          ),
                                        ],
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 16),
                                InsightsFuelBurnSection(
                                  totalFood: totalFood,
                                  totalBurn: totalBurn,
                                ),
                                const SizedBox(height: 16),
                                InsightsExerciseSection(
                                  workoutCounts: workoutCounts,
                                ),
                                const SizedBox(height: 16),
                                InsightsAdherenceSection(
                                  mealAdherence: mealAdherence,
                                  exerciseAdherence: exerciseAdherence,
                                ),
                              ]),
                            ),
                          ),
                        ],
                      );
                },
              );
            },
          );
        },
      ),
    );
  }
}
