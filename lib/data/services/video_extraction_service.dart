import '../../domain/entities/video_info.dart';

/// Abstract interface for platform-specific video extraction
/// Following Clean Architecture - service layer abstraction
abstract class VideoExtractionService {
  /// Extract video information from platform URL
  Future<VideoInfo> extractVideoInfo(String url);

  /// Get available video qualities
  Future<List<VideoQuality>> getAvailableQualities(String videoId);

  /// Get direct download URL for specific quality
  Future<String> getDownloadUrl(String videoId, VideoQuality quality);

  /// Check if URL is valid for this platform
  bool isValidUrl(String url);

  /// Extract video ID from URL
  String? extractVideoId(String url);

  /// Get platform name
  String get platformName;
}

/// YouTube video extraction service
class YouTubeExtractionService implements VideoExtractionService {
  @override
  String get platformName => 'YouTube';

  @override
  bool isValidUrl(String url) {
    final patterns = [
      RegExp(
        r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      ),
    ];

    return patterns.any((pattern) => pattern.hasMatch(url));
  }

  @override
  String? extractVideoId(String url) {
    final pattern = RegExp(
      r'(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
    );
    final match = pattern.firstMatch(url);
    return match?.group(1);
  }

  @override
  Future<VideoInfo> extractVideoInfo(String url) async {
    final videoId = extractVideoId(url);
    if (videoId == null) {
      throw Exception('Invalid YouTube URL');
    }

    // Placeholder implementation - in real app, would use YouTube API
    return VideoInfo(
      id: videoId,
      title: 'YouTube Video - $videoId',
      description: 'Video extracted from YouTube',
      thumbnailUrl: 'https://img.youtube.com/vi/$videoId/maxresdefault.jpg',
      originalUrl: url,
      platform: platformName,
      duration: const Duration(minutes: 5),
      availableQualities: await getAvailableQualities(videoId),
      channelName: 'Sample Channel',
      tags: ['sample', 'video'],
      hasWatermark: false,
      type: VideoType.video,
    );
  }

  @override
  Future<List<VideoQuality>> getAvailableQualities(String videoId) async {
    // Placeholder implementation - would fetch real qualities
    return [
      const VideoQuality(
        label: '360p',
        width: 640,
        height: 360,
        bitrate: 1000,
        format: 'mp4',
        fileSize: 50 * 1024 * 1024, // 50MB
        downloadUrl: 'https://example.com/download/360p',
      ),
      const VideoQuality(
        label: '720p',
        width: 1280,
        height: 720,
        bitrate: 2500,
        format: 'mp4',
        fileSize: 150 * 1024 * 1024, // 150MB
        downloadUrl: 'https://example.com/download/720p',
      ),
      const VideoQuality(
        label: '1080p',
        width: 1920,
        height: 1080,
        bitrate: 5000,
        format: 'mp4',
        fileSize: 300 * 1024 * 1024, // 300MB
        downloadUrl: 'https://example.com/download/1080p',
      ),
    ];
  }

  @override
  Future<String> getDownloadUrl(String videoId, VideoQuality quality) async {
    // Placeholder - would return actual download URL
    return 'https://example.com/download/$videoId/${quality.label}';
  }
}

/// TikTok video extraction service
class TikTokExtractionService implements VideoExtractionService {
  @override
  String get platformName => 'TikTok';

  @override
  bool isValidUrl(String url) {
    final patterns = [
      RegExp(r'(?:https?:\/\/)?(?:www\.)?tiktok\.com\/@[\w.-]+\/video\/(\d+)'),
      RegExp(r'(?:https?:\/\/)?vm\.tiktok\.com\/([A-Za-z0-9]+)'),
    ];

    return patterns.any((pattern) => pattern.hasMatch(url));
  }

  @override
  String? extractVideoId(String url) {
    final patterns = [
      RegExp(r'tiktok\.com\/@[\w.-]+\/video\/(\d+)'),
      RegExp(r'vm\.tiktok\.com\/([A-Za-z0-9]+)'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(url);
      if (match != null) return match.group(1);
    }
    return null;
  }

  @override
  Future<VideoInfo> extractVideoInfo(String url) async {
    final videoId = extractVideoId(url);
    if (videoId == null) {
      throw Exception('Invalid TikTok URL');
    }

    // Placeholder implementation
    return VideoInfo(
      id: videoId,
      title: 'TikTok Video - $videoId',
      description: 'Video extracted from TikTok',
      thumbnailUrl: 'https://example.com/thumbnail/$videoId.jpg',
      originalUrl: url,
      platform: platformName,
      duration: const Duration(seconds: 30),
      availableQualities: await getAvailableQualities(videoId),
      channelName: '@sampleuser',
      tags: ['tiktok', 'video'],
      hasWatermark: true,
      type: VideoType.video,
    );
  }

  @override
  Future<List<VideoQuality>> getAvailableQualities(String videoId) async {
    // TikTok typically has fewer quality options
    return [
      const VideoQuality(
        label: '540p',
        width: 960,
        height: 540,
        bitrate: 1500,
        format: 'mp4',
        fileSize: 25 * 1024 * 1024, // 25MB
        downloadUrl: 'https://example.com/tiktok/540p',
      ),
      const VideoQuality(
        label: '720p',
        width: 1280,
        height: 720,
        bitrate: 2000,
        format: 'mp4',
        fileSize: 40 * 1024 * 1024, // 40MB
        downloadUrl: 'https://example.com/tiktok/720p',
      ),
    ];
  }

  @override
  Future<String> getDownloadUrl(String videoId, VideoQuality quality) async {
    return 'https://example.com/tiktok/download/$videoId/${quality.label}';
  }
}

/// Platform detection and service factory
class VideoExtractionFactory {
  static final Map<String, VideoExtractionService> _services = {
    'youtube': YouTubeExtractionService(),
    'tiktok': TikTokExtractionService(),
    // Add more platforms as needed
  };

  /// Get appropriate extraction service for URL
  static VideoExtractionService? getServiceForUrl(String url) {
    for (final entry in _services.entries) {
      if (entry.value.isValidUrl(url)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Get service by platform name
  static VideoExtractionService? getServiceByPlatform(String platform) {
    return _services[platform.toLowerCase()];
  }

  /// Get list of supported platforms
  static List<String> get supportedPlatforms => _services.keys.toList();

  /// Check if URL is supported
  static bool isUrlSupported(String url) {
    return getServiceForUrl(url) != null;
  }

  /// Detect platform from URL
  static String? detectPlatform(String url) {
    final service = getServiceForUrl(url);
    return service?.platformName.toLowerCase();
  }
}
