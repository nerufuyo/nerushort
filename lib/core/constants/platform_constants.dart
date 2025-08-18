import '../config/environment_config.dart';

/// Platform-specific constants for supported video platforms
/// Organized by platform with clear separation (OOP principle)
class PlatformConstants {
  PlatformConstants._();

  // Supported Platforms
  static const List<String> supportedPlatforms = [
    'youtube.com',
    'youtu.be',
    'tiktok.com',
    'instagram.com',
    'reddit.com',
  ];

  // YouTube Configuration
  static String get youtubeBaseUrl => 'https://www.youtube.com';
  static String get youtubeApiUrl => 'https://www.googleapis.com/youtube/v3';
  static String get youtubeApiKey => EnvironmentConfig.youtubeApiKey;
  static const List<String> youtubeQualityOptions = [
    '144p',
    '240p',
    '360p',
    '480p',
    '720p',
    '1080p',
  ];

  // TikTok Configuration
  static String get tiktokBaseUrl => 'https://www.tiktok.com';
  static String get tiktokApiUrl => 'https://api.tiktok.com';
  static String get tiktokClientKey => EnvironmentConfig.tiktokClientKey;
  static String get tiktokClientSecret => EnvironmentConfig.tiktokClientSecret;
  static const List<String> tiktokQualityOptions = [
    '360p',
    '540p',
    '720p',
    '1080p',
  ];

  // Instagram Configuration
  static String get instagramBaseUrl => 'https://www.instagram.com';
  static String get instagramApiUrl => 'https://graph.instagram.com';
  static String get instagramClientId => EnvironmentConfig.instagramClientId;
  static String get instagramClientSecret =>
      EnvironmentConfig.instagramClientSecret;
  static const List<String> instagramQualityOptions = ['480p', '720p', '1080p'];

  // Reddit Configuration
  static String get redditBaseUrl => 'https://www.reddit.com';
  static String get redditApiUrl => 'https://oauth.reddit.com';
  static String get redditClientId => EnvironmentConfig.redditClientId;
  static String get redditClientSecret => EnvironmentConfig.redditClientSecret;
  static const List<String> redditQualityOptions = [
    '240p',
    '360p',
    '480p',
    '720p',
  ];

  // Platform Patterns for URL validation
  static const Map<String, List<String>> platformPatterns = {
    'youtube': [
      r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
    ],
    'tiktok': [
      r'(?:https?:\/\/)?(?:www\.)?tiktok\.com\/@[\w.-]+\/video\/(\d+)',
      r'(?:https?:\/\/)?vm\.tiktok\.com\/([A-Za-z0-9]+)',
    ],
    'instagram': [
      r'(?:https?:\/\/)?(?:www\.)?instagram\.com\/p\/([A-Za-z0-9_-]+)',
      r'(?:https?:\/\/)?(?:www\.)?instagram\.com\/reel\/([A-Za-z0-9_-]+)',
    ],
    'reddit': [
      r'(?:https?:\/\/)?(?:www\.)?reddit\.com\/r\/\w+\/comments\/([a-z0-9]+)',
    ],
  };

  // File Extensions
  static const List<String> videoExtensions = [
    '.mp4',
    '.avi',
    '.mov',
    '.mkv',
    '.webm',
  ];
  static const List<String> imageExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
  ];
  static const List<String> audioExtensions = ['.mp3', '.aac', '.wav', '.m4a'];

  // MIME Types
  static const Map<String, String> mimeTypes = {
    'mp4': 'video/mp4',
    'avi': 'video/avi',
    'mov': 'video/quicktime',
    'mkv': 'video/x-matroska',
    'webm': 'video/webm',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'gif': 'image/gif',
    'webp': 'image/webp',
    'mp3': 'audio/mpeg',
    'aac': 'audio/aac',
    'wav': 'audio/wav',
    'm4a': 'audio/mp4',
  };
}
