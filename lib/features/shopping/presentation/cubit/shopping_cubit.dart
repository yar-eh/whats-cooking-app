import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/presentation/ui_message.dart';
import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/ingredient_item.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/usecases/shopping_usecases.dart';
import 'shopping_state.dart';

class ShoppingCubit extends Cubit<ShoppingState> {
  ShoppingCubit({
    required this._getItems,
    required this._addItem,
    required this._addRecipeIngredients,
    required this._toggleItem,
    required this._removeItem,
    required this._restoreItem,
    required this._clearPurchased,
  }) : super(const ShoppingState());

  final GetShoppingItemsUseCase _getItems;
  final AddShoppingItemUseCase _addItem;
  final AddRecipeIngredientsUseCase _addRecipeIngredients;
  final ToggleShoppingItemUseCase _toggleItem;
  final RemoveShoppingItemUseCase _removeItem;
  final RestoreShoppingItemUseCase _restoreItem;
  final ClearPurchasedShoppingItemsUseCase _clearPurchased;

  Future<void> loadShoppingList() async {
    emit(state.copyWith(status: ShoppingStatus.loading));
    switch (await _getItems()) {
      case Success(:final data):
        emit(state.copyWith(status: ShoppingStatus.loaded, items: data));
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: ShoppingStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }

  Future<void> addManualItem({required String name, String? measure}) => _apply(
    _addItem(name: name, measure: measure),
    success: UiMessage.success('Added "${name.trim()}" to Shopping List'),
  );

  Future<void> addRecipeIngredients(
    List<IngredientItem> ingredients, {
    String? recipeName,
  }) async {
    final countBefore = state.items.length;
    final result = await _addRecipeIngredients(
      ingredients,
      recipeName: recipeName,
    );
    final added = switch (result) {
      Success(:final data) => data.length - countBefore,
      Failed() => 0,
    };
    await _apply(
      Future.value(result),
      success: added > 0
          ? UiMessage.success(
              'Added $added ingredient${added == 1 ? '' : 's'} to Shopping List',
            )
          : UiMessage.info('Ingredients are already on your Shopping List'),
    );
  }

  Future<void> toggleItemPurchased(String id) => _apply(_toggleItem(id));

  /// Removes the item right away (so a swipe-to-dismiss row leaves the tree
  /// immediately) and offers to undo it.
  Future<void> removeItem(ShoppingItem item) {
    emit(
      state.copyWith(
        items: state.items.where((other) => other.id != item.id).toList(),
      ),
    );
    return _apply(
      _removeItem(item.id),
      success: UiMessage.info(
        'Removed "${item.name}"',
        actionLabel: 'Undo',
        onAction: () => _apply(_restoreItem(item)),
      ),
    );
  }

  Future<void> clearPurchased() => _apply(
    _clearPurchased(),
    success: UiMessage.info('Cleared purchased items'),
  );

  /// Publishes the updated list, or an error message if the action failed.
  Future<void> _apply(
    Future<Result<List<ShoppingItem>>> action, {
    UiMessage? success,
  }) async {
    switch (await action) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: ShoppingStatus.loaded,
            items: data,
            feedback: success,
          ),
        );
      case Failed(:final failure):
        emit(state.copyWith(feedback: UiMessage.error(failure.message)));
    }
  }
}
