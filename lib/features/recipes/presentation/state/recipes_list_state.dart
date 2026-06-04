import '../../domain/entities/recipe.dart';

enum RecipesListStatus { initial, loading, loaded, error, refreshing }

class RecipesListState {
  const RecipesListState({
    required this.status,
    required this.recipes,
    this.errorMessage,
  });

  factory RecipesListState.initial() {
    return const RecipesListState(
      status: RecipesListStatus.initial,
      recipes: <Recipe>[],
    );
  }

  final RecipesListStatus status;
  final List<Recipe> recipes;
  final String? errorMessage;

  bool get isLoading => status == RecipesListStatus.loading && recipes.isEmpty;

  bool get isRefreshing => status == RecipesListStatus.refreshing;

  RecipesListState copyWith({
    RecipesListStatus? status,
    List<Recipe>? recipes,
    String? errorMessage,
  }) {
    return RecipesListState(
      status: status ?? this.status,
      recipes: recipes ?? this.recipes,
      errorMessage: errorMessage,
    );
  }
}
