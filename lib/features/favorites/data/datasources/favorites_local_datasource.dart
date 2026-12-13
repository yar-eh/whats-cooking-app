import '../../../../core/storage/hive_service.dart';
import '../../../recipes/data/models/meal_summary_model.dart';

abstract interface class FavoritesLocalDataSource {
  /// Newest favorite first.
  List<MealSummaryModel> getFavorites();
  Future<void> saveFavorite(MealSummaryModel meal);
  Future<void> removeFavorite(String id);
  bool isFavorite(String id);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  FavoritesLocalDataSourceImpl(this._hive);

  final HiveService _hive;

  @override
  List<MealSummaryModel> getFavorites() => _hive.favoritesBox.values
      .whereType<Map<dynamic, dynamic>>()
      .map(MealSummaryModel.fromMap)
      .where((meal) => meal.id.isNotEmpty)
      .toList()
      .reversed
      .toList();

  @override
  Future<void> saveFavorite(MealSummaryModel meal) async {
    if (meal.id.isEmpty) return;
    await _hive.favoritesBox.put(meal.id, meal.toMap());
  }

  @override
  Future<void> removeFavorite(String id) => _hive.favoritesBox.delete(id);

  @override
  bool isFavorite(String id) => _hive.favoritesBox.containsKey(id);
}
