class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const String searchMealsEndpoint = '/search.php';
  static const String lookupMealEndpoint = '/lookup.php';
  static const String filterMealsEndpoint = '/filter.php';
  static const String categoriesEndpoint = '/categories.php';
  static const String listEndpoint = '/list.php';
  static const String randomMealEndpoint = '/random.php';

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 12);
}
