class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.cuisine,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.rating,
    required this.reviewCount,
    required this.caloriesPerServing,
    required this.ingredients,
    required this.instructions,
    required this.mealType,
    required this.tags,
  });

  final int id;
  final String name;
  final String image;
  final String cuisine;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final double rating;
  final int reviewCount;
  final int caloriesPerServing;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> mealType;
  final List<String> tags;

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;
}
