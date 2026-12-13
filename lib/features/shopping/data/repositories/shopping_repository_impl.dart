import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/ingredient_item.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../datasources/shopping_local_datasource.dart';
import '../models/shopping_item_model.dart';

class ShoppingRepositoryImpl implements ShoppingRepository {
  ShoppingRepositoryImpl(this._local);

  final ShoppingLocalDataSource _local;

  @override
  Future<Result<List<ShoppingItem>>> getItems() => guardResult(
    () async => _local.getItems(),
    fallbackMessage: 'Unable to load shopping list.',
  );

  @override
  Future<Result<List<ShoppingItem>>> addManualItem({
    required String name,
    String? measure,
  }) => guardResult(() async {
    final cleanName = name.trim();
    final cleanMeasure = _blankToNull(measure);
    final key = _keyFor(cleanName);
    final existing = _find(key);

    // Adding something that is already listed un-checks it and updates the
    // quantity instead of creating a duplicate.
    await _local.putItem(
      ShoppingItemModel(
        id: key,
        name: existing?.name ?? _capitalizeFirst(cleanName),
        measure: cleanMeasure ?? existing?.measure,
        sourceRecipe: existing?.sourceRecipe,
      ),
    );
    return _local.getItems();
  }, fallbackMessage: 'Could not add item to shopping list.');

  @override
  Future<Result<List<ShoppingItem>>> addRecipeIngredients(
    List<IngredientItem> ingredients, {
    String? recipeName,
  }) => guardResult(() async {
    final knownKeys = _local
        .getItems()
        .map((item) => _keyFor(item.name))
        .toSet();

    for (final ingredient in ingredients) {
      final name = ingredient.name.trim();
      final key = _keyFor(name);
      // `add` returns false when the key was already present.
      if (name.isEmpty || !knownKeys.add(key)) continue;

      await _local.putItem(
        ShoppingItemModel(
          id: key,
          name: name,
          measure: _blankToNull(ingredient.measure),
          sourceRecipe: recipeName,
        ),
      );
    }
    return _local.getItems();
  }, fallbackMessage: 'Could not add recipe ingredients.');

  @override
  Future<Result<List<ShoppingItem>>> toggleItemPurchased(String id) =>
      guardResult(() async {
        final item = _find(id);
        if (item != null) {
          await _local.putItem(
            ShoppingItemModel.fromEntity(
              item.copyWith(isPurchased: !item.isPurchased),
            ),
          );
        }
        return _local.getItems();
      }, fallbackMessage: 'Could not update item status.');

  @override
  Future<Result<List<ShoppingItem>>> removeItem(String id) =>
      guardResult(() async {
        await _local.removeItem(id);
        return _local.getItems();
      }, fallbackMessage: 'Could not remove item.');

  @override
  Future<Result<List<ShoppingItem>>> restoreItem(ShoppingItem item) =>
      guardResult(() async {
        await _local.putItem(ShoppingItemModel.fromEntity(item));
        return _local.getItems();
      }, fallbackMessage: 'Could not restore item.');

  @override
  Future<Result<List<ShoppingItem>>> clearPurchased() => guardResult(() async {
    final purchasedIds = _local
        .getItems()
        .where((item) => item.isPurchased)
        .map((item) => item.id);
    await _local.removeItems(purchasedIds.toList());
    return _local.getItems();
  }, fallbackMessage: 'Could not clear purchased items.');

  ShoppingItem? _find(String id) {
    for (final item in _local.getItems()) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Items are identified by their lower-cased name.
  String _keyFor(String name) => name.trim().toLowerCase();

  String? _blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  String _capitalizeFirst(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);
}
