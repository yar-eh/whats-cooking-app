import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/shopping_item.dart';

class ShoppingItemModel extends ShoppingItem {
  const ShoppingItemModel({
    required super.id,
    required super.name,
    super.measure,
    super.sourceRecipe,
    super.isPurchased = false,
  });

  factory ShoppingItemModel.fromEntity(ShoppingItem item) => ShoppingItemModel(
    id: item.id,
    name: item.name,
    measure: item.measure,
    sourceRecipe: item.sourceRecipe,
    isPurchased: item.isPurchased,
  );

  factory ShoppingItemModel.fromMap(Map<dynamic, dynamic> map) =>
      ShoppingItemModel(
        id: cleanNullable(map['id']) ?? '',
        name: cleanNullable(map['name']) ?? '',
        measure: cleanNullable(map['measure']),
        sourceRecipe: cleanNullable(map['sourceRecipe']),
        isPurchased: map['isPurchased'] == true,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'measure': measure,
    'sourceRecipe': sourceRecipe,
    'isPurchased': isPurchased,
  };
}
