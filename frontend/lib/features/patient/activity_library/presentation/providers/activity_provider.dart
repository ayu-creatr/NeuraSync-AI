import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/activity_model.dart';
import '../../data/activity_repository.dart';

class ActivityState {
  final bool isLoading;
  final List<ActivityModel> activities;
  final String searchQuery;
  final String selectedCategory;
  final String selectedDifficulty;
  final Set<String> favoriteIds;
  final String? errorMessage;

  const ActivityState({
    required this.isLoading,
    required this.activities,
    required this.searchQuery,
    required this.selectedCategory,
    required this.selectedDifficulty,
    required this.favoriteIds,
    this.errorMessage,
  });

  factory ActivityState.initial() => const ActivityState(
        isLoading: false,
        activities: [],
        searchQuery: '',
        selectedCategory: 'All',
        selectedDifficulty: 'All',
        favoriteIds: {},
      );

  ActivityState copyWith({
    bool? isLoading,
    List<ActivityModel>? activities,
    String? searchQuery,
    String? selectedCategory,
    String? selectedDifficulty,
    Set<String>? favoriteIds,
    String? errorMessage,
  }) {
    return ActivityState(
      isLoading: isLoading ?? this.isLoading,
      activities: activities ?? this.activities,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedDifficulty: selectedDifficulty ?? this.selectedDifficulty,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return FakeActivityRepository();
});

final activityNotifierProvider = StateNotifierProvider<ActivityNotifier, ActivityState>((ref) {
  final repo = ref.watch(activityRepositoryProvider);
  return ActivityNotifier(repo);
});

class ActivityNotifier extends StateNotifier<ActivityState> {
  final ActivityRepository _repo;

  ActivityNotifier(this._repo) : super(ActivityState.initial()) {
    fetchActivities();
  }

  Future<void> fetchActivities() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final results = await _repo.getActivities(
        search: state.searchQuery,
        category: state.selectedCategory,
        difficulty: state.selectedDifficulty,
      );
      
      // Map favorites
      final updatedActivities = results.map((activity) {
        return activity.copyWith(isFavorite: state.favoriteIds.contains(activity.id));
      }).toList();

      state = state.copyWith(isLoading: false, activities: updatedActivities);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    fetchActivities();
  }

  void updateCategory(String category) {
    state = state.copyWith(selectedCategory: category);
    fetchActivities();
  }

  void updateDifficulty(String difficulty) {
    state = state.copyWith(selectedDifficulty: difficulty);
    fetchActivities();
  }

  void toggleFavorite(String id) {
    final updatedFavorites = Set<String>.from(state.favoriteIds);
    if (updatedFavorites.contains(id)) {
      updatedFavorites.remove(id);
    } else {
      updatedFavorites.add(id);
    }
    
    // Update local state directly
    final updatedActivities = state.activities.map((activity) {
      if (activity.id == id) {
        return activity.copyWith(isFavorite: updatedFavorites.contains(id));
      }
      return activity;
    }).toList();

    state = state.copyWith(favoriteIds: updatedFavorites, activities: updatedActivities);
  }
}
