class ApiConstants {
  static const String baseUrl = 'https://dummyjson.com';
  static const String recipesPath = '/recipes';

  static String recipeById(int id) => '$recipesPath/$id';
}
