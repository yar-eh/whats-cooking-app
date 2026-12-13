import '../../../../core/constants/hive_constants.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/category_model.dart';
import '../models/meal_detail_model.dart';
import '../models/meal_summary_model.dart';

/// Offline cache for everything the recipes feature loads from the network.
abstract interface class RecipesLocalDataSource {
  Future<void> cacheMealDetail(MealDetailModel meal);
  MealDetailModel? getCachedMealDetail(String id);

  Future<void> cacheCategories(List<CategoryModel> categories);
  List<CategoryModel> getCachedCategories();

  Future<void> cacheAreas(List<String> areas);
  List<String> getCachedAreas();

  Future<void> cacheFeaturedMeal(MealDetailModel meal);
  MealDetailModel? getCachedFeaturedMeal();

  Future<void> cacheRecommendedMeals(List<MealSummaryModel> meals);
  List<MealSummaryModel> getCachedRecommendedMeals();
}

class RecipesLocalDataSourceImpl implements RecipesLocalDataSource {
  RecipesLocalDataSourceImpl(this._hive);

  final HiveService _hive;

  @override
  Future<void> cacheMealDetail(MealDetailModel meal) async {
    if (meal.id.isEmpty) return;
    await _hive.mealCacheBox.put(meal.id, meal.toMap());
  }

  @override
  MealDetailModel? getCachedMealDetail(String id) {
    final raw = _hive.mealCacheBox.get(id);
    return raw == null ? null : MealDetailModel.fromMap(raw);
  }

  @override
  Future<void> cacheCategories(List<CategoryModel> categories) =>
      _hive.metaCacheBox.put(HiveConstants.cachedCategoriesKey, [
        for (final category in categories) category.toMap(),
      ]);

  @override
  List<CategoryModel> getCachedCategories() =>
      _readList(HiveConstants.cachedCategoriesKey)
          .map(CategoryModel.fromMap)
          .where((category) => category.name.isNotEmpty)
          .toList();

  @override
  Future<void> cacheAreas(List<String> areas) =>
      _hive.metaCacheBox.put(HiveConstants.cachedAreasKey, areas);

  @override
  List<String> getCachedAreas() {
    final raw = _hive.metaCacheBox.get(HiveConstants.cachedAreasKey);
    if (raw is! List) return const [];
    return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }

  @override
  Future<void> cacheFeaturedMeal(MealDetailModel meal) async {
    if (meal.id.isEmpty) return;
    await _hive.metaCacheBox.put(
      HiveConstants.cachedFeaturedMealKey,
      meal.toMap(),
    );
    await cacheMealDetail(meal);
  }

  @override
  MealDetailModel? getCachedFeaturedMeal() {
    final raw = _hive.metaCacheBox.get(HiveConstants.cachedFeaturedMealKey);
    return raw is Map ? MealDetailModel.fromMap(raw) : null;
  }

  @override
  Future<void> cacheRecommendedMeals(List<MealSummaryModel> meals) =>
      _hive.metaCacheBox.put(HiveConstants.cachedRecommendedMealsKey, [
        for (final meal in meals) meal.toMap(),
      ]);

  @override
  List<MealSummaryModel> getCachedRecommendedMeals() =>
      _readList(HiveConstants.cachedRecommendedMealsKey)
          .map(MealSummaryModel.fromMap)
          .where((meal) => meal.id.isNotEmpty)
          .toList();

  List<Map<dynamic, dynamic>> _readList(String key) {
    final raw = _hive.metaCacheBox.get(key);
    return raw is List
        ? raw.whereType<Map<dynamic, dynamic>>().toList()
        : const [];
  }
}
