import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/presentation/ui_message.dart';
import '../../../../core/result/result.dart';
import '../../../recipes/domain/entities/meal_summary.dart';
import '../../domain/usecases/favorites_usecases.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({required this._getFavorites, required this._toggleFavorite})
    : super(const FavoritesState());

  final GetFavoritesUseCase _getFavorites;
  final ToggleFavoriteUseCase _toggleFavorite;

  Future<void> loadFavorites() async {
    emit(state.copyWith(status: FavoritesStatus.loading));
    switch (await _getFavorites()) {
      case Success(:final data):
        emit(state.copyWith(status: FavoritesStatus.loaded, favorites: data));
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: FavoritesStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }

  Future<void> toggleFavorite(MealSummary meal) async {
    final wasFavorite = state.isFavorite(meal.id);
    switch (await _toggleFavorite(meal)) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: FavoritesStatus.loaded,
            favorites: data,
            feedback: wasFavorite
                ? UiMessage.info('Removed from Favorites')
                : UiMessage.success('Saved to Favorites'),
          ),
        );
      case Failed(:final failure):
        emit(state.copyWith(feedback: UiMessage.error(failure.message)));
    }
  }
}
