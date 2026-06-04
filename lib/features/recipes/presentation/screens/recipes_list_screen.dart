import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/recipe_providers.dart';
import '../state/recipes_list_controller.dart';
import '../state/recipes_list_state.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_error_view.dart';
// loader removed for initial app start per user request
import 'recipe_details_screen.dart';

class RecipesListScreen extends ConsumerWidget {
  const RecipesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recipesListControllerProvider);
    final controller = ref.read(recipesListControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _buildState(
            context: context,
            state: state,
            controller: controller,
          ),
        ),
      ),
    );
  }

  Widget _buildState({
    required BuildContext context,
    required RecipesListState state,
    required RecipesListController controller,
  }) {
    if (state.isLoading) {
      // Show a plain white screen during initial load (no loader or text).
      return Container(color: Colors.white);
    }

    if (state.status == RecipesListStatus.error && state.recipes.isEmpty) {
      return RecipeErrorView(
        key: const ValueKey('recipes-error'),
        message: state.errorMessage ?? 'Unable to fetch recipes.',
        onRetry: controller.loadRecipes,
      );
    }

    return RefreshIndicator(
      key: const ValueKey('recipes-content'),
      onRefresh: controller.refreshRecipes,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                'Recipes',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.crossAxisExtent;
                final horizontalPadding = maxWidth > 960
                    ? (maxWidth - 900) / 2
                    : 0.0;

                return SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final recipe = state.recipes[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == state.recipes.length - 1 ? 0 : 16,
                        ),
                        child: RecipeCard(
                          recipe: recipe,
                          index: index,
                          onTap: () {
                            Navigator.of(
                              context,
                            ).push(RecipeDetailsScreen.route(recipe));
                          },
                        ),
                      );
                    }, childCount: state.recipes.length),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Header removed per user request; simplified to a plain 'Recipes' label above the list.
