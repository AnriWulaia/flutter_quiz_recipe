import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';

class GetRecipesUseCase {
  const GetRecipesUseCase(this._repository);

  final RecipeRepository _repository;

  Future<List<Recipe>> call() {
    return _repository.getRecipes();
  }
}
