import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../provider/profile_provider.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/theme/color_system.dart';
import '../../../../core/presentation/widgets/glass_card.dart';
import '../../data/models/user_profile_model.dart';
import '../../../home/presentation/screens/main_scaffold.dart';

class ProfileSetupScreen extends StatefulWidget {
  final UserProfile? existingProfile;
  const ProfileSetupScreen({super.key, this.existingProfile});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 6;

  // Step 1: Consent
  bool _hasConsented = false;

  // Step 2: Basic Info
  String _name = '';
  int _age = 30;
  String _gender = 'Female';
  String? _ethnicity;

  // Step 3: Physical Metrics
  double _heightCm = 170;
  double _weightKg = 70;
  String _activityLevel = 'Medium';
  String? _healthGoal;
  double? _targetWeightKg;

  // Step 4: Lifestyle
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _sleepTime = const TimeOfDay(hour: 23, minute: 0);
  List<String> _mealTimings = ['08:00', '13:00', '19:00'];
  String _stressLevel = 'Moderate';

  // Step 5: Medical Context
  List<String> _allergies = [];
  List<String> _conditions = [];
  final TextEditingController _allergyController = TextEditingController();
  final TextEditingController _conditionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingProfile != null) {
      final p = widget.existingProfile!;
      _name = p.name;
      _age = p.age;
      _gender = p.gender;
      _ethnicity = p.ethnicity;
      _heightCm = p.heightCm;
      _weightKg = p.weightKg;
      _activityLevel = p.activityLevel;
      _healthGoal = p.healthGoal;
      _targetWeightKg = p.targetWeightKg;
      _stressLevel = p.stressLevel ?? 'Moderate';
      _allergies = List.from(p.allergies);
      _conditions = List.from(p.conditions);
      
      if (p.sleepWindow != null && p.sleepWindow!.contains('-')) {
        final parts = p.sleepWindow!.split('-');
        _wakeTime = _parseTime(parts[0]);
        _sleepTime = _parseTime(parts[1]);
      }
      
      if (p.mealTimings != null) {
        _mealTimings = List.from(p.mealTimings!);
      }

      _hasConsented = true;
      // Start at step 1 (Basic Info) if editing, skipping consent
      _currentStep = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.jumpToPage(1);
        }
      });
    }
  }

  TimeOfDay _parseTime(String s) {
    final parts = s.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep++;
      });
    } else {
      _saveAndFinish();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _saveAndFinish() async {
    final profile = UserProfile(
      name: _name.isEmpty ? 'User' : _name,
      age: _age,
      gender: _gender,
      weightKg: _weightKg,
      heightCm: _heightCm,
      allergies: _allergies,
      conditions: _conditions,
      ethnicity: _ethnicity,
      activityLevel: _activityLevel,
      sleepWindow: '${_formatTime(_wakeTime)}-${_formatTime(_sleepTime)}',
      mealTimings: _mealTimings,
      stressLevel: _stressLevel,
      healthGoal: _healthGoal,
      targetWeightKg: _targetWeightKg,
    );

    try {
      await context.read<ProfileProvider>().saveProfile(profile);

      if (mounted) {
        if (widget.existingProfile != null) {
          Navigator.pop(context);
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainScaffold()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save profile: $e')),
        );
      }
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SafeArea(
        child: Column(
          children: [
            _buildProgressBar(palette),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildConsentStep(palette),
                  _buildBasicInfoStep(palette),
                  _buildPhysicalMetricsStep(palette),
                  _buildLifestyleStep(palette),
                  _buildMedicalContextStep(palette),
                  _buildReviewStep(palette),
                ],
              ),
            ),
            _buildBottomBar(palette),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(ColorPalette palette) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          if (_currentStep > 0)
            IconButton(
              icon: Icon(Icons.arrow_back, color: palette.textPrimary),
              onPressed: _previousStep,
            ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / _totalSteps,
                backgroundColor: palette.surface,
                valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'Step ${_currentStep + 1}/$_totalSteps',
            style: AppTheme.body(context: context).copyWith(
              color: palette.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ColorPalette palette) {
    bool canProceed = true;
    if (_currentStep == 0 && !_hasConsented) canProceed = false;
    if (_currentStep == 1 && _name.isEmpty) canProceed = false;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.textSecondary.withValues(alpha: 0.1))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton(
            onPressed: canProceed ? _nextStep : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              disabledBackgroundColor: palette.textSecondary.withValues(alpha: 0.3),
            ),
            child: Text(
              _currentStep == _totalSteps - 1 ? 'Finish Setup' : 'Next',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 1: Consent ---
  Widget _buildConsentStep(ColorPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome to Reliv', style: AppTheme.header(context: context)),
          const SizedBox(height: 16),
          Text(
            'To provide personalized health insights, Reliv needs to understand your context. Your privacy is our priority.',
            style: AppTheme.body(context: context).copyWith(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 32),
          _buildConsentItem(palette, Icons.lock_outline, 'Private & Secure', 'Your data is stored locally on your device.'),
          _buildConsentItem(palette, Icons.psychology_outlined, 'AI Powered', 'Used only to generate personalized health recommendations.'),
          _buildConsentItem(palette, Icons.control_point_outlined, 'You are in Control', 'You can edit or delete your data at any time.'),
          const SizedBox(height: 40),
          GlassCard(
            child: CheckboxListTile(
              value: _hasConsented,
              onChanged: (val) => setState(() => _hasConsented = val ?? false),
              title: Text(
                'I consent to Reliv processing my health data for personalized insights.',
                style: AppTheme.body(context: context).copyWith(fontWeight: FontWeight.w600),
              ),
              activeColor: palette.primary,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentItem(ColorPalette palette, IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: palette.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text(desc, style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 2: Basic Info ---
  Widget _buildBasicInfoStep(ColorPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Basic Profile', style: AppTheme.header(context: context)),
          const SizedBox(height: 8),
          Text('Tell us a bit about yourself.', style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          const SizedBox(height: 32),
          
          Text('What should we call you?', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (val) => setState(() => _name = val),
            decoration: InputDecoration(
              hintText: 'Enter your name',
              filled: true,
              fillColor: palette.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          
          const SizedBox(height: 32),
          Text('Age', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _age = (_age > 18) ? _age - 1 : 18),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Expanded(
                child: Center(
                  child: Text('$_age years', style: AppTheme.header(context: context).copyWith(fontSize: 24)),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _age = (_age < 100) ? _age + 1 : 100),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),

          const SizedBox(height: 32),
          Text('Gender', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: ['Female', 'Male', 'Other'].map((g) {
              final isSelected = _gender == g;
              return ChoiceChip(
                label: Text(g),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) setState(() => _gender = g);
                },
                selectedColor: palette.primary,
                labelStyle: TextStyle(color: isSelected ? palette.surface : palette.textPrimary),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Step 3: Physical Metrics ---
  Widget _buildPhysicalMetricsStep(ColorPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Physical Metrics', style: AppTheme.header(context: context)),
          const SizedBox(height: 8),
          Text('Used to personalize nutrition & exercise plans.', style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          const SizedBox(height: 32),

          Text('Height: ${_heightCm.round()} cm', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          Slider(
            value: _heightCm.clamp(100, 250).toDouble(),
            min: 100,
            max: 250,
            activeColor: palette.primary,
            onChanged: (val) => setState(() => _heightCm = val.clamp(100, 250).toDouble()),
          ),

          const SizedBox(height: 24),
          Text('Weight: ${_weightKg.round()} kg', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          Slider(
            value: _weightKg.clamp(30, 200).toDouble(),
            min: 30,
            max: 200,
            activeColor: palette.primary,
            onChanged: (val) => setState(() => _weightKg = val.clamp(30, 200).toDouble()),
          ),

          const SizedBox(height: 32),
          Text('Health Goal (optional)', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Lose weight',
              'Gain muscle',
              'Maintain weight',
              'Manage condition',
              'General wellness',
            ].map((goal) {
              final isSelected = _healthGoal == goal;
              return ChoiceChip(
                label: Text(goal),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _healthGoal = selected ? goal : null);
                },
                selectedColor: palette.primary,
                labelStyle: TextStyle(
                  color: isSelected ? palette.surface : palette.textPrimary,
                ),
              );
            }).toList(),
          ),
          if (_healthGoal == 'Lose weight' || _healthGoal == 'Gain muscle') ...[
            const SizedBox(height: 24),
            Text(
              'Target weight: ${(_targetWeightKg ?? _weightKg).round()} kg',
              style: AppTheme.subHeader(context: context).copyWith(fontSize: 16),
            ),
            Slider(
              value: (_targetWeightKg ?? _weightKg).clamp(30, 200).toDouble(),
              min: 30,
              max: 200,
              activeColor: palette.primary,
              onChanged: (val) => setState(() => _targetWeightKg = val),
            ),
          ],
          const SizedBox(height: 16),
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.monitor_weight_outlined, color: palette.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Estimated BMI: ${(_weightKg / ((_heightCm / 100) * (_heightCm / 100))).toStringAsFixed(1)}',
                      style: AppTheme.body(context: context).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
          Text('Activity Level', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Column(
            children: ['Low', 'Medium', 'High'].map((level) {
              final isSelected = _activityLevel == level;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => setState(() => _activityLevel = level),
                  child: GlassCard(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: isSelected ? Border.all(color: palette.primary, width: 2) : null,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            level == 'Low' ? Icons.weekend : level == 'Medium' ? Icons.directions_walk : Icons.directions_run,
                            color: isSelected ? palette.primary : palette.textSecondary,
                          ),
                          const SizedBox(width: 16),
                          Text(level, style: AppTheme.body(context: context).copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Step 4: Lifestyle ---
  Widget _buildLifestyleStep(ColorPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lifestyle & Routine', style: AppTheme.header(context: context)),
          const SizedBox(height: 8),
          Text('Help us align with your daily schedule.', style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          const SizedBox(height: 32),

          Text('Typical Sleep Window', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimePicker(palette, 'Wake Up', _wakeTime, (t) => setState(() => _wakeTime = t)),
              _buildTimePicker(palette, 'Sleep', _sleepTime, (t) => setState(() => _sleepTime = t)),
            ],
          ),

          const SizedBox(height: 32),
          Text('Stress Level', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: ['Low', 'Moderate', 'High'].map((s) {
              final isSelected = _stressLevel == s;
              return ChoiceChip(
                label: Text(s),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) setState(() => _stressLevel = s);
                },
                selectedColor: palette.primary,
                labelStyle: TextStyle(color: isSelected ? palette.surface : palette.textPrimary),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePicker(ColorPalette palette, String label, TimeOfDay time, Function(TimeOfDay) onSelect) {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: time);
        if (picked != null) onSelect(picked);
      },
      child: Column(
        children: [
          Text(label, style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.textSecondary.withValues(alpha: 0.2)),
            ),
            child: Text(
              time.format(context),
              style: AppTheme.header(context: context).copyWith(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 5: Medical Context ---
  Widget _buildMedicalContextStep(ColorPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Medical Context', style: AppTheme.header(context: context)),
          const SizedBox(height: 8),
          Text('Optional. Helps avoid allergens and unsafe recommendations.', style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          const SizedBox(height: 32),

          Text('Allergies', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _allergyController,
                  decoration: InputDecoration(
                    hintText: 'Add allergy (e.g. Peanuts)',
                    filled: true,
                    fillColor: palette.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle),
                color: palette.primary,
                onPressed: () {
                  if (_allergyController.text.isNotEmpty) {
                    setState(() {
                      _allergies.add(_allergyController.text);
                      _allergyController.clear();
                    });
                  }
                },
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: _allergies.map((a) => Chip(
              label: Text(a),
              onDeleted: () => setState(() => _allergies.remove(a)),
            )).toList(),
          ),

          const SizedBox(height: 32),
          Text('Existing Conditions', style: AppTheme.subHeader(context: context).copyWith(fontSize: 16)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _conditionController,
                  decoration: InputDecoration(
                    hintText: 'Add condition (e.g. Asthma)',
                    filled: true,
                    fillColor: palette.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle),
                color: palette.primary,
                onPressed: () {
                  if (_conditionController.text.isNotEmpty) {
                    setState(() {
                      _conditions.add(_conditionController.text);
                      _conditionController.clear();
                    });
                  }
                },
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: _conditions.map((c) => Chip(
              label: Text(c),
              onDeleted: () => setState(() => _conditions.remove(c)),
            )).toList(),
          ),
        ],
      ),
    );
  }

  // --- Step 6: Review ---
  Widget _buildReviewStep(ColorPalette palette) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Review Profile', style: AppTheme.header(context: context)),
          const SizedBox(height: 8),
          Text('Everything look correct?', style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          const SizedBox(height: 32),

          _buildReviewItem(palette, 'Name', _name),
          _buildReviewItem(palette, 'Age', '$_age'),
          _buildReviewItem(palette, 'Gender', _gender),
          _buildReviewItem(palette, 'Height', '${_heightCm.round()} cm'),
          _buildReviewItem(palette, 'Weight', '${_weightKg.round()} kg'),
          _buildReviewItem(palette, 'Activity', _activityLevel),
          _buildReviewItem(palette, 'Sleep', '${_wakeTime.format(context)} - ${_sleepTime.format(context)}'),
          _buildReviewItem(palette, 'Allergies', _allergies.isEmpty ? 'None' : _allergies.join(', ')),
          _buildReviewItem(palette, 'Conditions', _conditions.isEmpty ? 'None' : _conditions.join(', ')),
        ],
      ),
    );
  }

  Widget _buildReviewItem(ColorPalette palette, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTheme.body(context: context).copyWith(color: palette.textSecondary)),
          Text(value, style: AppTheme.body(context: context).copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
