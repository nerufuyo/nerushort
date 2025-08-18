import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../utils/log_service.dart';

/// Production configuration service for environment management
/// Handles different configurations for development, staging, and production
class ProductionConfigService {
  static final ProductionConfigService _instance =
      ProductionConfigService._internal();
  factory ProductionConfigService() => _instance;
  ProductionConfigService._internal();

  late AppEnvironment _currentEnvironment;
  late Map<String, String> _config;

  /// Initialize configuration based on build mode and environment
  Future<void> initialize() async {
    // Determine environment
    if (kDebugMode) {
      _currentEnvironment = AppEnvironment.development;
    } else if (kProfileMode) {
      _currentEnvironment = AppEnvironment.staging;
    } else {
      _currentEnvironment = AppEnvironment.production;
    }

    // Load environment-specific configuration
    await _loadConfiguration();

    LogService.info(
      'Production config initialized for: ${_currentEnvironment.name}',
      tag: 'ProductionConfig',
    );
  }

  /// Load configuration from environment files
  Future<void> _loadConfiguration() async {
    try {
      // Load base configuration
      await dotenv.load(fileName: '.env');

      // Load environment-specific overrides
      String envFile;
      switch (_currentEnvironment) {
        case AppEnvironment.development:
          envFile = '.env.development';
          break;
        case AppEnvironment.staging:
          envFile = '.env.staging';
          break;
        case AppEnvironment.production:
          envFile = '.env.production';
          break;
      }

      try {
        await dotenv.load(fileName: envFile);
      } catch (e) {
        LogService.warning(
          'Could not load $envFile, using default .env',
          tag: 'ProductionConfig',
        );
      }

      _config = Map.from(dotenv.env);

      // Apply environment-specific defaults
      _applyEnvironmentDefaults();
    } catch (e) {
      LogService.error(
        'Error loading configuration',
        tag: 'ProductionConfig',
        error: e,
      );
      _config = _getDefaultConfiguration();
    }
  }

  /// Apply environment-specific default values
  void _applyEnvironmentDefaults() {
    switch (_currentEnvironment) {
      case AppEnvironment.development:
        _config['ANALYTICS_ENABLED'] ??= 'false';
        _config['CRASH_REPORTING_ENABLED'] ??= 'false';
        _config['ADS_ENABLED'] ??= 'false';
        _config['LOG_LEVEL'] ??= 'debug';
        break;

      case AppEnvironment.staging:
        _config['ANALYTICS_ENABLED'] ??= 'true';
        _config['CRASH_REPORTING_ENABLED'] ??= 'true';
        _config['ADS_ENABLED'] ??= 'false';
        _config['LOG_LEVEL'] ??= 'info';
        break;

      case AppEnvironment.production:
        _config['ANALYTICS_ENABLED'] ??= 'true';
        _config['CRASH_REPORTING_ENABLED'] ??= 'true';
        _config['ADS_ENABLED'] ??= 'true';
        _config['LOG_LEVEL'] ??= 'error';
        break;
    }
  }

  /// Get default configuration for fallback
  Map<String, String> _getDefaultConfiguration() {
    return {
      'APP_NAME': 'NeruShort',
      'APP_VERSION': '1.0.0',
      'BUNDLE_ID': 'com.nerustudio.nerushort',
      'SUPABASE_URL': 'https://your-project.supabase.co',
      'SUPABASE_ANON_KEY': 'your-anon-key-here',
      'ANALYTICS_ENABLED': _currentEnvironment == AppEnvironment.production
          ? 'true'
          : 'false',
      'CRASH_REPORTING_ENABLED':
          _currentEnvironment == AppEnvironment.production ? 'true' : 'false',
      'ADS_ENABLED': _currentEnvironment == AppEnvironment.production
          ? 'true'
          : 'false',
      'LOG_LEVEL': _currentEnvironment == AppEnvironment.development
          ? 'debug'
          : 'error',
      'MAX_DOWNLOAD_CONCURRENT': '3',
      'MAX_STORAGE_SIZE_MB': '5000',
      'CACHE_SIZE_MB': '500',
      'API_TIMEOUT_SECONDS': '30',
      'RETRY_ATTEMPTS': '3',
    };
  }

  // Configuration getters
  AppEnvironment get currentEnvironment => _currentEnvironment;
  bool get isProduction => _currentEnvironment == AppEnvironment.production;
  bool get isDevelopment => _currentEnvironment == AppEnvironment.development;
  bool get isStaging => _currentEnvironment == AppEnvironment.staging;

  // App configuration
  String get appName => _config['APP_NAME'] ?? 'NeruShort';
  String get appVersion => _config['APP_VERSION'] ?? '1.0.0';
  String get bundleId => _config['BUNDLE_ID'] ?? 'com.nerustudio.nerushort';
  String get buildNumber => _config['BUILD_NUMBER'] ?? '1';

  // Supabase configuration
  String get supabaseUrl => _config['SUPABASE_URL'] ?? '';
  String get supabaseAnonKey => _config['SUPABASE_ANON_KEY'] ?? '';
  String get supabaseServiceKey => _config['SUPABASE_SERVICE_KEY'] ?? '';

  // Firebase configuration
  String get firebaseProjectId => _config['FIREBASE_PROJECT_ID'] ?? '';
  String get firebaseApiKey => _config['FIREBASE_API_KEY'] ?? '';
  String get firebaseAppId => _config['FIREBASE_APP_ID'] ?? '';

  // Feature flags
  bool get analyticsEnabled =>
      _getBoolValue('ANALYTICS_ENABLED', defaultValue: isProduction);
  bool get crashReportingEnabled =>
      _getBoolValue('CRASH_REPORTING_ENABLED', defaultValue: isProduction);
  bool get adsEnabled =>
      _getBoolValue('ADS_ENABLED', defaultValue: isProduction);
  bool get performanceMonitoringEnabled => _getBoolValue(
    'PERFORMANCE_MONITORING_ENABLED',
    defaultValue: !isDevelopment,
  );

  // AdMob configuration
  String get adMobAppId => _config['ADMOB_APP_ID'] ?? '';
  String get adMobBannerAdUnitId => _config['ADMOB_BANNER_AD_UNIT_ID'] ?? '';
  String get adMobInterstitialAdUnitId =>
      _config['ADMOB_INTERSTITIAL_AD_UNIT_ID'] ?? '';
  String get adMobRewardedAdUnitId =>
      _config['ADMOB_REWARDED_AD_UNIT_ID'] ?? '';

  // App configuration
  int get maxConcurrentDownloads =>
      _getIntValue('MAX_DOWNLOAD_CONCURRENT', defaultValue: 3);
  int get maxStorageSizeMB =>
      _getIntValue('MAX_STORAGE_SIZE_MB', defaultValue: 5000);
  int get cacheSizeMB => _getIntValue('CACHE_SIZE_MB', defaultValue: 500);
  int get apiTimeoutSeconds =>
      _getIntValue('API_TIMEOUT_SECONDS', defaultValue: 30);
  int get retryAttempts => _getIntValue('RETRY_ATTEMPTS', defaultValue: 3);

  // Logging configuration
  String get logLevel => _config['LOG_LEVEL'] ?? 'error';
  bool get debugLoggingEnabled => logLevel == 'debug' || isDevelopment;

  // Premium configuration
  int get freeDownloadLimit =>
      _getIntValue('FREE_DOWNLOAD_LIMIT', defaultValue: 10);
  int get freeEditLimit => _getIntValue('FREE_EDIT_LIMIT', defaultValue: 5);
  String get subscriptionProductId =>
      _config['SUBSCRIPTION_PRODUCT_ID'] ?? 'premium_monthly';

  // API endpoints
  String get youtubeApiEndpoint => _config['YOUTUBE_API_ENDPOINT'] ?? '';
  String get tiktokApiEndpoint => _config['TIKTOK_API_ENDPOINT'] ?? '';
  String get instagramApiEndpoint => _config['INSTAGRAM_API_ENDPOINT'] ?? '';

  // Security configuration
  String get encryptionKey => _config['ENCRYPTION_KEY'] ?? '';
  bool get certificatePinningEnabled =>
      _getBoolValue('CERTIFICATE_PINNING_ENABLED', defaultValue: isProduction);
  bool get obfuscationEnabled =>
      _getBoolValue('OBFUSCATION_ENABLED', defaultValue: isProduction);

  // Helper methods
  bool _getBoolValue(String key, {required bool defaultValue}) {
    final value = _config[key]?.toLowerCase();
    if (value == null) return defaultValue;
    return value == 'true' || value == '1' || value == 'yes';
  }

  int _getIntValue(String key, {required int defaultValue}) {
    final value = _config[key];
    if (value == null) return defaultValue;
    return int.tryParse(value) ?? defaultValue;
  }

  /// Get raw configuration value
  String? getValue(String key) => _config[key];

  /// Check if a feature is enabled
  bool isFeatureEnabled(String featureName) {
    return _getBoolValue(
      'FEATURE_${featureName.toUpperCase()}_ENABLED',
      defaultValue: false,
    );
  }

  /// Get all configuration for debugging (excluding sensitive data)
  Map<String, String> getDebugConfiguration() {
    final debugConfig = Map<String, String>.from(_config);

    // Remove sensitive keys
    final sensitiveKeys = [
      'SUPABASE_SERVICE_KEY',
      'FIREBASE_API_KEY',
      'ENCRYPTION_KEY',
      'ADMOB_APP_ID',
    ];

    for (final key in sensitiveKeys) {
      if (debugConfig.containsKey(key)) {
        debugConfig[key] = '***HIDDEN***';
      }
    }

    return debugConfig;
  }

  /// Update configuration at runtime (for testing)
  void setConfigValue(String key, String value) {
    _config[key] = value;
  }

  /// Validate required configuration
  List<String> validateConfiguration() {
    final errors = <String>[];

    // Required fields for all environments
    final requiredFields = ['APP_NAME', 'APP_VERSION', 'BUNDLE_ID'];

    // Required fields for production
    if (isProduction) {
      requiredFields.addAll([
        'SUPABASE_URL',
        'SUPABASE_ANON_KEY',
        'FIREBASE_PROJECT_ID',
        'FIREBASE_API_KEY',
        'FIREBASE_APP_ID',
      ]);
    }

    for (final field in requiredFields) {
      if (_config[field] == null || _config[field]!.isEmpty) {
        errors.add('Missing required configuration: $field');
      }
    }

    // Validate URLs
    final urlFields = ['SUPABASE_URL'];
    for (final field in urlFields) {
      final url = _config[field];
      if (url != null && url.isNotEmpty && !Uri.tryParse(url)!.isAbsolute) {
        errors.add('Invalid URL format for $field: $url');
      }
    }

    return errors;
  }

  /// Export configuration for CI/CD
  Map<String, String> exportForBuild() {
    return {
      'ENVIRONMENT': _currentEnvironment.name,
      'APP_NAME': appName,
      'APP_VERSION': appVersion,
      'BUNDLE_ID': bundleId,
      'BUILD_NUMBER': buildNumber,
      'ANALYTICS_ENABLED': analyticsEnabled.toString(),
      'CRASH_REPORTING_ENABLED': crashReportingEnabled.toString(),
      'ADS_ENABLED': adsEnabled.toString(),
    };
  }
}

/// Application environment enumeration
enum AppEnvironment { development, staging, production }

/// Extension for AppEnvironment
extension AppEnvironmentExtension on AppEnvironment {
  String get name {
    switch (this) {
      case AppEnvironment.development:
        return 'development';
      case AppEnvironment.staging:
        return 'staging';
      case AppEnvironment.production:
        return 'production';
    }
  }

  bool get isProduction => this == AppEnvironment.production;
  bool get isDevelopment => this == AppEnvironment.development;
  bool get isStaging => this == AppEnvironment.staging;
}

/// Configuration constants for different environments
class ConfigurationConstants {
  // Development environment
  static const Map<String, String> development = {
    'ANALYTICS_ENABLED': 'false',
    'CRASH_REPORTING_ENABLED': 'false',
    'ADS_ENABLED': 'false',
    'LOG_LEVEL': 'debug',
    'PERFORMANCE_MONITORING_ENABLED': 'true',
  };

  // Staging environment
  static const Map<String, String> staging = {
    'ANALYTICS_ENABLED': 'true',
    'CRASH_REPORTING_ENABLED': 'true',
    'ADS_ENABLED': 'false',
    'LOG_LEVEL': 'info',
    'PERFORMANCE_MONITORING_ENABLED': 'true',
  };

  // Production environment
  static const Map<String, String> production = {
    'ANALYTICS_ENABLED': 'true',
    'CRASH_REPORTING_ENABLED': 'true',
    'ADS_ENABLED': 'true',
    'LOG_LEVEL': 'error',
    'PERFORMANCE_MONITORING_ENABLED': 'true',
  };
}
