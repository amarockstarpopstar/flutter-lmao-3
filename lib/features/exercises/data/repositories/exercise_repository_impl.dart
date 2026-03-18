import 'package:dio/dio.dart';

import '../../domain/entities/exercise.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../datasources/exercise_remote_data_source.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  ExerciseRepositoryImpl(this._remoteDataSource);

  final ExerciseRemoteDataSource _remoteDataSource;

  @override
  Future<List<Exercise>> searchExercises({required String muscle}) async {
    try {
      return await _remoteDataSource.searchExercises(muscle: muscle);
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 401) {
        throw Exception(
          'API key is missing or invalid. Pass API_NINJAS_KEY through --dart-define.',
        );
      }

      if (statusCode != null) {
        throw Exception('Server error: HTTP $statusCode');
      }

      throw Exception(
        'Network error. Check internet connection and try again.',
      );
    }
  }
}
