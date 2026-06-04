import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/recipe_list_response_model.dart';
import '../models/recipe_model.dart';

abstract class RecipeRemoteDataSource {
  Future<List<RecipeModel>> getRecipes();

  Future<RecipeModel> getRecipeById(int id);
}

class RecipeRemoteDataSourceImpl implements RecipeRemoteDataSource {
  const RecipeRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<RecipeModel>> getRecipes() async {
    final json = await _apiClient.getJson(ApiConstants.recipesPath);
    return RecipeListResponseModel.fromJson(json).recipes;
  }

  @override
  Future<RecipeModel> getRecipeById(int id) async {
    final json = await _apiClient.getJson(ApiConstants.recipeById(id));
    return RecipeModel.fromJson(json);
  }
}
