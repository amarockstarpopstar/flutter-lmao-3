import '../entities/exercise.dart';

abstract class ExerciseRepository {
  Future<List<Exercise>> searchExercises({required String muscle});
}
