import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/cache_notice.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/explore_cubit.dart';
import '../cubit/explore_state.dart';
import '../widgets/filter_bar.dart';
import '../widgets/recipe_sliver_grid.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<ExploreCubit>().searchMeals('');
  }

  void _resetFilters() {
    _searchController.clear();
    context.read<ExploreCubit>().loadInitialExplore();
  }

  @override
  Widget build(BuildContext context) {
    final pad = ResponsiveHelper.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Recipes'),
        actions: [
          IconButton(
            tooltip: 'Reset filters',
            onPressed: _resetFilters,
            icon: const Icon(Icons.filter_alt_off_rounded),
          ),
        ],
      ),
      body: CenteredContent(
        // Keeps the text field in sync when a search starts elsewhere (for
        // example from the home screen).
        child: BlocListener<ExploreCubit, ExploreState>(
          listenWhen: (previous, current) =>
              previous.searchQuery != current.searchQuery &&
              _searchController.text.trim() != current.searchQuery,
          listener: (context, state) {
            _searchController.value = TextEditingValue(
              text: state.searchQuery,
              selection: TextSelection.collapsed(
                offset: state.searchQuery.length,
              ),
            );
          },
          child: BlocBuilder<ExploreCubit, ExploreState>(
            builder: (context, state) {
              final cubit = context.read<ExploreCubit>();
              return RefreshIndicator(
                color: AppColors.sagePrimary,
                onRefresh: cubit.refreshCurrent,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(pad, 8, pad, 12),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SearchField(
                              controller: _searchController,
                              onChanged: cubit.onSearchChanged,
                              onSubmitted: cubit.searchMeals,
                              onClear: _clearSearch,
                            ),
                            const SizedBox(height: 12),
                            FilterBar(
                              categories: state.categories,
                              areas: state.areas,
                              selectedCategory: state.selectedCategory,
                              selectedArea: state.selectedArea,
                              onCategorySelected: cubit.selectCategory,
                              onAreaSelected: cubit.selectArea,
                            ),
                            if (state.isFromCache) ...[
                              const SizedBox(height: 10),
                              const CacheNotice(
                                message: 'Showing saved results while offline.',
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    ..._buildBody(context, state, pad),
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
    ExploreState state,
    double pad,
  ) {
    switch (state.status) {
      case ExploreStatus.initial:
      case ExploreStatus.loading:
        return const [
          SliverFillRemaining(
            hasScrollBody: false,
            child: LoadingStateView(
              message: 'Searching the kitchen catalog...',
            ),
          ),
        ];
      case ExploreStatus.error:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorStateView(
              title: 'Unable to load recipes',
              message:
                  state.errorMessage ??
                  'Please check your connection and try again.',
              onRetry: context.read<ExploreCubit>().refreshCurrent,
            ),
          ),
        ];
      case ExploreStatus.empty:
        return [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyStateView(
              title: 'No matching recipes',
              message: 'Try another dish name, category, or cuisine.',
              icon: Icons.search_off_rounded,
              action: OutlinedButton(
                onPressed: _clearSearch,
                child: const Text('Show All Recipes'),
              ),
            ),
          ),
        ];
      case ExploreStatus.loaded:
        return [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 4, pad, 24),
            sliver: RecipeSliverGrid(meals: state.meals),
          ),
        ];
    }
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: 'Search recipes by name (e.g., Arrabiata, Curry)...',
        prefixIcon: const Icon(Icons.search_rounded),
        // Rebuilds only the clear button when the text changes.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (_, value, __) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: onClear,
                  icon: const Icon(Icons.clear_rounded),
                ),
        ),
      ),
    );
  }
}
