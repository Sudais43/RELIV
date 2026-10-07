import 'package:hive/hive.dart';

part 'exercise_model.g.dart';

@HiveType(typeId: 20)
class Exercise extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double met;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final List<String> keywords;

  @HiveField(5)
  final bool isEstimated;

  Exercise({
    required this.id,
    required this.name,
    required this.met,
    required this.category,
    required this.keywords,
    required this.isEstimated,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'met': met,
      'category': category,
      'keywords': keywords,
      'isEstimated': isEstimated,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as String,
      name: map['name'] as String,
      met: (map['met'] as num).toDouble(),
      category: map['category'] as String,
      keywords: List<String>.from(map['keywords'] ?? const <String>[]),
      isEstimated: map['isEstimated'] as bool? ?? false,
    );
  }
}