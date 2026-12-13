import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/hive_constants.dart';
import '../errors/app_exception.dart';

class HiveService {
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await Hive.initFlutter();
      await Future.wait([
        Hive.openBox<Map>(HiveConstants.favoritesBox),
        Hive.openBox<Map>(HiveConstants.shoppingBox),
        Hive.openBox<Map>(HiveConstants.mealCacheBox),
        Hive.openBox<dynamic>(HiveConstants.metaCacheBox),
      ]);
      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[HiveService] Initialization error: $e');
      }
      throw const AppException(
        message: 'Unable to initialize local storage for saved recipes and shopping list.',
      );
    }
  }

  Box<Map> get favoritesBox => Hive.box<Map>(HiveConstants.favoritesBox);
  Box<Map> get shoppingBox => Hive.box<Map>(HiveConstants.shoppingBox);
  Box<Map> get mealCacheBox => Hive.box<Map>(HiveConstants.mealCacheBox);
  Box<dynamic> get metaCacheBox =>
      Hive.box<dynamic>(HiveConstants.metaCacheBox);
}
