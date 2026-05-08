import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:reliv/core/theme/app_theme.dart';
import 'package:reliv/core/widgets/glass_card.dart'; // Add this at the top of your file

// ... existing code ...

class AIAssistantCard extends StatelessWidget {
  final Future<String> analyticsFuture;

  const AIAssistantCard({required this.analyticsFuture});

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return GlassCard(
      child: Container(
        // Add a subtle gradient background to make the AI card stand out
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              palette.primary.withValues(alpha: 0.1),
              Colors.transparent,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI Header
            Row(
              children: [
                Icon(Icons.auto_awesome, color: palette.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Reliv AI Analysis',
                  style: AppTheme.subHeader(context: context).copyWith(
                    color: palette.primary,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // The Future Builder for the AI Response
            FutureBuilder<String>(
              future: analyticsFuture,
              builder: (context, snapshot) {
                // 1. LOADING STATE
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(
                            color: palette.primary,
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Analyzing your daily logs...",
                            style: AppTheme.body(context: context).copyWith(
                              color: palette.textSecondary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // 2. ERROR STATE
                if (snapshot.hasError) {
                  return Text(
                    'Unable to generate insights right now. Please try again later.',
                    style: TextStyle(color: palette.activityColor), // Assuming activity is red/orange
                  );
                }

                // 3. SUCCESS STATE (Render Markdown)
                final aiText = snapshot.data ?? "No insights available.";
                return MarkdownBody(
                  data: aiText,
                  styleSheet: MarkdownStyleSheet(
                    h3: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
                    h3Padding: const EdgeInsets.only(top: 12, bottom: 8),
                    p: AppTheme.body(context: context).copyWith(color: palette.textSecondary, height: 1.5),
                    listBullet: TextStyle(color: palette.primary),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}