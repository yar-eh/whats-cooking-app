import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/category_model.dart';
import '../models/meal_detail_model.dart';
import '../models/meal_summary_model.dart';

abstract interface class RecipesRemoteDataSource {
  Future<List<MealSummaryModel>> searchMealsByName(String query);
  Future<MealDetailModel> getMealDetailsById(String id);
  Future<List<MealSummaryModel>> filterByCategory(String category);
  Future<List<MealSummaryModel>> filterByArea(String area);
  Future<List<CategoryModel>> getCategories();
  Future<List<String>> getAreas();
  Future<MealDetailModel> getRandomMeal();
}

class RecipesRemoteDataSourceImpl implements RecipesRemoteDataSource {
  RecipesRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<MealSummaryModel>> searchMealsByName(String query) async {
    final json = await _client.getJson(
      ApiConstants.searchMealsEndpoint,
      queryParameters: {'s': query.trim()},
    );
    return _maps(json['meals'])
        .map(MealSummaryModel.fromMap)
        .where((meal) => meal.id.isNotEmpty)
        .toList();
  }

  @override
  Future<MealDetailModel> getMealDetailsById(String id) async {
    final json = await _client.getJson(
      ApiConstants.lookupMealEndpoint,
      queryParameters: {'i': id.trim()},
    );
    return _firstMeal(json, 'Recipe details could not be found.');
  }

  @override
  Future<List<MealSummaryModel>> filterByCategory(String category) async {
    final clean = category.trim();
    final json = await _client.getJson(
      ApiConstants.filterMealsEndpoint,
      queryParameters: {'c': clean},
    );
    return _maps(json['meals'])
        .map((map) => MealSummaryModel.fromMap(map, fallbackCategory: clean))
        .where((meal) => meal.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<MealSummaryModel>> filterByArea(String area) async {
    final clean = area.trim();
    final json = await _client.getJson(
      ApiConstants.filterMealsEndpoint,
      queryParameters: {'a': clean},
    );
    return _maps(json['meals'])
        .map((map) => MealSummaryModel.fromMap(map, fallbackArea: clean))
        .where((meal) => meal.id.isNotEmpty)
        .toList();
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final json = await _client.getJson(ApiConstants.categoriesEndpoint);
    return _maps(json['categories'])
        .map(CategoryModel.fromMap)
        .where((category) => category.name.isNotEmpty)
        .toList();
  }

  @override
  Future<List<String>> getAreas() async {
    final json = await _client.getJson(
      ApiConstants.listEndpoint,
      queryParameters: {'a': 'list'},
    );
    final areas = <String>[
      for (final item in _maps(json['meals']))
        if ((item['strArea']?.toString().trim() ?? '').isNotEmpty &&
            item['strArea'].toString().trim().toLowerCase() != 'unknown')
          item['strArea'].toString().trim(),
    ]..sort();
    return areas;
  }

  @override
  Future<MealDetailModel> getRandomMeal() async {
    final json = await _client.getJson(ApiConstants.randomMealEndpoint);
    return _firstMeal(json, 'Unable to load a featured meal right now.');
  }

  /// The API returns `null` (not an empty list) when nothing matches.
  List<Map<dynamic, dynamic>> _maps(Object? raw) =>
      raw is List ? raw.whereType<Map<dynamic, dynamic>>().toList() : const [];

  MealDetailModel _firstMeal(Map<String, dynamic> json, String notFound) {
    final meals = _maps(json['meals']);
    if (meals.isEmpty) throw AppException(message: notFound);
    return MealDetailModel.fromApi(Map<String, dynamic>.from(meals.first));
  }
}
