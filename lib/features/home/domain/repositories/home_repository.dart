import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/category_entity.dart';
import '../../../recipes/domain/entities/meal_detail.dart';
import '../../../recipes/domain/entities/meal_summary.dart';

class HomeFeed {
  const HomeFeed({
    this.featuredMeal,
    this.categories = const [],
    this.recommendedMeals = const [],
    this.fromCache = false,
  });

  final MealDetail? featuredMeal;
  final List<CategoryEntity> categories;
  final List<MealSummary> recommendedMeals;

  /// True when at least one section came from the offline cache.
  final bool fromCache;
}

abstract interface class HomeRepository {
  Future<Result<HomeFeed>> getHomeFeed();
}
