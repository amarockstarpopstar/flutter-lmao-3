import 'package:flutter/material.dart';

import '../../../../core/di/service_locator.dart';
import '../../domain/entities/exercise.dart';
import '../controllers/exercise_search_controller.dart';
import 'exercise_details_page.dart';

class ExerciseSearchPage extends StatefulWidget {
  const ExerciseSearchPage({
    super.key,
    this.autoLoad = true,
  });

  final bool autoLoad;

  @override
  State<ExerciseSearchPage> createState() => _ExerciseSearchPageState();
}

class _ExerciseSearchPageState extends State<ExerciseSearchPage> {
  late final ExerciseSearchController _controller;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _controller = sl<ExerciseSearchController>();
    _searchController = TextEditingController();
    if (widget.autoLoad) {
      _controller.loadExercises();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final exercises = _controller.filteredExercises;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Exercise Finder'),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _controller.loadExercises,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _HeroPanel(
                    selectedMuscle: _controller.selectedMuscle,
                    hasApiKey: _controller.hasApiKey,
                    favoritesCount: _controller.favoriteIds.length,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _controller.selectedMuscle,
                    decoration: const InputDecoration(
                      labelText: 'Muscle group',
                    ),
                    items: ExerciseSearchController.muscleOptions
                        .map(
                          (muscle) => DropdownMenuItem<String>(
                            value: muscle,
                            child: Text(_formatMuscleLabel(muscle)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _controller.changeMuscle(value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: _controller.updateSearchQuery,
                    decoration: InputDecoration(
                      labelText: 'Search by exercise name',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _controller.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _controller.updateSearchQuery('');
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _controller.isLoading
                        ? null
                        : _controller.loadExercises,
                    icon: const Icon(Icons.sync),
                    label: const Text('Load exercises'),
                  ),
                  const SizedBox(height: 20),
                  if (_controller.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_controller.errorMessage != null)
                    _MessageCard(
                      title: 'Request failed',
                      message: _controller.errorMessage!,
                      icon: Icons.wifi_off_rounded,
                      color: Theme.of(context).colorScheme.errorContainer,
                    )
                  else if (_controller.exercises.isEmpty)
                    const _MessageCard(
                      title: 'No exercises found',
                      message:
                          'Try another muscle group or refresh the request.',
                      icon: Icons.search_off_rounded,
                    )
                  else if (exercises.isEmpty)
                    const _MessageCard(
                      title: 'Nothing matches the search',
                      message: 'Change the text query to see more exercises.',
                      icon: Icons.filter_alt_off,
                    )
                  else
                    ...exercises.map(
                      (exercise) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ExerciseCard(
                          exercise: exercise,
                          isFavorite: _controller.isFavorite(exercise),
                          onFavoritePressed: () =>
                              _controller.toggleFavorite(exercise),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ExerciseDetailsPage(
                                  exercise: exercise,
                                  isFavorite:
                                      _controller.isFavorite(exercise),
                                  onFavoritePressed: () =>
                                      _controller.toggleFavorite(exercise),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatMuscleLabel(String value) {
    return value
        .split('_')
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.selectedMuscle,
    required this.hasApiKey,
    required this.favoritesCount,
  });

  final String selectedMuscle;
  final bool hasApiKey;
  final int favoritesCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            const Color(0xFF60A561),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Network-based training catalog',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose a muscle group, search inside the loaded exercises and save the best ones to favorites.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(label: 'Selected: $selectedMuscle'),
              _InfoChip(label: hasApiKey ? 'API key loaded' : 'API key missing'),
              _InfoChip(label: 'Favorites: $favoritesCount'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.isFavorite,
    required this.onFavoritePressed,
    required this.onTap,
  });

  final Exercise exercise;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: onFavoritePressed,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.redAccent : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaBadge(
                    icon: Icons.fitness_center,
                    label: exercise.type,
                  ),
                  _MetaBadge(
                    icon: Icons.speed,
                    label: exercise.difficulty,
                  ),
                  _MetaBadge(
                    icon: Icons.build_rounded,
                    label: exercise.equipment,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                exercise.instructions,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                      color: const Color(0xFF2B332E),
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tap to open full details',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F1E8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF245C3A)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF245C3A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.title,
    required this.message,
    required this.icon,
    this.color,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
