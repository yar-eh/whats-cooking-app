import 'package:equatable/equatable.dart';

import '../../domain/entities/meal_detail.dart';

enum RecipeDetailsStatus { initial, loading, loaded, error }

class RecipeDetailsState extends Equatable {
  const RecipeDetailsState({
    this.status = RecipeDetailsStatus.initial,
    this.meal,
    this.errorMessage,
    this.isFromCache = false,
  });

  final RecipeDetailsStatus status;
  final MealDetail? meal;
  final String? errorMessage;
  final bool isFromCache;

  RecipeDetailsState copyWith({
    RecipeDetailsStatus? status,
    MealDetail? meal,
    String? errorMessage,
    bool? isFromCache,
  }) => RecipeDetailsState(
    status: status ?? this.status,
    meal: meal ?? this.meal,
    errorMessage: errorMessage ?? this.errorMessage,
    isFromCache: isFromCache ?? this.isFromCache,
  );

  @override
  List<Object?> get props => [status, meal, errorMessage, isFromCache];
}
