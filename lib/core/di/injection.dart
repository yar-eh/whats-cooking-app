import 'package:get_it/get_it.dart';

import '../../features/favorites/data/datasources/favorites_local_datasource.dart';
import '../../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../../features/favorites/domain/repositories/favorites_repository.dart';
import '../../features/favorites/domain/usecases/favorites_usecases.dart';
import '../../features/favorites/presentation/cubit/favorites_cubit.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_home_feed_usecase.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/recipes/data/datasources/recipes_local_datasource.dart';
import '../../features/recipes/data/datasources/recipes_remote_datasource.dart';
import '../../features/recipes/data/repositories/recipes_repository_impl.dart';
import '../../features/recipes/domain/repositories/recipes_repository.dart';
import '../../features/recipes/domain/usecases/recipes_usecases.dart';
import '../../features/recipes/presentation/cubit/explore_cubit.dart';
import '../../features/recipes/presentation/cubit/recipe_details_cubit.dart';
import '../../features/shopping/data/datasources/shopping_local_datasource.dart';
import '../../features/shopping/data/repositories/shopping_repository_impl.dart';
import '../../features/shopping/domain/repositories/shopping_repository.dart';
import '../../features/shopping/domain/usecases/shopping_usecases.dart';
import '../../features/shopping/presentation/cubit/shopping_cubit.dart';
import '../network/dio_client.dart';
import '../storage/hive_service.dart';

final getIt = GetIt.instance;

/// Registers every dependency. Cubits are factories: whoever provides one
/// (`BlocProvider`) owns it and closes it.
Future<void> configureDependencies() async {
  final hive = HiveService();
  await hive.init();

  getIt
    // Core
    ..registerSingleton<HiveService>(hive)
    ..registerLazySingleton<DioClient>(DioClient.new)
    // Recipes
    ..registerLazySingleton<RecipesRemoteDataSource>(
      () => RecipesRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<RecipesLocalDataSource>(
      () => RecipesLocalDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<RecipesRepository>(
      () => RecipesRepositoryImpl(remote: getIt(), local: getIt()),
    )
    ..registerFactory(() => SearchMealsUseCase(getIt()))
    ..registerFactory(() => FilterMealsUseCase(getIt()))
    ..registerFactory(() => GetFilterOptionsUseCase(getIt()))
    ..registerFactory(() => GetMealDetailsUseCase(getIt()))
    ..registerFactory(
      () => ExploreCubit(
        searchMeals: getIt(),
        filterMeals: getIt(),
        getFilterOptions: getIt(),
      ),
    )
    ..registerFactory(() => RecipeDetailsCubit(getIt()))
    // Home
    ..registerLazySingleton<HomeRepository>(() => HomeRepositoryImpl(getIt()))
    ..registerFactory(() => GetHomeFeedUseCase(getIt()))
    ..registerFactory(() => HomeCubit(getIt()))
    // Favorites
    ..registerLazySingleton<FavoritesLocalDataSource>(
      () => FavoritesLocalDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetFavoritesUseCase(getIt()))
    ..registerFactory(() => ToggleFavoriteUseCase(getIt()))
    ..registerFactory(
      () => FavoritesCubit(getFavorites: getIt(), toggleFavorite: getIt()),
    )
    // Shopping
    ..registerLazySingleton<ShoppingLocalDataSource>(
      () => ShoppingLocalDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ShoppingRepository>(
      () => ShoppingRepositoryImpl(getIt()),
    )
    ..registerFactory(() => GetShoppingItemsUseCase(getIt()))
    ..registerFactory(() => AddShoppingItemUseCase(getIt()))
    ..registerFactory(() => AddRecipeIngredientsUseCase(getIt()))
    ..registerFactory(() => ToggleShoppingItemUseCase(getIt()))
    ..registerFactory(() => RemoveShoppingItemUseCase(getIt()))
    ..registerFactory(() => RestoreShoppingItemUseCase(getIt()))
    ..registerFactory(() => ClearPurchasedShoppingItemsUseCase(getIt()))
    ..registerFactory(
      () => ShoppingCubit(
        getItems: getIt(),
        addItem: getIt(),
        addRecipeIngredients: getIt(),
        toggleItem: getIt(),
        removeItem: getIt(),
        restoreItem: getIt(),
        clearPurchased: getIt(),
      ),
    );
}
