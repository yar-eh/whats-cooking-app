import 'package:equatable/equatable.dart';

import '../../../../core/presentation/ui_message.dart';
import '../../../recipes/domain/entities/meal_summary.dart';

enum FavoritesStatus { initial, loading, loaded, error }

class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.favorites = const [],
    this.errorMessage,
    this.feedback,
  });

  final FavoritesStatus status;
  final List<MealSummary> favorites;
  final String? errorMessage;

  /// One-shot message for a snackbar (saved / removed / failed).
  final UiMessage? feedback;

  bool isFavorite(String id) => favorites.any((meal) => meal.id == id);

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<MealSummary>? favorites,
    String? errorMessage,
    UiMessage? feedback,
  }) => FavoritesState(
    status: status ?? this.status,
    favorites: favorites ?? this.favorites,
    errorMessage: errorMessage ?? this.errorMessage,
    feedback: feedback ?? this.feedback,
  );

  @override
  List<Object?> get props => [status, favorites, errorMessage, feedback];
}
