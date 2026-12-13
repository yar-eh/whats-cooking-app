import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/responsive_helper.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../domain/entities/meal_summary.dart';
import '../pages/recipe_details_page.dart';
import 'recipe_card.dart';

/// A responsive grid of recipe cards: as many columns as fit the width.
/// Handles opening a recipe and toggling favorites itself.
class RecipeSliverGrid extends StatelessWidget {
  const RecipeSliverGrid({super.key, required this.meals});

  final List<MealSummary> meals;

  @override
  Widget build(BuildContext context) {
    final favoriteIds = context.select(
      (FavoritesCubit cubit) =>
          cubit.state.favorites.map((meal) => meal.id).toSet(),
    );

    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: ResponsiveHelper.recipeCardMaxExtent,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];
        return RecipeCard(
          meal: meal,
          isFavorite: favoriteIds.contains(meal.id),
          onTap: () => RecipeDetailsPage.open(context, meal),
          onFavoriteToggle: () =>
              context.read<FavoritesCubit>().toggleFavorite(meal),
        );
      },
    );
  }
}
