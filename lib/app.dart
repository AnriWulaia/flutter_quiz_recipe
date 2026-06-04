import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/recipes/presentation/screens/recipes_list_screen.dart';

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipes',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const RecipesListScreen(),
    );
  }
}
