import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_mode_provider.dart';
import '../providers/recipe_providers.dart';
import '../state/recipes_list_controller.dart';
import '../state/recipes_list_state.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_error_view.dart';
import '../widgets/recipe_empty_view.dart';
import '../widgets/recipe_loading_view.dart';
import 'recipe_details_screen.dart';

class RecipesListScreen extends ConsumerWidget {
  const RecipesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recipesListControllerProvider);
    final controller = ref.read(recipesListControllerProvider.notifier);
    final themeMode = ref.watch(themeModeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  themeMode == ThemeMode.dark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                ),
                Switch.adaptive(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref
                        .read(themeModeControllerProvider.notifier)
                        .setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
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
      return const RecipeLoadingView(
        key: ValueKey('recipes-loading'),
        message: 'Loading recipes...',
      );
    }

    if (state.status == RecipesListStatus.error && state.recipes.isEmpty) {
      return RecipeErrorView(
        key: const ValueKey('recipes-error'),
        message: state.errorMessage ?? 'Unable to fetch recipes.',
        onRetry: controller.loadRecipes,
      );
    }

    if (state.isEmpty) {
      return RecipeEmptyView(
        key: const ValueKey('recipes-empty'),
        title: 'No recipes found',
        message: 'The recipe list is empty right now.',
        actionLabel: 'Reload recipes',
        onAction: controller.loadRecipes,
      );
    }

    if (state.isFilteredEmpty) {
      return RecipeEmptyView(
        key: const ValueKey('recipes-filter-empty'),
        title: 'No meals found',
        message: 'No recipes match ${state.selectedMealType}.',
        actionLabel: 'Show all',
        onAction: () => controller.selectMealType(allMealTypesFilter),
      );
    }

    return RefreshIndicator(
      key: const ValueKey('recipes-content'),
      onRefresh: controller.refreshRecipes,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (state.status == RecipesListStatus.error &&
              state.recipes.isNotEmpty &&
              state.errorMessage != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.errorContainer.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: controller.refreshRecipes,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.availableMealTypes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final mealType = state.availableMealTypes[index];
                    final isSelected = mealType == state.selectedMealType;

                    return ChoiceChip(
                      label: Text(mealType),
                      selected: isSelected,
                      onSelected: (_) => controller.selectMealType(mealType),
                    );
                  },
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
                      final recipe = state.filteredRecipes[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == state.filteredRecipes.length - 1
                              ? 0
                              : 16,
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
                    }, childCount: state.filteredRecipes.length),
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
