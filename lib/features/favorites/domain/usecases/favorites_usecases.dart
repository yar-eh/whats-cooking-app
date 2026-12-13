import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/meal_summary.dart';
import '../repositories/favorites_repository.dart';

class GetFavoritesUseCase {
  const GetFavoritesUseCase(this._repository);
  final FavoritesRepository _repository;

  Future<Result<List<MealSummary>>> call() => _repository.getFavorites();
}

class ToggleFavoriteUseCase {
  const ToggleFavoriteUseCase(this._repository);
  final FavoritesRepository _repository;

  Future<Result<List<MealSummary>>> call(MealSummary meal) =>
      _repository.toggleFavorite(meal);
}
