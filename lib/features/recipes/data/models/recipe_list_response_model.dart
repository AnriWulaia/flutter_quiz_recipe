import 'recipe_model.dart';

class RecipeListResponseModel {
  const RecipeListResponseModel({
    required this.recipes,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<RecipeModel> recipes;
  final int total;
  final int skip;
  final int limit;

  factory RecipeListResponseModel.fromJson(Map<String, dynamic> json) {
    final rawRecipes = json['recipes'] as List<dynamic>? ?? const [];

    return RecipeListResponseModel(
      recipes: rawRecipes
          .whereType<Map<String, dynamic>>()
          .map(RecipeModel.fromJson)
          .toList(),
      total: (json['total'] as num?)?.toInt() ?? rawRecipes.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? rawRecipes.length,
    );
  }
}
