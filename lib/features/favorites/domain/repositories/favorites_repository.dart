import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/meal_summary.dart';

abstract interface class FavoritesRepository {
  Future<Result<List<MealSummary>>> getFavorites();

  /// Adds the meal if it is not a favorite yet, removes it otherwise, and
  /// returns the updated list.
  Future<Result<List<MealSummary>>> toggleFavorite(MealSummary meal);
}
