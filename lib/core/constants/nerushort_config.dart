/// NeruShort specific configuration constants
/// Centralized configuration following DRY principle
class NeruShortConfig {
  NeruShortConfig._();

  // Environment Configuration
  static const bool isProduction = false;
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enableLogging = !isProduction;

  // Feature Flags
  static const bool enableYouTubeDownload = true;
  static const bool enableTikTokDownload = true;
  static const bool enableInstagramDownload = true;
  static const bool enableRedditDownload = true;
  static const bool enableVideoEditing = true;
  static const bool enableWatermarkRemoval = true;
  static const bool enableHDQuality = true;

  // Premium Features
  static const bool enablePremiumSubscription = true;
  static const bool enableInAppPurchases = true;
  static const bool enableAdRemoval = true;

  // Development Settings
  static const bool enableDevTools = !isProduction;
  static const bool enableNetworkLogging = !isProduction;
  static const bool enablePerformanceMonitoring = true;

  // Ad Configuration
  static const bool enableInterstitialAds = true;
  static const bool enableRewardedAds = true;
  static const bool enableBannerAds = false;
  static const int adDisplayIntervalMinutes = 5;

  // Storage Configuration
  static const String defaultDownloadFolder = 'NeruShort';
  static const bool enableAutoCleanup = true;
  static const int autoCleanupDays = 30;
}
