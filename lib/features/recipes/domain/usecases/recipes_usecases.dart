import '../../../../core/result/result.dart';
import '../entities/meal_detail.dart';
import '../entities/meal_summary.dart';
import '../repositories/recipes_repository.dart';

class SearchMealsUseCase {
  const SearchMealsUseCase(this._repository);
  final RecipesRepository _repository;

  Future<Result<List<MealSummary>>> call(String query) =>
      _repository.searchMealsByName(query);
}

class FilterMealsUseCase {
  const FilterMealsUseCase(this._repository);
  final RecipesRepository _repository;

  Future<Result<List<MealSummary>>> call({String? category, String? area}) =>
      _repository.filterMeals(category: category, area: area);
}

class GetFilterOptionsUseCase {
  const GetFilterOptionsUseCase(this._repository);
  final RecipesRepository _repository;

  Future<Result<FilterOptions>> call() => _repository.getFilterOptions();
}

class GetMealDetailsUseCase {
  const GetMealDetailsUseCase(this._repository);
  final RecipesRepository _repository;

  Future<Result<MealDetail>> call(String mealId) =>
      _repository.getMealDetails(mealId);
}
