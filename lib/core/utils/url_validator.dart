import '../constants/platform_constants.dart';
import '../errors/app_error.dart';

/// URL validator utility following KISS and DRY principles
/// Centralized validation logic for reusability
class UrlValidator {
  UrlValidator._();

  /// Validate if URL is from supported platform
  static bool isSupported(String url) {
    if (url.isEmpty) return false;
    
    final lowercaseUrl = url.toLowerCase();
    return PlatformConstants.supportedPlatforms.any(
      (platform) => lowercaseUrl.contains(platform),
    );
  }

  /// Get platform type from URL
  static String? getPlatformType(String url) {
    if (url.isEmpty) return null;
    
    final lowercaseUrl = url.toLowerCase();
    
    if (_isYouTubeUrl(lowercaseUrl)) return 'youtube';
    if (_isTikTokUrl(lowercaseUrl)) return 'tiktok';
    if (_isInstagramUrl(lowercaseUrl)) return 'instagram';
    if (_isRedditUrl(lowercaseUrl)) return 'reddit';
    
    return null;
  }

  /// Extract video ID from URL
  static String? extractVideoId(String url, String platform) {
    if (url.isEmpty || platform.isEmpty) return null;
    
    final patterns = PlatformConstants.platformPatterns[platform];
    if (patterns == null) return null;
    
    for (final pattern in patterns) {
      final regex = RegExp(pattern);
      final match = regex.firstMatch(url);
      if (match != null && match.groupCount > 0) {
        return match.group(1);
      }
    }
    
    return null;
  }

  /// Validate URL format
  static ValidationError? validateUrl(String url) {
    if (url.isEmpty) {
      return const ValidationError(
        message: ErrorMessages.fieldRequired,
        field: 'url',
        code: 'REQUIRED',
      );
    }

    // Basic URL format validation
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAbsolutePath) {
      return const ValidationError(
        message: ErrorMessages.invalidUrl,
        field: 'url',
        code: 'INVALID_FORMAT',
      );
    }

    // Check if platform is supported
    if (!isSupported(url)) {
      return const ValidationError(
        message: ErrorMessages.unsupportedUrl,
        field: 'url',
        code: 'UNSUPPORTED_PLATFORM',
      );
    }

    return null;
  }

  /// Clean and normalize URL
  static String cleanUrl(String url) {
    if (url.isEmpty) return url;
    
    // Remove extra whitespace
    url = url.trim();
    
    // Add https if no protocol specified
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    
    // Remove tracking parameters for cleaner URLs
    try {
      final uri = Uri.parse(url);
      final cleanQuery = <String, String>{};
      
      // Keep only essential query parameters
      uri.queryParameters.forEach((key, value) {
        if (_isEssentialParameter(key, getPlatformType(url) ?? '')) {
          cleanQuery[key] = value;
        }
      });
      
      return uri.replace(queryParameters: cleanQuery.isEmpty ? null : cleanQuery).toString();
    } catch (e) {
      return url; // Return original if parsing fails
    }
  }

  // Private helper methods

  static bool _isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  static bool _isTikTokUrl(String url) {
    return url.contains('tiktok.com') || url.contains('vm.tiktok.com');
  }

  static bool _isInstagramUrl(String url) {
    return url.contains('instagram.com');
  }

  static bool _isRedditUrl(String url) {
    return url.contains('reddit.com');
  }

  static bool _isEssentialParameter(String key, String platform) {
    switch (platform) {
      case 'youtube':
        return ['v', 't', 'list'].contains(key.toLowerCase());
      case 'tiktok':
        return ['video_id'].contains(key.toLowerCase());
      case 'instagram':
        return ['igshid'].contains(key.toLowerCase());
      case 'reddit':
        return ['utm_source', 'utm_medium'].contains(key.toLowerCase());
      default:
        return false;
    }
  }
}
