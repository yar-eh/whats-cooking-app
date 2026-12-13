import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/usecases/recipes_usecases.dart';
import 'recipe_details_state.dart';

class RecipeDetailsCubit extends Cubit<RecipeDetailsState> {
  RecipeDetailsCubit(this._getMealDetails) : super(const RecipeDetailsState());

  final GetMealDetailsUseCase _getMealDetails;

  Future<void> loadMealDetails(String mealId) async {
    emit(state.copyWith(status: RecipeDetailsStatus.loading));
    switch (await _getMealDetails(mealId)) {
      case Success(:final data, :final fromCache):
        emit(
          state.copyWith(
            status: RecipeDetailsStatus.loaded,
            meal: data,
            isFromCache: fromCache,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: RecipeDetailsStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }
}
