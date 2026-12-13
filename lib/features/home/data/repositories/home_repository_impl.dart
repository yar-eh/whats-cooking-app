import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../../recipes/domain/repositories/recipes_repository.dart';
import '../../domain/repositories/home_repository.dart';

/// Builds the home screen from the recipes repository (which already handles
/// caching). The sections load in parallel and the feed succeeds as long as at
/// least one of them has data.
class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl(this._recipes);

  final RecipesRepository _recipes;

  @override
  Future<Result<HomeFeed>> getHomeFeed() async {
    final (featured, categories, recommended) = await (
      _recipes.getFeaturedMeal(),
      _recipes.getCategories(),
      _recipes.getRecommendedMeals(),
    ).wait;

    final featuredMeal = switch (featured) {
      Success(:final data) => data,
      Failed() => null,
    };
    final categoryList = switch (categories) {
      Success(:final data) => data,
      Failed() => null,
    };
    final recommendedList = switch (recommended) {
      Success(:final data) => data,
      Failed() => null,
    };

    final hasData =
        featuredMeal != null ||
        (categoryList?.isNotEmpty ?? false) ||
        (recommendedList?.isNotEmpty ?? false);
    if (!hasData) {
      return const Failed(
        Failure(
          message:
              'No internet connection and no cached recipes available yet.',
          isOffline: true,
        ),
      );
    }

    return Success(
      HomeFeed(
        featuredMeal: featuredMeal,
        categories: categoryList ?? const [],
        recommendedMeals: recommendedList ?? const [],
        fromCache: [featured, categories, recommended].any(_isFromCache),
      ),
    );
  }

  static bool _isFromCache(Result<Object?> result) =>
      result is Success<Object?> && result.fromCache;
}
