import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../recipes/presentation/widgets/recipe_sliver_grid.dart';
import '../cubit/favorites_cubit.dart';
import '../cubit/favorites_state.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.onExploreTap});

  final VoidCallback onExploreTap;

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Favorites')),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          switch (state.status) {
            case FavoritesStatus.initial:
            case FavoritesStatus.loading:
              return const LoadingStateView(
                message: 'Loading your saved recipes...',
              );
            case FavoritesStatus.error:
              return ErrorStateView(
                title: 'Favorites unavailable',
                message: state.errorMessage ?? 'Could not read saved recipes.',
                onRetry: context.read<FavoritesCubit>().loadFavorites,
              );
            case FavoritesStatus.loaded:
              if (state.favorites.isEmpty) {
                return EmptyStateView(
                  title: 'No favorites yet',
                  message: 'Tap the heart icon on any recipe to keep it handy for later.',
                  icon: Icons.favorite_border_rounded,
                  action: ElevatedButton(
                    onPressed: onExploreTap,
                    child: const Text('Explore Recipes'),
                  ),
                );
              }
              return CenteredContent(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(pad, 12, pad, 24),
                      sliver: RecipeSliverGrid(meals: state.favorites),
                    ),
                  ],
                ),
              );
          }
        },
      ),
    );
  }
}
