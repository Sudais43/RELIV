import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:animate_do/animate_do.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../models/user_profile_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _conditionsController = TextEditingController();
  
  String _gender = 'Male';
  double _activityLevel = 2.0; // 1=Sedentary, 2=Moderate, 3=Active
  
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final Map<double, String> _activityLabels = {
    1.0: 'Sedentary',
    2.0: 'Moderate',
    3.0: 'Active',
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _allergiesController.dispose();
    _conditionsController.dispose();
    super.dispose();
  }

  void _loadData() {
    final box = Hive.box<UserProfile>('user_profile');
    if (box.isNotEmpty) {
      final profile = box.getAt(0);
      if (profile != null) {
        _nameController.text = profile.name;
        _ageController.text = profile.age.toString();
        _weightController.text = profile.weightKg.toString();
        _heightController.text = profile.heightCm.toString();
        _allergiesController.text = profile.allergies.join(', ');
        _conditionsController.text = profile.conditions.join(', ');
        setState(() {
          _gender = profile.gender;
          _activityLevel = 2.0; // Default to moderate
        });
      }
    }
  }

  void _saveProfile() async {
    // Validation: Name
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your name'),
          backgroundColor: AppTheme.colors(context).error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // Safe parsing with validation: Age
    final age = int.tryParse(_ageController.text);
    if (age == null || age <= 0 || age > 150) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid age (1-150)'),
          backgroundColor: AppTheme.colors(context).error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // Safe parsing with validation: Weight
    final weight = double.tryParse(_weightController.text);
    if (weight == null || weight <= 0 || weight > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid weight (kg)'),
          backgroundColor: AppTheme.colors(context).error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // Safe parsing with validation: Height
    final height = double.tryParse(_heightController.text);
    if (height == null || height <= 0 || height > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a valid height (cm)'),
          backgroundColor: AppTheme.colors(context).error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    // Parse allergies and conditions (filter empty strings)
    final allergies = _allergiesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final conditions = _conditionsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Create profile with safely parsed data
    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: age,
      gender: _gender,
      weightKg: weight,
      heightCm: height,
      allergies: allergies,
      conditions: conditions,
    );

    // Save to Hive
    final box = Hive.box<UserProfile>('user_profile');
    final wasEmpty = box.isEmpty; // Check before saving
    await box.put(0, profile);

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasEmpty 
              ? '✅ Profile created! Welcome to Reliv!' 
              : '✅ Profile updated successfully!',
          ),
          backgroundColor: AppTheme.colors(context).success,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );

      // If profile was required (first-time setup), DON'T pop
      // Let AuthGate detect the new profile and navigate automatically
      if (!wasEmpty) {
        // Only pop if editing existing profile
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          Navigator.pop(context);
        }
      }
      // If wasEmpty=true, AuthGate will rebuild and navigate to MainScaffold automatically
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if profile is being forced (first-time setup after login)
    final profileBox = Hive.box<UserProfile>('user_profile');
    final isProfileRequired = profileBox.isEmpty;
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: Text(isProfileRequired ? 'Complete Your Profile' : 'Edit Medical Profile'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: !isProfileRequired, // Hide back button if profile is required
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name field
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Personal Information',
                    style: AppTheme.header(context: context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Help us personalize your health journey',
                    style: AppTheme.body(context: context).copyWith(color: palette.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  _buildTextField('Full Name', _nameController, icon: Icons.person, context: context),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Card 1: Vital Stats
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 100),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.analytics_outlined, color: palette.primary, size: 24),
                        const SizedBox(width: 12),
                        Text('Vital Stats', style: AppTheme.subHeader(context: context)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            'Age',
                            _ageController,
                            isNumber: true,
                            icon: Icons.cake,
                            context: context,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDropdown(context)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            'Height (cm)',
                            _heightController,
                            isNumber: true,
                            icon: Icons.height,
                            context: context,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTextField(
                            'Weight (kg)',
                            _weightController,
                            isNumber: true,
                            icon: Icons.monitor_weight_outlined,
                            context: context,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Card 2: Medical Context
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 200),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.medical_information, color: palette.error, size: 24),
                        const SizedBox(width: 12),
                        Text(
                          'Medical Context',
                          style: AppTheme.subHeader(context: context).copyWith(color: palette.error),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: palette.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: palette.warning.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, size: 20, color: palette.warning),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Required for AI safety checks',
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.warning,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      'Allergies',
                      _allergiesController,
                      hint: 'e.g., Peanuts, Penicillin (comma separated)',
                      icon: Icons.healing,
                      context: context,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      'Chronic Conditions',
                      _conditionsController,
                      hint: 'e.g., Diabetes, Asthma (comma separated)',
                      icon: Icons.local_hospital,
                      context: context,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Card 3: Activity Level
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 300),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.directions_run, color: palette.primary, size: 24),
                        const SizedBox(width: 12),
                        Text('Activity Level', style: AppTheme.subHeader(context: context)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'How active are you on a typical day?',
                      style: AppTheme.body(context: context).copyWith(color: palette.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _activityLabels[_activityLevel] ?? 'Moderate',
                          style: AppTheme.subHeader(context: context).copyWith(
                            color: palette.primary,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: palette.primary,
                        inactiveTrackColor: palette.primary.withValues(alpha: 0.3),
                        thumbColor: palette.primary,
                        overlayColor: palette.primary.withValues(alpha: 0.2),
                        trackHeight: 6,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                      ),
                      child: Slider(
                        value: _activityLevel,
                        min: 1,
                        max: 3,
                        divisions: 2,
                        label: _activityLabels[_activityLevel],
                        onChanged: (val) => setState(() => _activityLevel = val),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sedentary', style: AppTheme.caption(context: context)),
                        Text('Moderate', style: AppTheme.caption(context: context)),
                        Text('Active', style: AppTheme.caption(context: context)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            FadeInUp(
              duration: const Duration(milliseconds: 400),
              delay: const Duration(milliseconds: 400),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: palette.onPrimary,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    required BuildContext context,
    bool isNumber = false,
    IconData? icon,
    String? hint,
  }) {
    final palette = AppTheme.colors(context);
    
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: palette.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: palette.primary) : null,
        labelStyle: TextStyle(color: palette.textSecondary),
        hintStyle: TextStyle(color: palette.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.textTertiary.withValues(alpha: 0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.textTertiary.withValues(alpha: 0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.primary, width: 2),
        ),
        filled: true,
        fillColor: palette.surface.withValues(alpha: 0.5),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildDropdown(BuildContext context) {
    final palette = AppTheme.colors(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.textTertiary.withValues(alpha: 0.1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _gender,
          isExpanded: true,
          dropdownColor: palette.surface,
          icon: Icon(Icons.arrow_drop_down, color: palette.primary),
          items: _genderOptions
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Row(
                      children: [
                        Icon(
                          e == 'Male'
                              ? Icons.male
                              : e == 'Female'
                                  ? Icons.female
                                  : Icons.person,
                          size: 20,
                          color: palette.primary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          e, 
                          style: TextStyle(
                            fontSize: 16,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: (val) => setState(() => _gender = val!),
        ),
      ),
    );
  }
}
