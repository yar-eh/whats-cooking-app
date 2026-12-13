import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/ingredient_item.dart';
import '../../domain/entities/meal_detail.dart';
import '../utils/ingredient_parser.dart';

class MealDetailModel extends MealDetail {
  const MealDetailModel({
    required super.id,
    required super.name,
    super.category,
    super.area,
    required super.instructions,
    super.thumbnailUrl,
    super.youtubeUrl,
    super.sourceUrl,
    super.tags,
    required super.ingredients,
  });

  /// Parses an API response, where ingredients are spread over
  /// `strIngredient1..20` keys.
  factory MealDetailModel.fromApi(Map<String, dynamic> json) {
    final instructions = cleanNullable(json['strInstructions']);
    return MealDetailModel(
      id: cleanNullable(json['idMeal']) ?? '',
      name: cleanNullable(json['strMeal']) ?? 'Untitled Recipe',
      category: cleanNullable(json['strCategory']),
      area: cleanNullable(json['strArea']),
      instructions:
          instructions ??
          'Cooking instructions were not provided for this recipe.',
      thumbnailUrl: cleanNullable(json['strMealThumb']),
      youtubeUrl: cleanNullable(json['strYoutube']),
      sourceUrl: cleanNullable(json['strSource']),
      tags: cleanNullable(json['strTags']),
      ingredients: IngredientParser.extractFromMealJson(json),
    );
  }

  /// Parses the map written by [toMap] to local storage.
  factory MealDetailModel.fromMap(Map<dynamic, dynamic> map) {
    final stored = map['ingredients'];
    final ingredients = <IngredientItem>[
      if (stored is List)
        for (final entry in stored.whereType<Map>())
          if (cleanNullable(entry['name']) != null)
            IngredientItem(
              name: cleanNullable(entry['name'])!,
              measure: cleanNullable(entry['measure']) ?? '',
            ),
    ];

    return MealDetailModel(
      id: cleanNullable(map['idMeal']) ?? '',
      name: cleanNullable(map['strMeal']) ?? 'Untitled Recipe',
      category: cleanNullable(map['strCategory']),
      area: cleanNullable(map['strArea']),
      instructions: cleanNullable(map['strInstructions']) ?? '',
      thumbnailUrl: cleanNullable(map['strMealThumb']),
      youtubeUrl: cleanNullable(map['strYoutube']),
      sourceUrl: cleanNullable(map['strSource']),
      tags: cleanNullable(map['strTags']),
      ingredients: ingredients,
    );
  }

  Map<String, dynamic> toMap() => {
    'idMeal': id,
    'strMeal': name,
    'strCategory': category,
    'strArea': area,
    'strInstructions': instructions,
    'strMealThumb': thumbnailUrl,
    'strYoutube': youtubeUrl,
    'strSource': sourceUrl,
    'strTags': tags,
    'ingredients': [
      for (final item in ingredients)
        {'name': item.name, 'measure': item.measure},
    ],
  };
}
