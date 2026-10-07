import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../ai/data/models/health_assistant_response.dart';
import '../../data/models/cached_insights_model.dart';

String insightsPreview(String text, {int maxChars = 120}) {
  final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return 'No summary yet.';
  if (cleaned.length <= maxChars) return cleaned;
  return '${cleaned.substring(0, maxChars).trimRight()}…';
}

/// Material 3 section card with subtle gradient.
class InsightsSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final Widget child;
  final Widget? trailing;

  const InsightsSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accent,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.07),
              palette.surface,
            ],
          ),
          border: Border.all(color: accent.withValues(alpha: 0.15)),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTheme.subHeader(context: context)),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: AppTheme.body(context: context).copyWith(
                              color: palette.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 20),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class InsightsHealthScoreBanner extends StatelessWidget {
  final int score;
  final String message;
  final VoidCallback? onRefresh;
  final bool isRefreshing;

  const InsightsHealthScoreBanner({
    super.key,
    required this.score,
    required this.message,
    this.onRefresh,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final color = score >= 80
        ? palette.success
        : score >= 60
            ? palette.primary
            : palette.warning;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.18),
              palette.primary.withValues(alpha: 0.06),
              palette.surface,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Health Score',
                    style: AppTheme.subHeader(context: context).copyWith(
                      fontSize: 18,
                    ),
                  ),
                  if (onRefresh != null)
                    IconButton.filledTonal(
                      onPressed: isRefreshing ? null : onRefresh,
                      icon: isRefreshing
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: palette.primary,
                              ),
                            )
                          : const Icon(Icons.sync_rounded, size: 20),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 148,
                height: 148,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 148,
                      height: 148,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 12,
                        backgroundColor: color.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation(color),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$score',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.w700,
                                color: color,
                                height: 1,
                              ),
                            ),
                            Text(
                              'pts',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTheme.body(context: context).copyWith(
                  color: palette.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InsightsAiSummarySection extends StatelessWidget {
  final CachedInsights? insights;
  final bool isLoading;
  final VoidCallback onReadMore;

  const InsightsAiSummarySection({
    super.key,
    required this.insights,
    required this.isLoading,
    required this.onReadMore,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return InsightsSectionCard(
      title: 'Reliv AI Summary',
      subtitle: 'Personalized from your logs',
      icon: Icons.auto_awesome,
      accent: palette.primary,
      child: isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insightsPreview(insights?.chatResponse ?? '', maxChars: 280),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(context: context).copyWith(
                    height: 1.55,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: insights == null ? null : onReadMore,
                  icon: const Icon(Icons.article_outlined, size: 18),
                  label: const Text('Read full summary'),
                ),
              ],
            ),
    );
  }
}

class InsightsInteractionsSection extends StatelessWidget {
  final List<DietDrugInteraction> interactions;
  final VoidCallback onViewAll;

  const InsightsInteractionsSection({
    super.key,
    required this.interactions,
    required this.onViewAll,
  });

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'low':
        return const Color(0xFF43A047);
      default:
        return const Color(0xFFFF9800);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (interactions.isEmpty) return const SizedBox.shrink();
    final palette = AppTheme.colors(context);

    return InsightsSectionCard(
      title: 'Diet–Drug Interactions',
      subtitle: '${interactions.length} alert${interactions.length == 1 ? '' : 's'} detected',
      icon: Icons.warning_amber_rounded,
      accent: palette.warning,
      trailing: TextButton(onPressed: onViewAll, child: const Text('View all')),
      child: Column(
        children: interactions.take(2).map((i) {
          final color = _severityColor(i.severity);
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        i.severity.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${i.medication} ↔ ${i.foodOrActivity}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (i.advice.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    insightsPreview(i.advice, maxChars: 100),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class InsightsFuelBurnSection extends StatelessWidget {
  final double totalFood;
  final double totalBurn;

  const InsightsFuelBurnSection({
    super.key,
    required this.totalFood,
    required this.totalBurn,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final net = totalFood - totalBurn;
    final hasData = totalFood > 0 || totalBurn > 0;

    return InsightsSectionCard(
      title: 'Fuel vs. Burn',
      subtitle: "Today's calorie balance",
      icon: Icons.local_fire_department,
      accent: palette.foodColor,
      child: hasData
          ? Column(
              children: [
                SizedBox(
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 68,
                          startDegreeOffset: 270,
                          sections: [
                            PieChartSectionData(
                              value: totalFood.clamp(1, double.infinity),
                              color: palette.foodColor,
                              title:
                                  '${(totalFood / (totalFood + totalBurn) * 100).toInt()}%',
                              radius: 34,
                              titleStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            PieChartSectionData(
                              value: totalBurn.clamp(1, double.infinity),
                              color: palette.activityColor,
                              title:
                                  '${(totalBurn / (totalFood + totalBurn) * 100).toInt()}%',
                              radius: 34,
                              titleStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Net',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                          Text(
                            '${net.toInt()}',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: palette.primary,
                            ),
                          ),
                          Text(
                            'kcal',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatPill(
                      label: 'Intake',
                      value: '${totalFood.toInt()} kcal',
                      color: palette.foodColor,
                    ),
                    const SizedBox(width: 10),
                    _StatPill(
                      label: 'Burned',
                      value: '${totalBurn.toInt()} kcal',
                      color: palette.activityColor,
                    ),
                  ],
                ),
              ],
            )
          : _EmptyChartHint(palette: palette),
    );
  }
}

class InsightsExerciseSection extends StatelessWidget {
  final List<int> workoutCounts;
  final List<String>? dayLabels;

  const InsightsExerciseSection({
    super.key,
    required this.workoutCounts,
    this.dayLabels,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final total = workoutCounts.fold<int>(0, (a, b) => a + b);
    final labels = dayLabels ??
        List.generate(7, (i) {
          final day = DateTime.now().subtract(Duration(days: 6 - i));
          return ['M', 'T', 'W', 'T', 'F', 'S', 'S'][day.weekday - 1];
        });

    return InsightsSectionCard(
      title: 'Exercise Consistency',
      subtitle: '$total workouts in the last 7 days',
      icon: Icons.fitness_center,
      accent: palette.primary,
      child: SizedBox(
        height: 240,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: (workoutCounts.fold<int>(0, (a, b) => a > b ? a : b) + 1)
                .toDouble()
                .clamp(2, 8),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (v) => FlLine(
                color: palette.textTertiary.withValues(alpha: 0.15),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, _) {
                    final i = value.toInt();
                    if (i < 0 || i >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 1,
                  getTitlesWidget: (value, _) => Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 11,
                      color: palette.textTertiary,
                    ),
                  ),
                ),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(
                  7,
                  (i) => FlSpot(i.toDouble(), workoutCounts[i].toDouble()),
                ),
                isCurved: true,
                color: palette.primary,
                barWidth: 4,
                dotData: const FlDotData(show: true),
                belowBarData: BarAreaData(
                  show: true,
                  color: palette.primary.withValues(alpha: 0.12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InsightsAdherenceSection extends StatelessWidget {
  final double mealAdherence;
  final double exerciseAdherence;

  const InsightsAdherenceSection({
    super.key,
    required this.mealAdherence,
    required this.exerciseAdherence,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AdherenceCard(
          title: 'Meal Logging',
          subtitle: 'Days with meals logged (7-day)',
          icon: Icons.restaurant_outlined,
          accent: const Color(0xFFF59E0B),
          adherence: mealAdherence,
        ),
        const SizedBox(height: 12),
        _AdherenceCard(
          title: 'Exercise Logging',
          subtitle: 'Days with workouts or activity (7-day)',
          icon: Icons.fitness_center_outlined,
          accent: const Color(0xFF10B981),
          adherence: exerciseAdherence,
        ),
      ],
    );
  }
}

class _AdherenceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final double adherence;

  const _AdherenceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.adherence,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final pct = (adherence * 100).round();

    return InsightsSectionCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      accent: accent,
      child: Row(
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: adherence.clamp(0.0, 1.0),
                  strokeWidth: 9,
                  backgroundColor: accent.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation(accent),
                  strokeCap: StrokeCap.round,
                ),
                FittedBox(
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adherence >= 0.7 ? 'On track' : 'Log more often',
                  style: AppTheme.subHeader(context: context).copyWith(
                    fontSize: 15,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: adherence.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: accent.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$pct% of the last 7 days',
                  style: TextStyle(fontSize: 12, color: palette.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: color)),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChartHint extends StatelessWidget {
  final dynamic palette;
  final String message;

  const _EmptyChartHint({
    required this.palette,
    this.message = 'Log data to see insights here',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.insights_outlined,
              size: 40,
              color: palette.textTertiary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 8),
            Text(message, style: TextStyle(color: palette.textTertiary)),
          ],
        ),
      ),
    );
  }
}

void showInsightsAiDetailSheet(
  BuildContext context,
  HealthAssistantResponse response, {
  List<({String title, String body})> localSections = const [],
  List<DietDrugInteraction> interactions = const [],
}) {
  final palette = AppTheme.colors(context);
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.textTertiary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.auto_awesome, color: palette.primary),
                const SizedBox(width: 10),
                Text('Reliv AI Summary', style: AppTheme.subHeader(context: ctx)),
              ],
            ),
            const SizedBox(height: 16),
            if (localSections.isNotEmpty) ...[
              for (final section in localSections) ...[
                Text(
                  section.title,
                  style: AppTheme.subHeader(context: ctx).copyWith(fontSize: 15),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  section.body,
                  style: AppTheme.body(context: ctx).copyWith(
                    height: 1.5,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
            Text(
              'AI Analysis',
              style: AppTheme.subHeader(context: ctx).copyWith(fontSize: 15),
            ),
            const SizedBox(height: 8),
            SelectableText(
              response.chatResponse,
              style: AppTheme.body(context: ctx).copyWith(height: 1.55),
            ),
            if (interactions.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Diet–Drug Interactions',
                style: AppTheme.subHeader(context: ctx).copyWith(fontSize: 15),
              ),
              const SizedBox(height: 8),
              ...interactions.map(
                (ix) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '• ${ix.medication} + ${ix.foodOrActivity} (${ix.severity}): ${ix.advice}',
                    style: AppTheme.body(context: ctx).copyWith(height: 1.45),
                  ),
                ),
              ),
            ],
            if (response.hasStructuredSuggestion && response.suggestionData != null) ...[
              const SizedBox(height: 20),
              Text(
                response.suggestionData!.title,
                style: AppTheme.subHeader(context: ctx).copyWith(fontSize: 15),
              ),
              if (response.suggestionData!.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  response.suggestionData!.description,
                  style: AppTheme.body(context: ctx).copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    ),
  );
}

void showInteractionsDetailSheet(
  BuildContext context,
  List<DietDrugInteraction> interactions,
) {
  final palette = AppTheme.colors(context);

  Color severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'low':
        return const Color(0xFF43A047);
      default:
        return const Color(0xFFFF9800);
    }
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.textTertiary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: palette.warning),
                const SizedBox(width: 10),
                Text('Diet–Drug Interactions', style: AppTheme.subHeader(context: ctx)),
              ],
            ),
            const SizedBox(height: 16),
            ...interactions.map((i) {
              final color = severityColor(i.severity);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i.medication} ↔ ${i.foodOrActivity}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (i.advice.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          i.advice,
                          style: AppTheme.body(context: ctx).copyWith(
                            color: palette.textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    ),
  );
}
