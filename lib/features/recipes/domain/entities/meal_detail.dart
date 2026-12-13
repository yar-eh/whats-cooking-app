import 'package:equatable/equatable.dart';

import 'ingredient_item.dart';
import 'meal_summary.dart';

class MealDetail extends Equatable {
  final String id;
  final String name;
  final String? category;
  final String? area;
  final String instructions;
  final String? thumbnailUrl;
  final String? youtubeUrl;
  final String? sourceUrl;
  final String? tags;
  final List<IngredientItem> ingredients;

  const MealDetail({
    required this.id,
    required this.name,
    this.category,
    this.area,
    required this.instructions,
    this.thumbnailUrl,
    this.youtubeUrl,
    this.sourceUrl,
    this.tags,
    required this.ingredients,
  });

  MealSummary toSummary() {
    return MealSummary(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      category: category,
      area: area,
    );
  }

  List<String> get instructionSteps {
    final cleaned = instructions
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (cleaned.isEmpty && instructions.trim().isNotEmpty) {
      return [instructions.trim()];
    }
    return cleaned;
  }

  List<String> get tagList {
    if (tags == null || tags!.trim().isEmpty) return const [];
    return tags!
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    area,
    instructions,
    thumbnailUrl,
    youtubeUrl,
    sourceUrl,
    tags,
    ingredients,
  ];
}
