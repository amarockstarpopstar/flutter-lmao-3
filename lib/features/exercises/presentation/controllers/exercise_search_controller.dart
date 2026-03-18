import 'package:flutter/foundation.dart';

import '../../../../core/config/api_config.dart';
import '../../data/datasources/favorite_local_data_source.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/usecases/search_exercises_use_case.dart';

class ExerciseSearchController extends ChangeNotifier {
  ExerciseSearchController(
    this._searchExercisesUseCase,
    this._favoriteLocalDataSource,
  ) {
    _restoreFavorites();
  }

  final SearchExercisesUseCase _searchExercisesUseCase;
  final FavoriteLocalDataSource _favoriteLocalDataSource;

  static const List<String> muscleOptions = <String>[
    'abdominals',
    'biceps',
    'chest',
    'forearms',
    'glutes',
    'hamstrings',
    'lats',
    'lower_back',
    'middle_back',
    'quadriceps',
    'traps',
    'triceps',
  ];

  List<Exercise> exercises = const <Exercise>[];
  String selectedMuscle = 'biceps';
  String searchQuery = '';
  bool isLoading = false;
  String? errorMessage;
  Set<String> favoriteIds = <String>{};

  bool get hasApiKey => ApiConfig.hasApiKey;
  List<Exercise> get filteredExercises {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return exercises;
    }

    return exercises
        .where((exercise) => exercise.name.toLowerCase().contains(query))
        .toList();
  }

  bool isFavorite(Exercise exercise) => favoriteIds.contains(exercise.id);

  Future<void> _restoreFavorites() async {
    favoriteIds = await _favoriteLocalDataSource.loadFavoriteIds();
    notifyListeners();
  }

  Future<void> loadExercises() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      exercises = await _searchExercisesUseCase(muscle: selectedMuscle);
    } catch (error) {
      exercises = const <Exercise>[];
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeMuscle(String muscle) async {
    if (selectedMuscle == muscle) {
      return;
    }

    selectedMuscle = muscle;
    notifyListeners();
    await loadExercises();
  }

  void updateSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  Future<void> toggleFavorite(Exercise exercise) async {
    final updated = <String>{...favoriteIds};
    if (updated.contains(exercise.id)) {
      updated.remove(exercise.id);
    } else {
      updated.add(exercise.id);
    }

    favoriteIds = updated;
    notifyListeners();
    await _favoriteLocalDataSource.saveFavoriteIds(updated);
  }
}
