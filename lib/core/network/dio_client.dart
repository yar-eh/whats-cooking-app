import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

class DioClient {
  late final Dio _dio;

  DioClient({Dio? dio}) {
    _dio =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: ApiConstants.connectTimeout,
            receiveTimeout: ApiConstants.receiveTimeout,
            sendTimeout: ApiConstants.sendTimeout,
            headers: const {'Accept': 'application/json'},
          ),
        );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          logPrint: (obj) => debugPrint('[Dio] $obj'),
        ),
      );
    }
  }

  Dio get client => _dio;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );

      final data = response.data;
      if (data == null) {
        return <String, dynamic>{};
      }

      if (data is Map<String, dynamic>) {
        return data;
      }

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      throw const AppException(
        message: 'Unexpected response format from recipe server.',
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException(
        message: 'Something went wrong while loading recipes.',
      );
    }
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const AppException(
          message: 'The connection timed out. Please check your signal and try again.',
          isOffline: true,
        );
      case DioExceptionType.connectionError:
        return const AppException(
          message: 'No internet connection. Showing saved data if available.',
          isOffline: true,
        );
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        return AppException(
          message: code != null
              ? 'Recipe service returned an error (HTTP $code).'
              : 'Recipe service returned an unexpected response.',
          statusCode: code,
        );
      case DioExceptionType.cancel:
        return const AppException(message: 'Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const AppException(
          message:
              'A secure connection to the recipe service could not be made.',
        );
      // `unknown` and any timeout type added by newer Dio versions.
      default:
        // Usually a lost connection (the platform socket error is not exposed
        // on every platform), so treat it as offline and fall back to cache.
        return const AppException(
          message: 'Unable to reach the recipe service right now.',
          isOffline: true,
        );
    }
  }
}
