import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../data/datasources/recipe_remote_data_source.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../../domain/usecases/get_recipe_details_usecase.dart';
import '../../domain/usecases/get_recipes_usecase.dart';
import '../state/recipes_list_controller.dart';
import '../state/recipes_list_state.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient.create();
});

final recipeRemoteDataSourceProvider = Provider<RecipeRemoteDataSource>((ref) {
  return RecipeRemoteDataSourceImpl(ref.watch(apiClientProvider));
});

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepositoryImpl(ref.watch(recipeRemoteDataSourceProvider));
});

final getRecipesUseCaseProvider = Provider<GetRecipesUseCase>((ref) {
  return GetRecipesUseCase(ref.watch(recipeRepositoryProvider));
});

final getRecipeDetailsUseCaseProvider = Provider<GetRecipeDetailsUseCase>((
  ref,
) {
  return GetRecipeDetailsUseCase(ref.watch(recipeRepositoryProvider));
});

final recipesListControllerProvider =
    StateNotifierProvider<RecipesListController, RecipesListState>((ref) {
      final controller = RecipesListController(
        ref.watch(getRecipesUseCaseProvider),
      );
      controller.loadRecipes();
      return controller;
    });

final recipeDetailsProvider = FutureProvider.family<Recipe, int>((ref, id) {
  return ref.watch(getRecipeDetailsUseCaseProvider)(id);
});
