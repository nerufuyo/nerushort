import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration service for NeruShort app
/// Manages all environment variables and app configuration
/// Following KISS principle - simple centralized config management
class EnvironmentConfig {
  EnvironmentConfig._();

  /// Initialize environment configuration
  static Future<void> initialize() async {
    await dotenv.load(fileName: '.env');
  }

  // Supabase Configuration
  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  // YouTube API Configuration
  static String get youtubeApiKey => dotenv.env['YOUTUBE_API_KEY'] ?? '';
  static String get youtubeClientId => dotenv.env['YOUTUBE_CLIENT_ID'] ?? '';
  static String get youtubeClientSecret =>
      dotenv.env['YOUTUBE_CLIENT_SECRET'] ?? '';

  // TikTok API Configuration
  static String get tiktokClientKey => dotenv.env['TIKTOK_CLIENT_KEY'] ?? '';
  static String get tiktokClientSecret =>
      dotenv.env['TIKTOK_CLIENT_SECRET'] ?? '';

  // Instagram API Configuration
  static String get instagramClientId =>
      dotenv.env['INSTAGRAM_CLIENT_ID'] ?? '';
  static String get instagramClientSecret =>
      dotenv.env['INSTAGRAM_CLIENT_SECRET'] ?? '';

  // Reddit API Configuration
  static String get redditClientId => dotenv.env['REDDIT_CLIENT_ID'] ?? '';
  static String get redditClientSecret =>
      dotenv.env['REDDIT_CLIENT_SECRET'] ?? '';

  // Google AdMob Configuration
  static String get admobAppIdAndroid =>
      dotenv.env['ADMOB_APP_ID_ANDROID'] ?? '';
  static String get admobAppIdIos => dotenv.env['ADMOB_APP_ID_IOS'] ?? '';
  static String get admobBannerUnitIdAndroid =>
      dotenv.env['ADMOB_BANNER_UNIT_ID_ANDROID'] ?? '';
  static String get admobBannerUnitIdIos =>
      dotenv.env['ADMOB_BANNER_UNIT_ID_IOS'] ?? '';
  static String get admobInterstitialUnitIdAndroid =>
      dotenv.env['ADMOB_INTERSTITIAL_UNIT_ID_ANDROID'] ?? '';
  static String get admobInterstitialUnitIdIos =>
      dotenv.env['ADMOB_INTERSTITIAL_UNIT_ID_IOS'] ?? '';
  static String get admobRewardedUnitIdAndroid =>
      dotenv.env['ADMOB_REWARDED_UNIT_ID_ANDROID'] ?? '';
  static String get admobRewardedUnitIdIos =>
      dotenv.env['ADMOB_REWARDED_UNIT_ID_IOS'] ?? '';

  // Payment Configuration
  static String get stripePublishableKey =>
      dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
  static String get stripeSecretKey => dotenv.env['STRIPE_SECRET_KEY'] ?? '';

  // App Configuration
  static String get appName => dotenv.env['APP_NAME'] ?? 'NeruShort';
  static String get appVersion => dotenv.env['APP_VERSION'] ?? '1.0.0';
  static String get environment => dotenv.env['ENVIRONMENT'] ?? 'development';
  static bool get debugMode =>
      dotenv.env['DEBUG_MODE']?.toLowerCase() == 'true';

  // Analytics Configuration
  static String get firebaseAppId => dotenv.env['FIREBASE_APP_ID'] ?? '';
  static String get googleAnalyticsId =>
      dotenv.env['GOOGLE_ANALYTICS_ID'] ?? '';

  // Video Processing Configuration
  static int get maxVideoSizeMb =>
      int.tryParse(dotenv.env['MAX_VIDEO_SIZE_MB'] ?? '500') ?? 500;
  static int get maxProcessingConcurrent =>
      int.tryParse(dotenv.env['MAX_PROCESSING_CONCURRENT'] ?? '3') ?? 3;
  static int get processingTimeoutMinutes =>
      int.tryParse(dotenv.env['PROCESSING_TIMEOUT_MINUTES'] ?? '30') ?? 30;

  // User Limits Configuration
  static int get freeDownloadsPerDay =>
      int.tryParse(dotenv.env['FREE_DOWNLOADS_PER_DAY'] ?? '10') ?? 10;
  static int get freeEditsPerDay =>
      int.tryParse(dotenv.env['FREE_EDITS_PER_DAY'] ?? '5') ?? 5;
  static int get premiumTrialDays =>
      int.tryParse(dotenv.env['PREMIUM_TRIAL_DAYS'] ?? '7') ?? 7;

  // Environment Checks
  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';
  static bool get isStaging => environment == 'staging';

  // Platform-specific Ad Unit IDs
  static String getBannerAdUnitId() {
    // In production, return actual ad unit IDs
    // In development/testing, return test ad unit IDs
    if (isDevelopment) {
      return 'ca-app-pub-3940256099942544/6300978111'; // Test banner ad unit ID
    }

    // Return platform-specific banner ad unit ID
    // This would be determined at runtime based on platform
    return admobBannerUnitIdAndroid; // Default to Android, should be platform-specific
  }

  static String getInterstitialAdUnitId() {
    if (isDevelopment) {
      return 'ca-app-pub-3940256099942544/1033173712'; // Test interstitial ad unit ID
    }

    return admobInterstitialUnitIdAndroid; // Default to Android, should be platform-specific
  }

  static String getRewardedAdUnitId() {
    if (isDevelopment) {
      return 'ca-app-pub-3940256099942544/5224354917'; // Test rewarded ad unit ID
    }

    return admobRewardedUnitIdAndroid; // Default to Android, should be platform-specific
  }

  // Configuration validation
  static bool validateConfiguration() {
    final requiredFields = [supabaseUrl, supabaseAnonKey];

    return requiredFields.every((field) => field.isNotEmpty);
  }

  // Get configuration summary for debugging
  static Map<String, dynamic> getConfigSummary() {
    return {
      'app_name': appName,
      'app_version': appVersion,
      'environment': environment,
      'debug_mode': debugMode,
      'supabase_configured':
          supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty,
      'youtube_configured': youtubeApiKey.isNotEmpty,
      'tiktok_configured': tiktokClientKey.isNotEmpty,
      'admob_configured':
          admobAppIdAndroid.isNotEmpty || admobAppIdIos.isNotEmpty,
      'stripe_configured': stripePublishableKey.isNotEmpty,
      'max_video_size_mb': maxVideoSizeMb,
      'free_downloads_per_day': freeDownloadsPerDay,
      'free_edits_per_day': freeEditsPerDay,
    };
  }

  // Helper methods for feature flags
  static bool get isYouTubeEnabled => youtubeApiKey.isNotEmpty;
  static bool get isTikTokEnabled => tiktokClientKey.isNotEmpty;
  static bool get isInstagramEnabled => instagramClientId.isNotEmpty;
  static bool get isRedditEnabled => redditClientId.isNotEmpty;
  static bool get isAdsEnabled =>
      (admobAppIdAndroid.isNotEmpty || admobAppIdIos.isNotEmpty);
  static bool get isPaymentsEnabled => stripePublishableKey.isNotEmpty;
  static bool get isAnalyticsEnabled => firebaseAppId.isNotEmpty;
}
