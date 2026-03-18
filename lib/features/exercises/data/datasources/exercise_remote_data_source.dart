import 'package:dio/dio.dart';

import '../models/exercise_model.dart';

abstract class ExerciseRemoteDataSource {
  Future<List<ExerciseModel>> searchExercises({required String muscle});
}

class ExerciseRemoteDataSourceImpl implements ExerciseRemoteDataSource {
  ExerciseRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ExerciseModel>> searchExercises({required String muscle}) async {
    final response = await _dio.get<List<dynamic>>(
      '/exercises',
      queryParameters: {'muscle': muscle},
    );

    final data = response.data ?? <dynamic>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ExerciseModel.fromJson)
        .toList();
  }
}
