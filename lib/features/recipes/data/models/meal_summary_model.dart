import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/meal_summary.dart';

class MealSummaryModel extends MealSummary {
  const MealSummaryModel({
    required super.id,
    required super.name,
    super.thumbnailUrl,
    super.category,
    super.area,
  });

  /// [fallbackCategory] / [fallbackArea] fill fields that the `filter.php`
  /// endpoint does not return.
  factory MealSummaryModel.fromMap(
    Map<dynamic, dynamic> map, {
    String? fallbackCategory,
    String? fallbackArea,
  }) => MealSummaryModel(
    id: cleanNullable(map['idMeal']) ?? '',
    name: cleanNullable(map['strMeal']) ?? 'Untitled Recipe',
    thumbnailUrl: cleanNullable(map['strMealThumb']),
    category: cleanNullable(map['strCategory']) ?? fallbackCategory,
    area: cleanNullable(map['strArea']) ?? fallbackArea,
  );

  factory MealSummaryModel.fromEntity(MealSummary meal) => MealSummaryModel(
    id: meal.id,
    name: meal.name,
    thumbnailUrl: meal.thumbnailUrl,
    category: meal.category,
    area: meal.area,
  );

  Map<String, dynamic> toMap() => {
    'idMeal': id,
    'strMeal': name,
    'strMealThumb': thumbnailUrl,
    'strCategory': category,
    'strArea': area,
  };
}
