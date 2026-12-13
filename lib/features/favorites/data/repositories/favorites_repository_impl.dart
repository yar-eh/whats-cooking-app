import '../../../../core/result/result.dart';
import '../../../recipes/data/models/meal_summary_model.dart';
import '../../../recipes/domain/entities/meal_summary.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_datasource.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._local);

  final FavoritesLocalDataSource _local;

  @override
  Future<Result<List<MealSummary>>> getFavorites() => guardResult(
    () async => _local.getFavorites(),
    fallbackMessage: 'Unable to load saved favorites.',
  );

  @override
  Future<Result<List<MealSummary>>> toggleFavorite(MealSummary meal) =>
      guardResult(() async {
        if (_local.isFavorite(meal.id)) {
          await _local.removeFavorite(meal.id);
        } else {
          await _local.saveFavorite(MealSummaryModel.fromEntity(meal));
        }
        return _local.getFavorites();
      }, fallbackMessage: 'Unable to update favorites.');
}
