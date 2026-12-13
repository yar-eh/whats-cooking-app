import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/usecases/get_home_feed_usecase.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getHomeFeed) : super(const HomeState());

  final GetHomeFeedUseCase _getHomeFeed;

  /// Loads (or reloads) the feed. Content already on screen stays visible
  /// while refreshing.
  Future<void> loadHomeFeed() async {
    emit(state.copyWith(status: HomeStatus.loading));
    switch (await _getHomeFeed()) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: HomeStatus.loaded,
            featuredMeal: data.featuredMeal,
            categories: data.categories,
            recommendedMeals: data.recommendedMeals,
            isFromCache: data.fromCache,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: HomeStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }
}
