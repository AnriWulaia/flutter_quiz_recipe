import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/app_exception.dart';
import '../../domain/usecases/get_recipes_usecase.dart';
import 'recipes_list_state.dart';

class RecipesListController extends StateNotifier<RecipesListState> {
  RecipesListController(this._getRecipesUseCase)
    : super(RecipesListState.initial());

  final GetRecipesUseCase _getRecipesUseCase;

  void selectMealType(String mealType) {
    if (state.selectedMealType == mealType) {
      return;
    }

    state = state.copyWith(selectedMealType: mealType);
  }

  Future<void> loadRecipes() async {
    if (state.recipes.isEmpty) {
      state = state.copyWith(
        status: RecipesListStatus.loading,
        errorMessage: null,
      );
    } else {
      state = state.copyWith(
        status: RecipesListStatus.refreshing,
        errorMessage: null,
      );
    }

    try {
      final recipes = await _getRecipesUseCase();
      state = state.copyWith(
        status: RecipesListStatus.loaded,
        recipes: recipes,
        errorMessage: null,
      );
    } on AppException catch (error) {
      state = state.copyWith(
        status: RecipesListStatus.error,
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        status: RecipesListStatus.error,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> refreshRecipes() => loadRecipes();
}
