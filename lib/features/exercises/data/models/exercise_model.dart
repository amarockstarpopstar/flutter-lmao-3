import '../../domain/entities/exercise.dart';

class ExerciseModel extends Exercise {
  const ExerciseModel({
    required super.id,
    required super.name,
    required super.type,
    required super.muscle,
    required super.difficulty,
    required super.instructions,
    required super.equipment,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    String readValue(String key) {
      final value = json[key]?.toString().trim();
      return value == null || value.isEmpty ? 'Not specified' : value;
    }

    return ExerciseModel(
      id: [
        readValue('name'),
        readValue('type'),
        readValue('muscle'),
      ].join('|').toLowerCase(),
      name: readValue('name'),
      type: readValue('type'),
      muscle: readValue('muscle'),
      difficulty: readValue('difficulty'),
      instructions: readValue('instructions'),
      equipment: readValue('equipment'),
    );
  }
}
