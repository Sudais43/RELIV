import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';

import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../data/models/user_profile_model.dart';
import '../provider/profile_provider.dart';
import 'profile_setup_screen.dart';

class RelivProfileScreen extends StatelessWidget {
  const RelivProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final palette = AppTheme.colors(context);
    final user = FirebaseAuth.instance.currentUser;

    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reliv Profile')),
        body: const Center(child: Text('No profile found')),
      );
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Reliv Profile'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileSetupScreen(existingProfile: profile),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeInDown(
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: palette.primary.withValues(alpha: 0.15),
                        child: Text(
                          profile.name.isNotEmpty
                              ? profile.name[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: palette.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.name,
                        style: AppTheme.header(context: context),
                      ),
                      if (user?.email != null)
                        Text(
                          user!.email!,
                          style: AppTheme.body(context: context)
                              .copyWith(color: palette.textSecondary),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _section(context, 'Body Metrics', [
              _row(context, 'Age', '${profile.age} years'),
              _row(context, 'Gender', profile.gender),
              _row(context, 'Height', '${profile.heightCm.round()} cm'),
              _row(context, 'Weight', '${profile.weightKg.round()} kg'),
              _row(
                context,
                'BMI',
                '${(profile.bmi ?? profile.computedBmi).toStringAsFixed(1)} (${profile.bmiCategory})',
              ),
              if (profile.healthGoal != null)
                _row(context, 'Goal', profile.healthGoal!),
              if (profile.targetWeightKg != null)
                _row(
                  context,
                  'Target weight',
                  '${profile.targetWeightKg!.round()} kg',
                ),
            ]),
            _section(context, 'Lifestyle', [
              _row(context, 'Activity', profile.activityLevel),
              if (profile.sleepWindow != null)
                _row(context, 'Sleep', profile.sleepWindow!),
              if (profile.stressLevel != null)
                _row(context, 'Stress', profile.stressLevel!),
            ]),
            _section(context, 'Medical Context', [
              _row(
                context,
                'Allergies',
                profile.allergies.isEmpty
                    ? 'None listed'
                    : profile.allergies.join(', '),
              ),
              _row(
                context,
                'Conditions',
                profile.conditions.isEmpty
                    ? 'None listed'
                    : profile.conditions.join(', '),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return FadeInUp(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.subHeader(context: context)),
                const SizedBox(height: 12),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final palette = AppTheme.colors(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTheme.body(context: context)
                  .copyWith(color: palette.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.body(context: context)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
