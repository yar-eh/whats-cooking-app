import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/meal_detail.dart';
import '../../domain/entities/meal_summary.dart';
import '../../domain/repositories/recipes_repository.dart';
import '../datasources/recipes_local_datasource.dart';
import '../datasources/recipes_remote_datasource.dart';
import '../models/category_model.dart';
import '../models/meal_summary_model.dart';

class RecipesRepositoryImpl implements RecipesRepository {
  RecipesRepositoryImpl({required this._remote, required this._local});

  final RecipesRemoteDataSource _remote;
  final RecipesLocalDataSource _local;

  @override
  Future<Result<List<MealSummary>>> searchMealsByName(String query) =>
      guardResult(
        () async => _visibleMeals(await _remote.searchMealsByName(query)),
        fallbackMessage: 'Unable to search recipes right now.',
      );

  @override
  Future<Result<List<MealSummary>>> filterMeals({
    String? category,
    String? area,
  }) {
    final hasCategory = category != null && category.isNotEmpty;
    return guardResult(
      () => hasCategory
          ? _remote.filterByCategory(category)
          : _remote.filterByArea(area ?? ''),
      fallbackMessage: 'Unable to filter recipes right now.',
    );
  }

  @override
  Future<Result<FilterOptions>> getFilterOptions() => _withCache(
    fetch: () async {
      final categories = _visibleCategories(await _remote.getCategories());
      final areas = await _remote.getAreas();
      if (categories.isNotEmpty) await _local.cacheCategories(categories);
      if (areas.isNotEmpty) await _local.cacheAreas(areas);
      return FilterOptions(categories: categories, areas: areas);
    },
    cached: () {
      final categories = _visibleCategories(_local.getCachedCategories());
      final areas = _local.getCachedAreas();
      return categories.isEmpty && areas.isEmpty
          ? null
          : FilterOptions(categories: categories, areas: areas);
    },
    fallbackMessage: 'Unable to load categories and cuisines.',
  );

  @override
  Future<Result<List<CategoryEntity>>> getCategories() => _withCache(
    fetch: () async {
      final categories = _visibleCategories(await _remote.getCategories());
      if (categories.isNotEmpty) await _local.cacheCategories(categories);
      return categories;
    },
    cached: () {
      final categories = _visibleCategories(_local.getCachedCategories());
      return categories.isEmpty ? null : categories;
    },
    fallbackMessage: 'Unable to load categories.',
  );

  @override
  Future<Result<MealDetail>> getMealDetails(String mealId) => _withCache(
    fetch: () async {
      final detail = await _remote.getMealDetailsById(mealId);
      await _local.cacheMealDetail(detail);
      return detail;
    },
    cached: () => _local.getCachedMealDetail(mealId),
    fallbackMessage: 'Unable to load recipe details.',
  );

  @override
  Future<Result<MealDetail>> getFeaturedMeal() => _withCache(
    fetch: () async {
      var meal = await _remote.getRandomMeal();
      // The random endpoint ignores our filters, so ask again a few times if
      // it picked a hidden category.
      for (
        var attempt = 0;
        attempt < 3 && !_isVisible(meal.category);
        attempt++
      ) {
        meal = await _remote.getRandomMeal();
      }
      await _local.cacheFeaturedMeal(meal);
      return meal;
    },
    cached: () {
      final meal = _local.getCachedFeaturedMeal();
      return meal != null && _isVisible(meal.category) ? meal : null;
    },
    fallbackMessage: 'Unable to load a featured meal.',
  );

  @override
  Future<Result<List<MealSummary>>> getRecommendedMeals() => _withCache(
    fetch: () async {
      final meals = _visibleMeals(
        await _remote.searchMealsByName(AppConstants.recommendedSeedQuery),
      ).take(AppConstants.recommendedMealsCount).toList();
      if (meals.isNotEmpty) await _local.cacheRecommendedMeals(meals);
      return meals;
    },
    cached: () {
      final meals = _visibleMeals(_local.getCachedRecommendedMeals());
      return meals.isEmpty ? null : meals;
    },
    fallbackMessage: 'Unable to load recommended recipes.',
  );

  bool _isVisible(String? category) =>
      category == null ||
      !AppConstants.hiddenCategories.contains(category.trim().toLowerCase());

  List<CategoryModel> _visibleCategories(List<CategoryModel> categories) =>
      categories.where((category) => _isVisible(category.name)).toList();

  /// Meals from `filter.php?a=` carry no category, so they cannot be checked
  /// here; every other list drops meals from hidden categories.
  List<MealSummaryModel> _visibleMeals(List<MealSummaryModel> meals) =>
      meals.where((meal) => _isVisible(meal.category)).toList();

  /// Runs [fetch]; if it fails, returns [cached] data (marked `fromCache`)
  /// when there is any, otherwise the failure.
  Future<Result<T>> _withCache<T>({
    required Future<T> Function() fetch,
    required T? Function() cached,
    required String fallbackMessage,
  }) async {
    Failure failure;
    try {
      return Success(await fetch());
    } on AppException catch (error) {
      failure = Failure.fromException(error);
    } catch (_) {
      failure = Failure(message: fallbackMessage);
    }

    final cachedData = cached();
    return cachedData == null
        ? Failed(failure)
        : Success(cachedData, fromCache: true);
  }
}
