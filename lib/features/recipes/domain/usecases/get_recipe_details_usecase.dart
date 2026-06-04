import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class GetRecipeDetailsUseCase {
  const GetRecipeDetailsUseCase(this._repository);

  final RecipeRepository _repository;

  Future<Recipe> call(int id) {
    return _repository.getRecipeById(id);
  }
}
