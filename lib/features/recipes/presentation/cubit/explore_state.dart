import 'package:equatable/equatable.dart';

import '../../domain/entities/category_entity.dart';
import '../../domain/entities/meal_summary.dart';

enum ExploreStatus { initial, loading, loaded, empty, error }

/// The API can apply only one filter at a time.
enum ExploreFilterMode { search, category, area }

class ExploreState extends Equatable {
  const ExploreState({
    this.status = ExploreStatus.initial,
    this.filterMode = ExploreFilterMode.search,
    this.searchQuery = '',
    this.selectedCategory,
    this.selectedArea,
    this.categories = const [],
    this.areas = const [],
    this.meals = const [],
    this.errorMessage,
    this.isFromCache = false,
  });

  final ExploreStatus status;
  final ExploreFilterMode filterMode;
  final String searchQuery;
  final String? selectedCategory;
  final String? selectedArea;
  final List<CategoryEntity> categories;
  final List<String> areas;
  final List<MealSummary> meals;
  final String? errorMessage;
  final bool isFromCache;

  ExploreState copyWith({
    ExploreStatus? status,
    ExploreFilterMode? filterMode,
    String? searchQuery,
    String? Function()? selectedCategory,
    String? Function()? selectedArea,
    List<CategoryEntity>? categories,
    List<String>? areas,
    List<MealSummary>? meals,
    String? errorMessage,
    bool? isFromCache,
  }) => ExploreState(
    status: status ?? this.status,
    filterMode: filterMode ?? this.filterMode,
    searchQuery: searchQuery ?? this.searchQuery,
    selectedCategory: selectedCategory != null
        ? selectedCategory()
        : this.selectedCategory,
    selectedArea: selectedArea != null ? selectedArea() : this.selectedArea,
    categories: categories ?? this.categories,
    areas: areas ?? this.areas,
    meals: meals ?? this.meals,
    errorMessage: errorMessage ?? this.errorMessage,
    isFromCache: isFromCache ?? this.isFromCache,
  );

  @override
  List<Object?> get props => [
    status,
    filterMode,
    searchQuery,
    selectedCategory,
    selectedArea,
    categories,
    areas,
    meals,
    errorMessage,
    isFromCache,
  ];
}
