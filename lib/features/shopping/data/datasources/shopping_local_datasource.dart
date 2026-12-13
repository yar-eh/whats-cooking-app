import '../../../../core/storage/hive_service.dart';
import '../models/shopping_item_model.dart';

abstract interface class ShoppingLocalDataSource {
  List<ShoppingItemModel> getItems();
  Future<void> putItem(ShoppingItemModel item);
  Future<void> removeItem(String id);
  Future<void> removeItems(Iterable<String> ids);
}

class ShoppingLocalDataSourceImpl implements ShoppingLocalDataSource {
  ShoppingLocalDataSourceImpl(this._hive);

  final HiveService _hive;

  @override
  List<ShoppingItemModel> getItems() => _hive.shoppingBox.values
      .whereType<Map<dynamic, dynamic>>()
      .map(ShoppingItemModel.fromMap)
      .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
      .toList();

  @override
  Future<void> putItem(ShoppingItemModel item) =>
      _hive.shoppingBox.put(item.id, item.toMap());

  @override
  Future<void> removeItem(String id) => _hive.shoppingBox.delete(id);

  @override
  Future<void> removeItems(Iterable<String> ids) =>
      _hive.shoppingBox.deleteAll(ids);
}
