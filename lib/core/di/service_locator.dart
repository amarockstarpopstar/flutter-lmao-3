import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/exercises/data/datasources/exercise_remote_data_source.dart';
import '../../features/exercises/data/datasources/favorite_local_data_source.dart';
import '../../features/exercises/data/repositories/exercise_repository_impl.dart';
import '../../features/exercises/domain/repositories/exercise_repository.dart';
import '../../features/exercises/domain/usecases/search_exercises_use_case.dart';
import '../../features/exercises/presentation/controllers/exercise_search_controller.dart';
import '../network/dio_factory.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencies() async {
  if (sl.isRegistered<Dio>()) {
    return;
  }

  sl.registerLazySingleton<Dio>(createDio);
  sl.registerLazySingleton<ExerciseRemoteDataSource>(
    () => ExerciseRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<FavoriteLocalDataSource>(
    FavoriteLocalDataSourceImpl.new,
  );
  sl.registerLazySingleton<ExerciseRepository>(
    () => ExerciseRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<SearchExercisesUseCase>(
    () => SearchExercisesUseCase(sl()),
  );
  sl.registerFactory<ExerciseSearchController>(
    () => ExerciseSearchController(sl(), sl()),
  );
}
