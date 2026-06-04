import '../../../../core/network/app_exception.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_remote_data_source.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  const RecipeRepositoryImpl(this._remoteDataSource);

  final RecipeRemoteDataSource _remoteDataSource;

  @override
  Future<List<Recipe>> getRecipes() async {
    try {
      return await _remoteDataSource.getRecipes();
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }

  @override
  Future<Recipe> getRecipeById(int id) async {
    try {
      return await _remoteDataSource.getRecipeById(id);
    } on AppException {
      rethrow;
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }
}
