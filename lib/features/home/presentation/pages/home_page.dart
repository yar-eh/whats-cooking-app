import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/cache_notice.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../../recipes/presentation/pages/recipe_details_page.dart';
import '../../../recipes/presentation/widgets/recipe_sliver_grid.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/category_strip.dart';
import '../widgets/featured_meal_banner.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onSearchSubmitted,
    required this.onCategorySelected,
    required this.onSeeAllExplore,
  });

  final ValueChanged<String> onSearchSubmitted;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onSeeAllExplore;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) {
      widget.onSeeAllExplore();
    } else {
      widget.onSearchSubmitted(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CenteredContent(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              return RefreshIndicator(
                color: AppColors.sagePrimary,
                onRefresh: context.read<HomeCubit>().loadHomeFeed,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(pad, 16, pad, 0),
                      sliver: SliverToBoxAdapter(
                        child: _Header(
                          controller: _searchController,
                          onSubmitted: _submitSearch,
                          showCacheNotice: state.isFromCache,
                        ),
                      ),
                    ),
                    ..._buildBody(context, state, pad, textTheme),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBody(
    BuildContext context,
    HomeState state,
    double pad,
    TextTheme textTheme,
  ) {
    final isFirstLoad =
        state.status == HomeStatus.initial ||
        (state.status == HomeStatus.loading && !state.hasContent);
    if (isFirstLoad) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: LoadingStateView(message: "Curating today's kitchen picks..."),
        ),
      ];
    }

    if (state.status == HomeStatus.error && !state.hasContent) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorStateView(
            title: 'Kitchen feed unavailable',
            message:
                state.errorMessage ?? 'Please check your internet connection.',
            onRetry: context.read<HomeCubit>().loadHomeFeed,
          ),
        ),
      ];
    }

    final featured = state.featuredMeal;
    return [
      if (featured != null)
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 18, pad, 8),
          sliver: SliverToBoxAdapter(
            child: FeaturedMealBanner(
              meal: featured,
              isFavorite: context.select(
                (FavoritesCubit cubit) => cubit.state.isFavorite(featured.id),
              ),
              onTap: () =>
                  RecipeDetailsPage.open(context, featured.toSummary()),
              onFavoriteToggle: () => context
                  .read<FavoritesCubit>()
                  .toggleFavorite(featured.toSummary()),
              onShuffle: context.read<HomeCubit>().loadHomeFeed,
            ),
          ),
        ),
      if (state.categories.isNotEmpty) ...[
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 18, pad, 10),
          sliver: SliverToBoxAdapter(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Categories', style: textTheme.titleLarge),
                TextButton(
                  onPressed: widget.onSeeAllExplore,
                  child: const Text('Explore All'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          sliver: SliverToBoxAdapter(
            child: CategoryStrip(
              categories: state.categories,
              onCategoryTap: widget.onCategorySelected,
            ),
          ),
        ),
      ],
      if (state.recommendedMeals.isNotEmpty) ...[
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 20, pad, 12),
          sliver: SliverToBoxAdapter(
            child: Text('Recommended Recipes', style: textTheme.titleLarge),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, 28),
          sliver: RecipeSliverGrid(meals: state.recommendedMeals),
        ),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.onSubmitted,
    required this.showCacheNotice,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final bool showCacheNotice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.sageLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.soup_kitchen_rounded,
                color: AppColors.sagePrimary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppConstants.appName, style: textTheme.headlineMedium),
                  Text(AppConstants.tagline, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            hintText: 'What are you craving today?',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: IconButton(
              tooltip: 'Search',
              onPressed: () => onSubmitted(controller.text),
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.sagePrimary,
              ),
            ),
          ),
        ),
        if (showCacheNotice) ...[
          const SizedBox(height: 12),
          const CacheNotice(
            message: 'Offline mode: showing cached kitchen picks.',
          ),
        ],
      ],
    );
  }
}
