import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/formatters.dart';
import '../../domain/entities/recipe.dart';
import '../providers/recipe_providers.dart';
import '../widgets/recipe_chip.dart';
import '../widgets/recipe_error_view.dart';
import '../widgets/recipe_loading_view.dart';
import '../widgets/recipe_metric_tile.dart';

class RecipeDetailsScreen extends ConsumerWidget {
  const RecipeDetailsScreen({super.key, required this.recipe});

  final Recipe recipe;

  static Route<void> route(Recipe recipe) {
    return PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) {
        return RecipeDetailsScreen(recipe: recipe);
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(fadeAnimation);

        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(position: slideAnimation, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(recipeDetailsProvider(recipe.id));

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: detailsAsync.when(
            loading: () => const RecipeLoadingView(
              key: ValueKey('recipe-details-loading'),
              message: 'Loading recipe details...',
            ),
            error: (error, stackTrace) => RecipeErrorView(
              key: const ValueKey('recipe-details-error'),
              message: error.toString(),
              onRetry: () => ref.invalidate(recipeDetailsProvider(recipe.id)),
            ),
            data: (loadedRecipe) => _RecipeDetailsContent(
              key: ValueKey('recipe-details-${loadedRecipe.id}'),
              recipe: loadedRecipe,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecipeDetailsContent extends StatefulWidget {
  const _RecipeDetailsContent({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<_RecipeDetailsContent> createState() => _RecipeDetailsContentState();
}

class _RecipeDetailsContentState extends State<_RecipeDetailsContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(curve);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curve);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: 360,
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              leading: Padding(
                padding: const EdgeInsets.only(left: 16),
                child: CircleAvatar(
                  backgroundColor: colorScheme.surface.withValues(alpha: 0.88),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'recipe-${widget.recipe.id}-image',
                      child: CachedNetworkImage(
                        imageUrl: widget.recipe.image,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: colorScheme.surfaceContainerHighest,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: colorScheme.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.restaurant_outlined,
                            size: 72,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xCC000000)],
                        ),
                      ),
                      child: SizedBox.expand(),
                    ),
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.recipe.cuisine,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.recipe.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 760;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                RecipeChip(
                                  label: widget.recipe.difficulty,
                                  icon: Icons.local_fire_department_rounded,
                                  color: colorScheme.primary,
                                ),
                                RecipeChip(
                                  label: formatRating(
                                    widget.recipe.rating,
                                    widget.recipe.reviewCount,
                                  ),
                                  icon: Icons.star_rounded,
                                  color: Colors.amber,
                                ),
                                RecipeChip(
                                  label: formatMinutes(
                                    widget.recipe.totalTimeMinutes,
                                  ),
                                  icon: Icons.schedule_rounded,
                                  color: colorScheme.tertiary,
                                ),
                                RecipeChip(
                                  label: '${widget.recipe.servings} servings',
                                  icon: Icons.groups_rounded,
                                  color: colorScheme.secondary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            GridView.count(
                              crossAxisCount: isWide ? 4 : 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: isWide ? 1.55 : 1.9,
                              children: [
                                RecipeMetricTile(
                                  label: 'Prep time',
                                  value: formatMinutes(
                                    widget.recipe.prepTimeMinutes,
                                  ),
                                  icon: Icons.timer_outlined,
                                  accentColor: colorScheme.primary,
                                ),
                                RecipeMetricTile(
                                  label: 'Cook time',
                                  value: formatMinutes(
                                    widget.recipe.cookTimeMinutes,
                                  ),
                                  icon: Icons.local_fire_department_outlined,
                                  accentColor: colorScheme.secondary,
                                ),
                                RecipeMetricTile(
                                  label: 'Calories',
                                  value: formatCalories(
                                    widget.recipe.caloriesPerServing,
                                  ),
                                  icon: Icons.restaurant_menu_outlined,
                                  accentColor: colorScheme.tertiary,
                                ),
                                RecipeMetricTile(
                                  label: 'Rating',
                                  value: widget.recipe.rating.toStringAsFixed(
                                    1,
                                  ),
                                  icon: Icons.star_border_rounded,
                                  accentColor: Colors.amber,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (isWide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Ingredients',
                                      child: _BulletList(
                                        items: widget.recipe.ingredients,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Instructions',
                                      child: _NumberedList(
                                        items: widget.recipe.instructions,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              _SectionCard(
                                title: 'Ingredients',
                                child: _BulletList(
                                  items: widget.recipe.ingredients,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _SectionCard(
                                title: 'Instructions',
                                child: _NumberedList(
                                  items: widget.recipe.instructions,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            _SectionCard(
                              title: 'Meal Type',
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: widget.recipe.mealType
                                    .map(
                                      (type) => RecipeChip(
                                        label: type,
                                        icon: Icons.restaurant_outlined,
                                        color: colorScheme.primary,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _SectionCard(
                              title: 'Tags',
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: widget.recipe.tags
                                    .map(
                                      (tag) => RecipeChip(
                                        label: tag,
                                        icon: Icons.tag_rounded,
                                        color: colorScheme.secondary,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _SectionCard(
                              title: 'Serving Summary',
                              child: Text(
                                'This recipe serves ${widget.recipe.servings} people and takes ${formatMinutes(widget.recipe.totalTimeMinutes)} end-to-end.',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _NumberedList extends StatelessWidget {
  const _NumberedList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: items
          .asMap()
          .entries
          .map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${entry.key + 1}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
