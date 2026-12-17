import 'package:material_ui/material_ui.dart';

import 'package:reliv/features/ai/data/services/health_assistant_service.dart';
import 'package:reliv/features/ai/presentation/widgets/health_assistant_response_view.dart';

class AIAssistantCard extends StatefulWidget {
  final Future<HealthAssistantResponse> analyticsFuture;

  const AIAssistantCard({super.key, required this.analyticsFuture});

  @override
  State<AIAssistantCard> createState() => _AIAssistantCardState();
}

class _AIAssistantCardState extends State<AIAssistantCard> {
  bool _savingMeal = false;
  bool _savingWorkout = false;

  Future<void> _saveMealPlan(HealthAssistantSuggestionData suggestion) async {
    setState(() => _savingMeal = true);
    try {
      await HealthAssistantService.instance.saveMealPlanSuggestion(suggestion);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal plan saved to Nutrition.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save meal plan: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingMeal = false);
    }
  }

  Future<void> _saveWorkoutPlan(HealthAssistantSuggestionData suggestion) async {
    setState(() => _savingWorkout = true);
    try {
      await HealthAssistantService.instance.saveExercisePlanSuggestion(suggestion);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout plan saved to Workout Plans.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save workout plan: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingWorkout = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HealthAssistantResponseCard(
      responseFuture: widget.analyticsFuture,
      onSaveMealPlan: _saveMealPlan,
      onSaveWorkoutPlan: _saveWorkoutPlan,
      isSavingMealPlan: _savingMeal,
      isSavingWorkoutPlan: _savingWorkout,
    );
  }
}