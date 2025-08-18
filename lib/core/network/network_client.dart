import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../constants/nerushort_config.dart';
import '../errors/app_error.dart';

/// Network client following OOP principles with dependency injection
/// Centralized network configuration following DRY principle
class NetworkClient {
  late final Dio _dio;

  NetworkClient() {
    _dio = Dio(_getBaseOptions());
    _setupInterceptors();
  }

  /// Get base dio options (KISS - simple configuration)
  BaseOptions _getBaseOptions() {
    return BaseOptions(
      connectTimeout: Duration(seconds: AppConstants.connectionTimeoutSeconds),
      receiveTimeout: Duration(seconds: AppConstants.receiveTimeoutSeconds),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': '${AppConstants.appName}/${AppConstants.appVersion}',
      },
    );
  }

  /// Setup interceptors for logging and error handling
  void _setupInterceptors() {
    if (NeruShortConfig.enableNetworkLogging) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          error: true,
          logPrint: (object) {
            if (NeruShortConfig.enableLogging) {
              // Use debugPrint instead of print for production
              debugPrint('[NETWORK] $object');
            }
          },
        ),
      );
    }

    // Error interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          final appError = _handleDioError(error);
          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              error: appError,
              type: error.type,
            ),
          );
        },
      ),
    );
  }

  /// Convert Dio errors to AppErrors (following error handling strategy)
  AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkError(
          message: ErrorMessages.connectionTimeout,
          code: 'TIMEOUT',
        );

      case DioExceptionType.connectionError:
        return const NetworkError(
          message: ErrorMessages.noInternet,
          code: 'CONNECTION_ERROR',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        return ServerError(
          message: _getServerErrorMessage(statusCode),
          statusCode: statusCode,
          code: 'HTTP_$statusCode',
          data: error.response?.data,
        );

      case DioExceptionType.cancel:
        return const NetworkError(
          message: 'Request was cancelled',
          code: 'CANCELLED',
        );

      default:
        return UnknownError(
          message: error.message ?? 'Unknown network error',
          code: 'UNKNOWN',
          data: error,
        );
    }
  }

  /// Get appropriate error message based on status code
  String _getServerErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Authentication failed. Please login again.';
      case 403:
        return 'Access denied. You don\'t have permission.';
      case 404:
        return 'Resource not found.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error. Please try again.';
      case 502:
      case 503:
      case 504:
        return ErrorMessages.serverUnavailable;
      default:
        return 'Server error occurred. Please try again.';
    }
  }

  /// GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (e.error is AppError) {
        throw e.error as AppError;
      }
      rethrow;
    }
  }

  /// POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (e.error is AppError) {
        throw e.error as AppError;
      }
      rethrow;
    }
  }

  /// PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (e.error is AppError) {
        throw e.error as AppError;
      }
      rethrow;
    }
  }

  /// DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (e.error is AppError) {
        throw e.error as AppError;
      }
      rethrow;
    }
  }

  /// Download file with progress tracking
  Future<Response> download(
    String urlPath,
    String savePath, {
    void Function(int, int)? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    bool deleteOnError = true,
    String lengthHeader = Headers.contentLengthHeader,
    Options? options,
  }) async {
    try {
      return await _dio.download(
        urlPath,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        deleteOnError: deleteOnError,
        lengthHeader: lengthHeader,
        options: options,
      );
    } on DioException catch (e) {
      if (e.error is AppError) {
        throw e.error as AppError;
      }
      rethrow;
    }
  }
}

/// Provider for NetworkClient (Riverpod dependency injection)
final networkClientProvider = Provider<NetworkClient>((ref) {
  return NetworkClient();
});
