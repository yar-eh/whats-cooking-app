import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/responsive_helper.dart';
import '../core/widgets/app_snackbar.dart';
import '../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../features/favorites/presentation/cubit/favorites_state.dart';
import '../features/favorites/presentation/pages/favorites_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/recipes/presentation/cubit/explore_cubit.dart';
import '../features/recipes/presentation/pages/explore_page.dart';
import '../features/shopping/presentation/cubit/shopping_cubit.dart';
import '../features/shopping/presentation/cubit/shopping_state.dart';
import '../features/shopping/presentation/pages/shopping_list_page.dart';

enum _Tab { home, explore, favorites, shopping }

/// The main screen: a bottom navigation bar on phones and a side navigation
/// rail on wide screens. It also shows the snackbars requested by the
/// favorites and shopping cubits, whichever screen the user is on.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  _Tab _tab = _Tab.home;

  void _goTo(_Tab tab) => setState(() => _tab = tab);

  void _openExploreWithQuery(String query) {
    context.read<ExploreCubit>().searchMeals(query);
    _goTo(_Tab.explore);
  }

  void _openExploreWithCategory(String category) {
    context.read<ExploreCubit>().selectCategory(category);
    _goTo(_Tab.explore);
  }

  @override
  Widget build(BuildContext context) {
    final shoppingCount = context.select(
      (ShoppingCubit cubit) => cubit.state.unpurchasedCount,
    );
    final destinations = _destinations(shoppingCount);

    final pages = IndexedStack(
      index: _tab.index,
      children: [
        HomePage(
          onSearchSubmitted: _openExploreWithQuery,
          onCategorySelected: _openExploreWithCategory,
          onSeeAllExplore: () => _goTo(_Tab.explore),
        ),
        const ExplorePage(),
        FavoritesPage(onExploreTap: () => _goTo(_Tab.explore)),
        ShoppingListPage(onExploreTap: () => _goTo(_Tab.explore)),
      ],
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<FavoritesCubit, FavoritesState>(
          listenWhen: (previous, current) =>
              current.feedback != null && previous.feedback != current.feedback,
          listener: (context, state) =>
              AppSnackbar.show(context, state.feedback!),
        ),
        BlocListener<ShoppingCubit, ShoppingState>(
          listenWhen: (previous, current) =>
              current.feedback != null && previous.feedback != current.feedback,
          listener: (context, state) =>
              AppSnackbar.show(context, state.feedback!),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!ResponsiveHelper.isWide(constraints.maxWidth)) {
            return Scaffold(
              body: pages,
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab.index,
                onDestinationSelected: (index) => _goTo(_Tab.values[index]),
                destinations: [
                  for (final item in destinations)
                    NavigationDestination(
                      icon: item.icon,
                      selectedIcon: item.selectedIcon,
                      label: item.label,
                    ),
                ],
              ),
            );
          }

          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _tab.index,
                  onDestinationSelected: (index) => _goTo(_Tab.values[index]),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: AppColors.warmSurface,
                  indicatorColor: AppColors.sageLight,
                  destinations: [
                    for (final item in destinations)
                      NavigationRailDestination(
                        icon: item.icon,
                        selectedIcon: item.selectedIcon,
                        label: Text(item.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.borderSubtle),
                Expanded(child: pages),
              ],
            ),
          );
        },
      ),
    );
  }

  List<_Destination> _destinations(int shoppingCount) => [
    const _Destination(
      label: 'Home',
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
    ),
    const _Destination(
      label: 'Explore',
      icon: Icon(Icons.explore_outlined),
      selectedIcon: Icon(Icons.explore_rounded),
    ),
    const _Destination(
      label: 'Favorites',
      icon: Icon(Icons.favorite_outline_rounded),
      selectedIcon: Icon(Icons.favorite_rounded),
    ),
    _Destination(
      label: 'Shopping',
      icon: _badged(Icons.shopping_bag_outlined, shoppingCount),
      selectedIcon: _badged(Icons.shopping_bag_rounded, shoppingCount),
    ),
  ];

  Widget _badged(IconData icon, int count) {
    if (count <= 0) return Icon(icon);
    return Badge(
      backgroundColor: AppColors.terracottaAccent,
      textColor: Colors.white,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon),
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final Widget icon;
  final Widget selectedIcon;
}
