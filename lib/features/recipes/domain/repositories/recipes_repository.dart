import '../../../../core/result/result.dart';
import '../entities/category_entity.dart';
import '../entities/meal_detail.dart';
import '../entities/meal_summary.dart';

class FilterOptions {
  const FilterOptions({required this.categories, required this.areas});

  final List<CategoryEntity> categories;
  final List<String> areas;
}

/// Every method falls back to locally cached data when the network fails, and
/// then returns a [Success] with `fromCache: true`.
abstract interface class RecipesRepository {
  Future<Result<List<MealSummary>>> searchMealsByName(String query);

  /// Filters by [category] or, when it is null, by [area]. Only one filter can
  /// apply at a time (the API cannot combine them).
  Future<Result<List<MealSummary>>> filterMeals({
    String? category,
    String? area,
  });

  Future<Result<FilterOptions>> getFilterOptions();
  Future<Result<List<CategoryEntity>>> getCategories();
  Future<Result<MealDetail>> getMealDetails(String mealId);
  Future<Result<MealDetail>> getFeaturedMeal();
  Future<Result<List<MealSummary>>> getRecommendedMeals();
}
