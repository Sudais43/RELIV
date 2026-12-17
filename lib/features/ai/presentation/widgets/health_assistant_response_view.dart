import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:reliv/core/presentation/theme/app_theme.dart';
import 'package:reliv/core/presentation/widgets/glass_card.dart';

import '../../data/models/health_assistant_response.dart';

class HealthAssistantResponseCard extends StatelessWidget {
  final Future<HealthAssistantResponse> responseFuture;
  final Future<void> Function(HealthAssistantSuggestionData suggestion)?
      onSaveMealPlan;
  final Future<void> Function(HealthAssistantSuggestionData suggestion)?
      onSaveWorkoutPlan;
  final bool isSavingMealPlan;
  final bool isSavingWorkoutPlan;

  const HealthAssistantResponseCard({
    super.key,
    required this.responseFuture,
    this.onSaveMealPlan,
    this.onSaveWorkoutPlan,
    this.isSavingMealPlan = false,
    this.isSavingWorkoutPlan = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return GlassCard(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              palette.primary.withValues(alpha: 0.12),
              palette.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: FutureBuilder<HealthAssistantResponse>(
          future: responseFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _LoadingState(palette: palette);
            }

            if (snapshot.hasError) {
              return _ErrorState(
                palette: palette,
                message:
                    'Unable to generate insights right now. Please try again later.',
              );
            }

            final response = snapshot.data;
            if (response == null) {
              return _ErrorState(
                palette: palette,
                message: 'No response was returned by the assistant.',
              );
            }

            return HealthAssistantResponseView(
              response: response,
              onSaveMealPlan: onSaveMealPlan,
              onSaveWorkoutPlan: onSaveWorkoutPlan,
              isSavingMealPlan: isSavingMealPlan,
              isSavingWorkoutPlan: isSavingWorkoutPlan,
            );
          },
        ),
      ),
    );
  }
}

class HealthAssistantResponseView extends StatelessWidget {
  final HealthAssistantResponse response;
  final Future<void> Function(HealthAssistantSuggestionData suggestion)?
      onSaveMealPlan;
  final Future<void> Function(HealthAssistantSuggestionData suggestion)?
      onSaveWorkoutPlan;
  final bool isSavingMealPlan;
  final bool isSavingWorkoutPlan;

  const HealthAssistantResponseView({
    super.key,
    required this.response,
    this.onSaveMealPlan,
    this.onSaveWorkoutPlan,
    this.isSavingMealPlan = false,
    this.isSavingWorkoutPlan = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final suggestion = response.suggestionData;
    final category = response.suggestionCategory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.auto_awesome,
                color: palette.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reliv AI Summary',
                    style: AppTheme.subHeader(context: context).copyWith(
                      color: palette.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category.label,
                    style: AppTheme.caption(context: context).copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SelectableText(
          response.chatResponse.isNotEmpty
              ? response.chatResponse
              : 'No assistant response returned.',
          style: AppTheme.body(context: context).copyWith(
            color: palette.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        if (!response.hasStructuredSuggestion || suggestion == null)
          _EmptySuggestionState(palette: palette)
        else
          _SuggestionSection(
            response: response,
            suggestion: suggestion,
            onSaveMealPlan: onSaveMealPlan,
            onSaveWorkoutPlan: onSaveWorkoutPlan,
            isSavingMealPlan: isSavingMealPlan,
            isSavingWorkoutPlan: isSavingWorkoutPlan,
          ),
      ],
    );
  }
}

class _LoadingState extends StatelessWidget {
  final dynamic palette;

  const _LoadingState({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          CircularProgressIndicator(
            color: palette.primary,
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          Text(
            'Analyzing your recent logs...',
            style: AppTheme.body(context: context).copyWith(
              color: palette.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final dynamic palette;
  final String message;

  const _ErrorState({required this.palette, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Text(
        message,
        style: TextStyle(color: palette.warning),
      ),
    );
  }
}

class _EmptySuggestionState extends StatelessWidget {
  final dynamic palette;

  const _EmptySuggestionState({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: palette.textTertiary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'No structured suggestion was returned for this response.',
              style: AppTheme.body(context: context).copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionSection extends StatelessWidget {
  final HealthAssistantResponse response;
  final HealthAssistantSuggestionData suggestion;
  final Future<void> Function(HealthAssistantSuggestionData suggestion)?
      onSaveMealPlan;
  final Future<void> Function(HealthAssistantSuggestionData suggestion)?
      onSaveWorkoutPlan;
  final bool isSavingMealPlan;
  final bool isSavingWorkoutPlan;

  const _SuggestionSection({
    required this.response,
    required this.suggestion,
    required this.onSaveMealPlan,
    required this.onSaveWorkoutPlan,
    required this.isSavingMealPlan,
    required this.isSavingWorkoutPlan,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final category = response.suggestionCategory;
    final accentColor = switch (category) {
      HealthSuggestionCategory.healthSuggestion => palette.warning,
      HealthSuggestionCategory.mealPlan => palette.foodColor,
      HealthSuggestionCategory.exercisePlan => palette.activityColor,
      HealthSuggestionCategory.none => palette.primary,
    };

    final sectionTitle = switch (category) {
      HealthSuggestionCategory.healthSuggestion => 'Safety warnings & next steps',
      HealthSuggestionCategory.mealPlan => 'Meal guidance & nutrition details',
      HealthSuggestionCategory.exercisePlan => 'Safe exercise guidance',
      HealthSuggestionCategory.none => 'Suggestion',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _iconForCategory(category),
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.title,
                      style: AppTheme.subHeader(context: context).copyWith(
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sectionTitle,
                      style: AppTheme.caption(context: context).copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (response.riskLevel != null || response.confidence != null) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (response.riskLevel != null)
                  _MetricPill(
                    label: 'riskLevel',
                    value: response.riskLevel!,
                    color: accentColor,
                  ),
                if (response.confidence != null)
                  _MetricPill(
                    label: 'confidence',
                    value: response.confidence!,
                    color: palette.primary,
                  ),
              ],
            ),
          ],
          if (suggestion.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              suggestion.description,
              style: AppTheme.body(context: context).copyWith(
                color: palette.textSecondary,
                height: 1.45,
              ),
            ),
          ],
          if (suggestion.items.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestion.items
                  .map(
                    (item) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (suggestion.hasRiskMetrics) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category == HealthSuggestionCategory.healthSuggestion
                        ? 'Safety details'
                        : 'Key metrics',
                    style: AppTheme.subHeader(context: context).copyWith(
                      fontSize: 13,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: suggestion.highlightedMetrics
                        .map(
                          (entry) => _MetricPill(
                            label: entry.key,
                            value: entry.value,
                            color: _isRiskMetricKey(entry.key)
                                ? accentColor
                                : palette.primary,
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
              ),
            ),
          ] else if (suggestion.metrics.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestion.highlightedMetrics
                  .map(
                    (entry) => _MetricPill(
                      label: entry.key,
                      value: entry.value,
                      color: palette.primary,
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
          if (category == HealthSuggestionCategory.healthSuggestion) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'If this response highlights a possible risk, treat it as a prompt to review the exact wording from the backend and confirm with a clinician when needed.',
                style: AppTheme.body(context: context).copyWith(
                  color: palette.textSecondary,
                  height: 1.45,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (category == HealthSuggestionCategory.mealPlan && onSaveMealPlan != null)
            _ActionButton(
              label: isSavingMealPlan ? 'Saving...' : 'Save to Nutrition',
              icon: isSavingMealPlan ? Icons.hourglass_empty : Icons.bookmark_add_outlined,
              color: palette.foodColor,
              onPressed: isSavingMealPlan
                  ? null
                  : () {
                      unawaited(onSaveMealPlan!(suggestion));
                    },
            )
          else if (category == HealthSuggestionCategory.exercisePlan &&
              onSaveWorkoutPlan != null)
            _ActionButton(
              label: isSavingWorkoutPlan ? 'Saving...' : 'Save to Workout Plans',
              icon: isSavingWorkoutPlan ? Icons.hourglass_empty : Icons.bookmark_add_outlined,
              color: palette.activityColor,
              onPressed: isSavingWorkoutPlan
                  ? null
                  : () {
                      unawaited(onSaveWorkoutPlan!(suggestion));
                    },
            ),
        ],
      ),
    );
  }

  static IconData _iconForCategory(HealthSuggestionCategory category) {
    return switch (category) {
      HealthSuggestionCategory.healthSuggestion => Icons.shield_outlined,
      HealthSuggestionCategory.mealPlan => Icons.restaurant,
      HealthSuggestionCategory.exercisePlan => Icons.fitness_center,
      HealthSuggestionCategory.none => Icons.auto_awesome,
    };
  }

  static bool _isRiskMetricKey(String key) {
    final lower = key.toLowerCase();
    return lower.contains('risk') ||
        lower.contains('confidence') ||
        lower.contains('warning') ||
        lower.contains('avoid') ||
        lower.contains('caution') ||
        lower.contains('contraindicat') ||
        lower.contains('interaction') ||
        lower.contains('severity') ||
        lower.contains('nextstep');
  }
}

class _MetricPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}