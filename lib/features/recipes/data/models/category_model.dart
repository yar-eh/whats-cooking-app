import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    super.thumbnailUrl,
    super.description,
  });

  /// Reads both the API response and the locally cached map (same keys).
  factory CategoryModel.fromMap(Map<dynamic, dynamic> map) => CategoryModel(
    id: cleanNullable(map['idCategory']) ?? '',
    name: cleanNullable(map['strCategory']) ?? '',
    thumbnailUrl: cleanNullable(map['strCategoryThumb']),
    description: cleanNullable(map['strCategoryDescription']),
  );

  Map<String, dynamic> toMap() => {
    'idCategory': id,
    'strCategory': name,
    'strCategoryThumb': thumbnailUrl,
    'strCategoryDescription': description,
  };
}
