import 'package:hive/hive.dart';

part 'workout_model.g.dart';

@HiveType(typeId: 5)
class WorkoutPlan extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String difficulty; // "Beginner", "Intermediate", "Advanced"

  @HiveField(4)
  final int durationMinutes;

  @HiveField(5)
  final int caloriesBurned;

  @HiveField(6)
  final List<Exercise> exercises;

  WorkoutPlan({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.exercises,
  });

  // Factory for sample data
  static List<WorkoutPlan> getSamplePlans() {
    return [
      WorkoutPlan(
        id: 'wp_001',
        title: 'Morning Cardio',
        description: 'Wake up and get your heart pumping with this quick cardio session.',
        difficulty: 'Beginner',
        durationMinutes: 30,
        caloriesBurned: 250,
        exercises: [
          Exercise(name: 'Jumping Jacks', sets: 3, reps: 20, restSeconds: 30),
          Exercise(name: 'High Knees', sets: 3, reps: 30, restSeconds: 30),
          Exercise(name: 'Burpees', sets: 3, reps: 10, restSeconds: 45),
          Exercise(name: 'Mountain Climbers', sets: 3, reps: 20, restSeconds: 30),
        ],
      ),
      WorkoutPlan(
        id: 'wp_002',
        title: 'Strength Training',
        description: 'Full body strength workout to build muscle and tone.',
        difficulty: 'Intermediate',
        durationMinutes: 45,
        caloriesBurned: 300,
        exercises: [
          Exercise(name: 'Push-ups', sets: 3, reps: 12, restSeconds: 60),
          Exercise(name: 'Squats', sets: 3, reps: 15, restSeconds: 60),
          Exercise(name: 'Lunges', sets: 3, reps: 12, restSeconds: 45),
          Exercise(name: 'Plank', sets: 3, reps: 1, restSeconds: 60), // 1 rep = 1 hold (handle duration in UI logic if needed)
        ],
      ),
      WorkoutPlan(
        id: 'wp_003',
        title: 'Yoga & Flexibility',
        description: 'Relax and stretch your muscles to improve flexibility.',
        difficulty: 'Beginner',
        durationMinutes: 40,
        caloriesBurned: 150,
        exercises: [
          Exercise(name: 'Sun Salutations', sets: 5, reps: 1, restSeconds: 30),
          Exercise(name: 'Downward Dog', sets: 3, reps: 1, restSeconds: 30),
          Exercise(name: 'Warrior Poses', sets: 3, reps: 1, restSeconds: 30),
          Exercise(name: 'Child\'s Pose', sets: 1, reps: 1, restSeconds: 0),
        ],
      ),
      WorkoutPlan(
        id: 'wp_004',
        title: 'HIIT Workout',
        description: 'High Intensity Interval Training for maximum fat burn.',
        difficulty: 'Advanced',
        durationMinutes: 25,
        caloriesBurned: 350,
        exercises: [
          Exercise(name: 'Jump Squats', sets: 4, reps: 15, restSeconds: 45),
          Exercise(name: 'Push-up to Plank Jack', sets: 4, reps: 12, restSeconds: 45),
          Exercise(name: 'Mountain Climbers', sets: 4, reps: 40, restSeconds: 30),
          Exercise(name: 'Burpees', sets: 4, reps: 15, restSeconds: 60),
        ],
      ),
    ];
  }
}

@HiveType(typeId: 6)
class Exercise extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int sets;

  @HiveField(2)
  final int reps;

  @HiveField(3)
  final int restSeconds;

  @HiveField(4)
  bool isCompleted;

  Exercise({
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.isCompleted = false,
  });
}
