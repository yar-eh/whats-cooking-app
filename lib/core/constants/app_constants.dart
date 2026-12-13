abstract final class AppConstants {
  static const appName = "What's Cooking?";
  static const tagline = 'Fresh ideas, warm kitchens, real recipes.';
  static const searchDebounceDuration = Duration(milliseconds: 450);

  /// Categories that are never shown (lower-case names as returned by the
  /// API). Add a name here to hide that category and the recipes in it.
  static const hiddenCategories = <String>{'pork'};

  /// Search term used to fill the "Recommended" section on the home screen.
  static const recommendedSeedQuery = 'Chicken';
  static const recommendedMealsCount = 8;
}
