import 'package:equatable/equatable.dart';

class IngredientItem extends Equatable {
  final String name;
  final String measure;

  const IngredientItem({required this.name, required this.measure});

  String get formattedLabel {
    if (measure.isEmpty) return name;
    return '$measure $name'.trim();
  }

  @override
  List<Object?> get props => [name, measure];
}
