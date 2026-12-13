import 'package:equatable/equatable.dart';

class ShoppingItem extends Equatable {
  final String id;
  final String name;
  final String? measure;
  final String? sourceRecipe;
  final bool isPurchased;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.measure,
    this.sourceRecipe,
    this.isPurchased = false,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? measure,
    String? sourceRecipe,
    bool? isPurchased,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      measure: measure ?? this.measure,
      sourceRecipe: sourceRecipe ?? this.sourceRecipe,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }

  @override
  List<Object?> get props => [id, name, measure, sourceRecipe, isPurchased];
}
