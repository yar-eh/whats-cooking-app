import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/ingredient_item.dart';

abstract final class IngredientParser {
  static const _maxIngredients = 20;

  /// TheMealDB stores ingredients as `strIngredient1..20` / `strMeasure1..20`.
  static List<IngredientItem> extractFromMealJson(Map<String, dynamic> json) {
    final items = <IngredientItem>[];
    for (var i = 1; i <= _maxIngredients; i++) {
      final name = cleanNullable(json['strIngredient$i']);
      if (name == null) continue;
      items.add(
        IngredientItem(
          name: _capitalizeWords(name),
          measure: cleanNullable(json['strMeasure$i']) ?? '',
        ),
      );
    }
    return items;
  }

  static String _capitalizeWords(String text) => text
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}
