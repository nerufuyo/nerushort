/// Core application constants for NeruShort
/// Follows KISS principle with simple, clear constant definitions
class AppConstants {
  // Private constructor to prevent instantiation (OOP principle)
  AppConstants._();

  // App Identity
  static const String appName = 'NeruShort';
  static const String appTagline = 'Download & Edit Videos for Short Content';
  static const String packageName = 'com.nerustudio.nerushort';

  // Version Info
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  // Brand Colors (following brand guidelines)
  static const int primaryColor = 0xFF6366F1; // Indigo
  static const int secondaryColor = 0xFF10B981; // Emerald
  static const int accentColor = 0xFFF59E0B; // Amber
  static const int premiumColor = 0xFFFFD700; // Gold

  // Trial Limits
  static const int maxTrialDownloads = 10;
  static const int maxTrialEdits = 10;

  // File Constraints
  static const int maxVideoSizeMB = 500;
  static const int maxVideoDurationMinutes = 30;

  // Cache Settings
  static const int cacheExpiryHours = 24;
  static const int maxCacheSize = 100; // MB

  // Network Timeouts
  static const int connectionTimeoutSeconds = 30;
  static const int receiveTimeoutSeconds = 60;
}
