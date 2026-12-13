import 'package:equatable/equatable.dart';

import '../../../recipes/domain/entities/category_entity.dart';
import '../../../recipes/domain/entities/meal_detail.dart';
import '../../../recipes/domain/entities/meal_summary.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.featuredMeal,
    this.categories = const [],
    this.recommendedMeals = const [],
    this.errorMessage,
    this.isFromCache = false,
  });

  final HomeStatus status;
  final MealDetail? featuredMeal;
  final List<CategoryEntity> categories;
  final List<MealSummary> recommendedMeals;
  final String? errorMessage;
  final bool isFromCache;

  /// Nothing to show yet, so the page shows a full-screen loader or error.
  bool get hasContent =>
      featuredMeal != null ||
      categories.isNotEmpty ||
      recommendedMeals.isNotEmpty;

  HomeState copyWith({
    HomeStatus? status,
    MealDetail? featuredMeal,
    List<CategoryEntity>? categories,
    List<MealSummary>? recommendedMeals,
    String? errorMessage,
    bool? isFromCache,
  }) => HomeState(
    status: status ?? this.status,
    featuredMeal: featuredMeal ?? this.featuredMeal,
    categories: categories ?? this.categories,
    recommendedMeals: recommendedMeals ?? this.recommendedMeals,
    errorMessage: errorMessage ?? this.errorMessage,
    isFromCache: isFromCache ?? this.isFromCache,
  );

  @override
  List<Object?> get props => [
    status,
    featuredMeal,
    categories,
    recommendedMeals,
    errorMessage,
    isFromCache,
  ];
}
