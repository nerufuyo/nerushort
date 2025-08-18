import '../entities/video_info.dart';
import '../entities/download_item.dart';

/// Video repository interface for platform integration
/// Following Clean Architecture - domain defines contract
abstract class VideoRepository {
  /// Extract video information from URL
  Future<VideoInfo> extractVideoInfo(String url);

  /// Get available video qualities for a video
  Future<List<VideoQuality>> getAvailableQualities(
    String videoId,
    String platform,
  );

  /// Download video with specified quality
  Future<DownloadItem> downloadVideo({
    required VideoInfo videoInfo,
    required VideoQuality quality,
    required String downloadPath,
    bool removeWatermark = false,
    DownloadOptions? options,
  });

  /// Cancel download
  Future<void> cancelDownload(String downloadId);

  /// Pause download
  Future<void> pauseDownload(String downloadId);

  /// Resume download
  Future<void> resumeDownload(String downloadId);

  /// Get download progress stream
  Stream<DownloadItem> getDownloadProgress(String downloadId);

  /// Get download queue
  Future<List<DownloadItem>> getDownloadQueue();

  /// Clear completed downloads
  Future<void> clearCompletedDownloads();

  /// Retry failed download
  Future<void> retryDownload(String downloadId);

  /// Check if URL is supported
  Future<bool> isUrlSupported(String url);

  /// Get platform type from URL
  String? getPlatformType(String url);

  /// Validate video URL
  Future<bool> validateVideoUrl(String url);

  /// Get video thumbnail
  Future<String?> getVideoThumbnail(String videoId, String platform);

  /// Search videos on platform (if supported)
  Future<List<VideoInfo>> searchVideos({
    required String query,
    required String platform,
    int limit = 20,
  });

  /// Get trending videos (if supported)
  Future<List<VideoInfo>> getTrendingVideos({
    required String platform,
    int limit = 20,
  });
}
