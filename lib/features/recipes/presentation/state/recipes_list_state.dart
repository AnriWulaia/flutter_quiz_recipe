import '../../domain/entities/recipe.dart';

const String allMealTypesFilter = 'All';

enum RecipesListStatus { initial, loading, loaded, error, refreshing }

class RecipesListState {
  const RecipesListState({
    required this.status,
    required this.recipes,
    required this.selectedMealType,
    this.errorMessage,
  });

  factory RecipesListState.initial() {
    return const RecipesListState(
      status: RecipesListStatus.initial,
      recipes: <Recipe>[],
      selectedMealType: allMealTypesFilter,
    );
  }

  final RecipesListStatus status;
  final List<Recipe> recipes;
  final String selectedMealType;
  final String? errorMessage;

  bool get isLoading => status == RecipesListStatus.loading && recipes.isEmpty;

  bool get isEmpty => status == RecipesListStatus.loaded && recipes.isEmpty;

  bool get isFilteredEmpty =>
      status == RecipesListStatus.loaded &&
      recipes.isNotEmpty &&
      filteredRecipes.isEmpty;

  bool get isRefreshing => status == RecipesListStatus.refreshing;

  List<String> get availableMealTypes {
    final mealTypes = <String>[allMealTypesFilter];
    final seen = <String>{allMealTypesFilter.toLowerCase()};

    for (final recipe in recipes) {
      for (final mealType in recipe.mealType) {
        final normalizedMealType = mealType.trim();
        if (normalizedMealType.isEmpty) {
          continue;
        }

        if (seen.add(normalizedMealType.toLowerCase())) {
          mealTypes.add(normalizedMealType);
        }
      }
    }

    return mealTypes;
  }

  List<Recipe> get filteredRecipes {
    if (selectedMealType == allMealTypesFilter) {
      return recipes;
    }

    return recipes
        .where(
          (recipe) => recipe.mealType.any(
            (mealType) =>
                mealType.toLowerCase() == selectedMealType.toLowerCase(),
          ),
        )
        .toList();
  }

  RecipesListState copyWith({
    RecipesListStatus? status,
    List<Recipe>? recipes,
    String? selectedMealType,
    String? errorMessage,
  }) {
    return RecipesListState(
      status: status ?? this.status,
      recipes: recipes ?? this.recipes,
      selectedMealType: selectedMealType ?? this.selectedMealType,
      errorMessage: errorMessage,
    );
  }
}
