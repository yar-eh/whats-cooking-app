import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/meal_summary.dart';
import '../../domain/usecases/recipes_usecases.dart';
import 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit({
    required this._searchMeals,
    required this._filterMeals,
    required this._getFilterOptions,
  }) : super(const ExploreState());

  final SearchMealsUseCase _searchMeals;
  final FilterMealsUseCase _filterMeals;
  final GetFilterOptionsUseCase _getFilterOptions;

  Timer? _debounce;

  /// Identifies the latest request. A response that arrives after a newer
  /// request was started is ignored, so slow answers can never overwrite
  /// newer results.
  int _requestId = 0;

  /// Loads the filter options and the default (unfiltered) list.
  Future<void> loadInitialExplore() async {
    final requestId = _begin(
      filterMode: ExploreFilterMode.search,
      searchQuery: '',
      category: null,
      area: null,
    );

    final (options, meals) = await (_getFilterOptions(), _searchMeals('')).wait;
    if (requestId != _requestId || isClosed) return;

    final (optionsData, optionsFromCache) = switch (options) {
      Success(:final data, :final fromCache) => (data, fromCache),
      Failed() => (null, false),
    };
    emit(
      state.copyWith(
        categories: optionsData?.categories,
        areas: optionsData?.areas,
      ),
    );
    _finish(
      meals,
      errorFallback: 'Unable to load recipes.',
      extraFromCache: optionsFromCache,
    );
  }

  /// Called on every keystroke; searches once typing pauses.
  void onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(
      AppConstants.searchDebounceDuration,
      () => searchMeals(query),
    );
  }

  Future<void> searchMeals(String query) async {
    _debounce?.cancel();
    final trimmed = query.trim();
    final requestId = _begin(
      filterMode: ExploreFilterMode.search,
      searchQuery: trimmed,
      category: null,
      area: null,
    );
    final result = await _searchMeals(trimmed);
    if (requestId != _requestId || isClosed) return;
    _finish(result, errorFallback: 'Search failed. Please try again.');
  }

  Future<void> selectCategory(String category) async {
    _debounce?.cancel();
    final requestId = _begin(
      filterMode: ExploreFilterMode.category,
      searchQuery: '',
      category: category,
      area: null,
    );
    final result = await _filterMeals(category: category);
    if (requestId != _requestId || isClosed) return;
    _finish(result, errorFallback: 'Could not filter by category.');
  }

  Future<void> selectArea(String area) async {
    _debounce?.cancel();
    final requestId = _begin(
      filterMode: ExploreFilterMode.area,
      searchQuery: '',
      category: null,
      area: area,
    );
    final result = await _filterMeals(area: area);
    if (requestId != _requestId || isClosed) return;
    _finish(result, errorFallback: 'Could not filter by cuisine.');
  }

  /// Reloads whatever is currently shown (pull to refresh / retry).
  Future<void> refreshCurrent() {
    switch (state.filterMode) {
      case ExploreFilterMode.category:
        final category = state.selectedCategory;
        if (category != null) return selectCategory(category);
      case ExploreFilterMode.area:
        final area = state.selectedArea;
        if (area != null) return selectArea(area);
      case ExploreFilterMode.search:
        return searchMeals(state.searchQuery);
    }
    return loadInitialExplore();
  }

  /// Starts a new request: shows the loading state with the chosen filter.
  int _begin({
    required ExploreFilterMode filterMode,
    required String searchQuery,
    required String? category,
    required String? area,
  }) {
    emit(
      state.copyWith(
        status: ExploreStatus.loading,
        filterMode: filterMode,
        searchQuery: searchQuery,
        selectedCategory: () => category,
        selectedArea: () => area,
      ),
    );
    return ++_requestId;
  }

  void _finish(
    Result<List<MealSummary>> result, {
    required String errorFallback,
    bool extraFromCache = false,
  }) {
    switch (result) {
      case Success(:final data, :final fromCache):
        emit(
          state.copyWith(
            status: data.isEmpty ? ExploreStatus.empty : ExploreStatus.loaded,
            meals: data,
            isFromCache: fromCache || extraFromCache,
          ),
        );
      case Failed(:final failure):
        emit(
          state.copyWith(
            status: ExploreStatus.error,
            errorMessage: failure.message.isEmpty
                ? errorFallback
                : failure.message,
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
