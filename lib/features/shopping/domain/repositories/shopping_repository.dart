import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/ingredient_item.dart';
import '../entities/shopping_item.dart';

/// Every method returns the full, updated list.
abstract interface class ShoppingRepository {
  Future<Result<List<ShoppingItem>>> getItems();

  Future<Result<List<ShoppingItem>>> addManualItem({
    required String name,
    String? measure,
  });

  /// Adds ingredients that are not on the list yet (matched by name).
  Future<Result<List<ShoppingItem>>> addRecipeIngredients(
    List<IngredientItem> ingredients, {
    String? recipeName,
  });

  Future<Result<List<ShoppingItem>>> toggleItemPurchased(String id);
  Future<Result<List<ShoppingItem>>> removeItem(String id);

  /// Puts back an item exactly as it was (used by "Undo").
  Future<Result<List<ShoppingItem>>> restoreItem(ShoppingItem item);
  Future<Result<List<ShoppingItem>>> clearPurchased();
}
