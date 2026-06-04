import '../../domain/entities/recipe.dart';

class RecipeModel extends Recipe {
  const RecipeModel({
    required super.id,
    required super.name,
    required super.image,
    required super.cuisine,
    required super.difficulty,
    required super.prepTimeMinutes,
    required super.cookTimeMinutes,
    required super.servings,
    required super.rating,
    required super.reviewCount,
    required super.caloriesPerServing,
    required super.ingredients,
    required super.instructions,
    required super.mealType,
    required super.tags,
  });

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?)?.trim() ?? '',
      image: (json['image'] as String?)?.trim() ?? '',
      cuisine: (json['cuisine'] as String?)?.trim() ?? 'Unknown cuisine',
      difficulty: (json['difficulty'] as String?)?.trim() ?? 'Unknown',
      prepTimeMinutes: (json['prepTimeMinutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (json['cookTimeMinutes'] as num?)?.toInt() ?? 0,
      servings: (json['servings'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      caloriesPerServing: (json['caloriesPerServing'] as num?)?.toInt() ?? 0,
      ingredients: _stringList(json['ingredients']),
      instructions: _stringList(json['instructions']),
      mealType: _stringList(json['mealType']),
      tags: _stringList(json['tags']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'image': image,
      'cuisine': cuisine,
      'difficulty': difficulty,
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'servings': servings,
      'rating': rating,
      'reviewCount': reviewCount,
      'caloriesPerServing': caloriesPerServing,
      'ingredients': ingredients,
      'instructions': instructions,
      'mealType': mealType,
      'tags': tags,
    };
  }

  static List<String> _stringList(dynamic value) {
    final items = value as List<dynamic>?;
    return items
            ?.map((item) => item.toString())
            .where((item) => item.isNotEmpty)
            .toList() ??
        const <String>[];
  }
}
