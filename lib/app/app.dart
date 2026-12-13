import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants/app_constants.dart';
import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/recipes/presentation/cubit/explore_cubit.dart';
import '../features/shopping/presentation/cubit/shopping_cubit.dart';
import 'app_shell.dart';

class WhatsCookingApp extends StatelessWidget {
  const WhatsCookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<HomeCubit>()..loadHomeFeed()),
        BlocProvider(
          create: (_) => getIt<ExploreCubit>()..loadInitialExplore(),
        ),
        BlocProvider(create: (_) => getIt<FavoritesCubit>()..loadFavorites()),
        BlocProvider(create: (_) => getIt<ShoppingCubit>()..loadShoppingList()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AppShell(),
      ),
    );
  }
}
