/// Base application error class following OOP principles
/// Simple hierarchy for clear error handling (KISS principle)
class AppError implements Exception {
  final String message;
  final String? code;
  final dynamic data;

  const AppError({
    required this.message,
    this.code,
    this.data,
  });

  @override
  String toString() => 'AppError: $message${code != null ? ' (Code: $code)' : ''}';
}

/// Custom error for quota exceeded situations
class QuotaExceededError extends AppError {
  const QuotaExceededError({
    required super.message,
    required super.code,
    super.data,
  });

  @override
  String toString() => 'QuotaExceededError: $message (Code: $code)';
}

/// Network related errors
class NetworkError extends AppError {
  const NetworkError({
    required super.message,
    super.code,
    super.data,
  });
}

/// Server related errors
class ServerError extends AppError {
  final int statusCode;

  const ServerError({
    required super.message,
    required this.statusCode,
    super.code,
    super.data,
  });

  @override
  String toString() => 'ServerError: $message (Status: $statusCode)${code != null ? ' (Code: $code)' : ''}';
}

/// Validation errors
class ValidationError extends AppError {
  final String field;

  const ValidationError({
    required super.message,
    required this.field,
    super.code,
  });

  @override
  String toString() => 'ValidationError: $message (Field: $field)${code != null ? ' (Code: $code)' : ''}';
}

/// Authentication errors
class AuthenticationError extends AppError {
  const AuthenticationError({
    required super.message,
    super.code,
  });
}

/// Permission related errors
class PermissionError extends AppError {
  final String permission;

  const PermissionError({
    required super.message,
    required this.permission,
    super.code,
  });

  @override
  String toString() => 'PermissionError: $message (Permission: $permission)${code != null ? ' (Code: $code)' : ''}';
}

/// Storage related errors
class StorageError extends AppError {
  final String? path;

  const StorageError({
    required super.message,
    this.path,
    super.code,
  });

  @override
  String toString() => 'StorageError: $message${path != null ? ' (Path: $path)' : ''}${code != null ? ' (Code: $code)' : ''}';
}

/// Platform specific errors
class PlatformError extends AppError {
  final String platform;

  const PlatformError({
    required super.message,
    required this.platform,
    super.code,
    super.data,
  });

  @override
  String toString() => 'PlatformError: $message (Platform: $platform)${code != null ? ' (Code: $code)' : ''}';
}

/// Video processing errors
class VideoError extends AppError {
  final String? videoId;

  const VideoError({
    required super.message,
    this.videoId,
    super.code,
  });

  @override
  String toString() => 'VideoError: $message${videoId != null ? ' (VideoID: $videoId)' : ''}${code != null ? ' (Code: $code)' : ''}';
}

/// Download related errors
class DownloadError extends AppError {
  final String? url;
  final double? progress;

  const DownloadError({
    required super.message,
    this.url,
    super.code,
    this.progress,
  });

  @override
  String toString() => 'DownloadError: $message${url != null ? ' (URL: $url)' : ''}${progress != null ? ' (Progress: ${(progress! * 100).toStringAsFixed(1)}%)' : ''}${code != null ? ' (Code: $code)' : ''}';
}

/// Unknown errors
class UnknownError extends AppError {
  const UnknownError({
    required super.message,
    super.code,
    super.data,
  });
}

/// Error messages following KISS principle - simple and clear
class ErrorMessages {
  ErrorMessages._();

  // Network Errors
  static const String noInternet = 'No internet connection available';
  static const String connectionTimeout = 'Connection timeout. Please try again';
  static const String serverUnavailable = 'Server is currently unavailable';

  // Authentication Errors
  static const String invalidCredentials = 'Invalid email or password';
  static const String userNotFound = 'User account not found';
  static const String emailAlreadyExists = 'Email address already registered';
  static const String sessionExpired = 'Your session has expired. Please login again';

  // Platform Errors
  static const String unsupportedUrl = 'URL not supported or invalid';
  static const String videoNotFound = 'Video not found or may be private';
  static const String platformUnavailable = 'Platform service temporarily unavailable';
  static const String videoTooLarge = 'Video file is too large to download';

  // Download Errors
  static const String downloadFailed = 'Download failed. Please try again';
  static const String insufficientStorage = 'Not enough storage space available';
  static const String downloadCancelled = 'Download was cancelled';

  // Permission Errors
  static const String storagePermissionDenied = 'Storage permission is required to save files';
  static const String networkPermissionDenied = 'Network permission is required';

  // Validation Errors
  static const String invalidEmail = 'Please enter a valid email address';
  static const String invalidUrl = 'Please enter a valid URL';
  static const String fieldRequired = 'This field is required';

  // Trial/Premium Errors
  static const String trialExpired = 'Trial period has expired. Upgrade to premium';
  static const String featureNotAvailable = 'This feature is not available in your plan';
}
