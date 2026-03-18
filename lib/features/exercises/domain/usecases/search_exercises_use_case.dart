import '../entities/exercise.dart';
import '../repositories/exercise_repository.dart';

class SearchExercisesUseCase {
  SearchExercisesUseCase(this._repository);

  final ExerciseRepository _repository;

  Future<List<Exercise>> call({required String muscle}) {
    return _repository.searchExercises(muscle: muscle);
  }
}
