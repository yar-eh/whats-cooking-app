import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/ingredient_item.dart';
import '../entities/shopping_item.dart';
import '../repositories/shopping_repository.dart';

typedef ShoppingResult = Future<Result<List<ShoppingItem>>>;

class GetShoppingItemsUseCase {
  const GetShoppingItemsUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call() => _repository.getItems();
}

class AddShoppingItemUseCase {
  const AddShoppingItemUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call({required String name, String? measure}) =>
      _repository.addManualItem(name: name, measure: measure);
}

class AddRecipeIngredientsUseCase {
  const AddRecipeIngredientsUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call(List<IngredientItem> ingredients, {String? recipeName}) =>
      _repository.addRecipeIngredients(ingredients, recipeName: recipeName);
}

class ToggleShoppingItemUseCase {
  const ToggleShoppingItemUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call(String id) => _repository.toggleItemPurchased(id);
}

class RemoveShoppingItemUseCase {
  const RemoveShoppingItemUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call(String id) => _repository.removeItem(id);
}

class RestoreShoppingItemUseCase {
  const RestoreShoppingItemUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call(ShoppingItem item) => _repository.restoreItem(item);
}

class ClearPurchasedShoppingItemsUseCase {
  const ClearPurchasedShoppingItemsUseCase(this._repository);
  final ShoppingRepository _repository;

  ShoppingResult call() => _repository.clearPurchased();
}
