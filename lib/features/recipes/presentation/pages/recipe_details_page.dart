import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/cache_notice.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../../shopping/presentation/cubit/shopping_cubit.dart';
import '../../domain/entities/meal_detail.dart';
import '../../domain/entities/meal_summary.dart';
import '../cubit/recipe_details_cubit.dart';
import '../cubit/recipe_details_state.dart';
import '../widgets/ingredients_section.dart';
import '../widgets/instruction_steps.dart';

class RecipeDetailsPage extends StatelessWidget {
  const RecipeDetailsPage({
    super.key,
    required this.mealId,
    this.initialSummary,
  });

  /// Opens the details of [meal]; its summary is shown while the rest loads.
  static Future<void> open(BuildContext context, MealSummary meal) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RecipeDetailsPage(mealId: meal.id, initialSummary: meal),
      ),
    );
  }

  final String mealId;
  final MealSummary? initialSummary;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecipeDetailsCubit>()..loadMealDetails(mealId),
      child: _RecipeDetailsView(mealId: mealId, initialSummary: initialSummary),
    );
  }
}

class _RecipeDetailsView extends StatelessWidget {
  const _RecipeDetailsView({required this.mealId, this.initialSummary});

  final String mealId;
  final MealSummary? initialSummary;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: BlocBuilder<RecipeDetailsCubit, RecipeDetailsState>(
        builder: (context, state) {
          final meal = state.meal;
          final summary = meal?.toSummary() ?? initialSummary;
          final isFavorite = context.select(
            (FavoritesCubit cubit) => cubit.state.isFavorite(mealId),
          );

          return CustomScrollView(
            slivers: [
              _HeroAppBar(
                imageUrl: summary?.thumbnailUrl,
                expandedHeight: ResponsiveHelper.isWide(width) ? 360 : 280,
                isFavorite: isFavorite,
                onFavoriteToggle: summary == null
                    ? null
                    : () => context.read<FavoritesCubit>().toggleFavorite(
                        summary,
                      ),
              ),
              if (meal != null)
                SliverToBoxAdapter(
                  child: CenteredContent(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                      child: _RecipeBody(
                        meal: meal,
                        isFromCache: state.isFromCache,
                      ),
                    ),
                  ),
                )
              else if (state.status == RecipeDetailsStatus.error)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorStateView(
                    title: 'Recipe unavailable',
                    message:
                        state.errorMessage ?? 'Could not fetch recipe details.',
                    onRetry: () => context
                        .read<RecipeDetailsCubit>()
                        .loadMealDetails(mealId),
                  ),
                )
              else
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: LoadingStateView(message: 'Loading full recipe...'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroAppBar extends StatelessWidget {
  const _HeroAppBar({
    required this.imageUrl,
    required this.expandedHeight,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  final String? imageUrl;
  final double expandedHeight;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      backgroundColor: AppColors.warmSurface,
      foregroundColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(6),
        child: _OverlayButton(child: const BackButton(color: Colors.white)),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _OverlayButton(
            child: IconButton(
              tooltip: isFavorite
                  ? 'Remove from Favorites'
                  : 'Save to Favorites',
              onPressed: onFavoriteToggle,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? AppColors.terracottaAccent : Colors.white,
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(url: imageUrl, iconSize: 48),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A translucent circle that keeps white icons readable on any photo.
class _OverlayButton extends StatelessWidget {
  const _OverlayButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.38),
      shape: BoxShape.circle,
    ),
    child: child,
  );
}

class _RecipeBody extends StatelessWidget {
  const _RecipeBody({required this.meal, required this.isFromCache});

  final MealDetail meal;
  final bool isFromCache;

  Future<void> _openYoutube(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    var launched = false;
    if (uri != null) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        launched = false;
      }
    }
    if (!launched && context.mounted) {
      AppSnackbar.showError(context, 'Could not open the video tutorial.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isWide = ResponsiveHelper.isWide(MediaQuery.sizeOf(context).width);

    final ingredients = IngredientsSection(
      ingredients: meal.ingredients,
      onAddAllToShoppingList: () => context
          .read<ShoppingCubit>()
          .addRecipeIngredients(meal.ingredients, recipeName: meal.name),
    );
    final instructions = InstructionSteps(steps: meal.instructionSteps);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isFromCache) ...[
          const CacheNotice(message: 'Viewing saved offline recipe copy.'),
          const SizedBox(height: 14),
        ],
        Text(meal.name, style: textTheme.headlineMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (meal.category?.isNotEmpty ?? false)
              _MetaBadge(
                label: meal.category!,
                icon: Icons.restaurant_rounded,
                background: AppColors.sageLight,
                foreground: AppColors.sagePrimary,
              ),
            if (meal.area?.isNotEmpty ?? false)
              _MetaBadge(
                label: meal.area!,
                icon: Icons.public_rounded,
                background: AppColors.terracottaSoft,
                foreground: AppColors.terracottaAccent,
              ),
          ],
        ),
        if (meal.tagList.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in meal.tagList)
                Chip(label: Text(tag), visualDensity: VisualDensity.compact),
            ],
          ),
        ],
        // if (meal.youtubeUrl?.isNotEmpty ?? false) ...[
        //   const SizedBox(height: 16),
        //   SizedBox(
        //     width: double.infinity,
        //     child: OutlinedButton.icon(
        //       onPressed: () => _openYoutube(context, meal.youtubeUrl!),
        //       icon: const Icon(
        //         Icons.play_circle_fill_rounded,
        //         color: AppColors.terracottaAccent,
        //       ),
        //       label: const Text('Watch Video Tutorial on YouTube'),
        //       style: OutlinedButton.styleFrom(
        //         foregroundColor: AppColors.inkPrimary,
        //         side: const BorderSide(color: AppColors.borderSubtle),
        //         padding: const EdgeInsets.symmetric(vertical: 13),
        //         shape: RoundedRectangleBorder(
        //           borderRadius: BorderRadius.circular(14),
        //         ),
        //       ),
        //     ),
        //   ),
        // ],
        const SizedBox(height: 24),
        // Two columns on wide screens, stacked on phones.
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: ingredients),
              const SizedBox(width: 32),
              Expanded(flex: 6, child: instructions),
            ],
          )
        else ...[
          ingredients,
          const SizedBox(height: 26),
          instructions,
        ],
      ],
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
