import '../../domain/entities/video_info.dart';
import '../../domain/entities/download_item.dart';
import '../../domain/repositories/video_repository.dart';
import '../services/video_extraction_service.dart';
import '../services/video_download_service.dart';
import '../../core/errors/app_error.dart';

/// Implementation of VideoRepository using our concrete services
/// Following Clean Architecture - data layer implements domain contracts
class VideoRepositoryImpl implements VideoRepository {
  final VideoDownloadService _downloadService;

  VideoRepositoryImpl(this._downloadService);

  @override
  Future<VideoInfo> extractVideoInfo(String url) async {
    try {
      final extractor = VideoExtractionFactory.getServiceForUrl(url);
      if (extractor == null) {
        throw VideoError(
          message: 'No extraction service available for URL',
          code: 'UNSUPPORTED_PLATFORM',
        );
      }
      return await extractor.extractVideoInfo(url);
    } catch (e) {
      throw VideoError(
        message: 'Failed to extract video information: ${e.toString()}',
        code: 'EXTRACTION_FAILED',
      );
    }
  }

  @override
  Future<List<VideoQuality>> getAvailableQualities(String videoId, String platform) async {
    try {
      final extractor = VideoExtractionFactory.getServiceByPlatform(platform);
      if (extractor == null) {
        throw VideoError(
          message: 'No extraction service available for platform: $platform',
          code: 'UNSUPPORTED_PLATFORM',
        );
      }
      return await extractor.getAvailableQualities(videoId);
    } catch (e) {
      throw VideoError(
        message: 'Failed to get available qualities: ${e.toString()}',
        videoId: videoId,
        code: 'QUALITIES_FETCH_FAILED',
      );
    }
  }

  @override
  Future<DownloadItem> downloadVideo({
    required VideoInfo videoInfo,
    required VideoQuality quality,
    required String downloadPath,
    bool removeWatermark = false,
    DownloadOptions? options,
  }) async {
    try {
      // Start download and return the initial download item
      final downloadStream = _downloadService.downloadVideo(
        videoInfo: videoInfo,
        selectedQuality: quality,
        downloadPath: downloadPath,
        removeWatermark: removeWatermark,
        options: options,
      );

      // Get the first item from the stream (initial state)
      final downloadItem = await downloadStream.first;
      return downloadItem;
    } catch (e) {
      throw DownloadError(
        message: 'Failed to start download: ${e.toString()}',
        url: videoInfo.originalUrl,
        code: 'DOWNLOAD_START_FAILED',
      );
    }
  }

  @override
  Future<void> cancelDownload(String downloadId) async {
    try {
      final success = await _downloadService.cancelDownload(downloadId);
      if (!success) {
        throw DownloadError(
          message: 'Download not found or cannot be cancelled',
          code: 'CANCEL_FAILED',
        );
      }
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Failed to cancel download: ${e.toString()}',
        code: 'CANCEL_FAILED',
      );
    }
  }

  @override
  Future<void> pauseDownload(String downloadId) async {
    // For now, we don't have pause functionality in our service
    // We'll implement this when we add pause/resume to VideoDownloadService
    throw const DownloadError(
      message: 'Pause functionality not yet implemented',
      code: 'PAUSE_NOT_IMPLEMENTED',
    );
  }

  @override
  Future<void> resumeDownload(String downloadId) async {
    // For now, we don't have resume functionality in our service
    // We'll implement this when we add pause/resume to VideoDownloadService
    throw const DownloadError(
      message: 'Resume functionality not yet implemented',
      code: 'RESUME_NOT_IMPLEMENTED',
    );
  }

  @override
  Stream<DownloadItem> getDownloadProgress(String downloadId) {
    // This would need to be implemented in VideoDownloadService
    // For now, return empty stream
    throw const DownloadError(
      message: 'Individual download progress streaming not yet implemented',
      code: 'PROGRESS_STREAM_NOT_IMPLEMENTED',
    );
  }

  @override
  Future<List<DownloadItem>> getDownloadQueue() async {
    try {
      return _downloadService.getActiveDownloads();
    } catch (e) {
      throw DownloadError(
        message: 'Failed to get download queue: ${e.toString()}',
        code: 'QUEUE_FETCH_FAILED',
      );
    }
  }

  @override
  Future<void> clearCompletedDownloads() async {
    // This would need to be implemented in VideoDownloadService
    // For now, this is a no-op
    throw const DownloadError(
      message: 'Clear completed downloads not yet implemented',
      code: 'CLEAR_NOT_IMPLEMENTED',
    );
  }

  @override
  Future<void> retryDownload(String downloadId) async {
    // This would need to be implemented in VideoDownloadService
    // For now, this is a no-op
    throw const DownloadError(
      message: 'Retry download not yet implemented',
      code: 'RETRY_NOT_IMPLEMENTED',
    );
  }

  @override
  Future<bool> isUrlSupported(String url) async {
    try {
      return VideoExtractionFactory.isUrlSupported(url);
    } catch (e) {
      return false;
    }
  }

  @override
  String? getPlatformType(String url) {
    try {
      return VideoExtractionFactory.detectPlatform(url);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> validateVideoUrl(String url) async {
    try {
      if (!VideoExtractionFactory.isUrlSupported(url)) {
        return false;
      }
      
      // Try to extract video info to validate URL
      final extractor = VideoExtractionFactory.getServiceForUrl(url);
      if (extractor == null) return false;
      
      await extractor.extractVideoInfo(url);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<String?> getVideoThumbnail(String videoId, String platform) async {
    try {
      final extractor = VideoExtractionFactory.getServiceByPlatform(platform);
      if (extractor == null) return null;
      
      // This would need extractVideoInfoById method
      // For now, return null
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<VideoInfo>> searchVideos({
    required String query,
    required String platform,
    int limit = 20,
  }) async {
    // Search functionality would be platform-specific
    // For now, this is not implemented
    throw const VideoError(
      message: 'Video search not yet implemented',
      code: 'SEARCH_NOT_IMPLEMENTED',
    );
  }

  @override
  Future<List<VideoInfo>> getTrendingVideos({
    required String platform,
    int limit = 20,
  }) async {
    // Trending videos would be platform-specific
    // For now, this is not implemented
    throw const VideoError(
      message: 'Trending videos not yet implemented',
      code: 'TRENDING_NOT_IMPLEMENTED',
    );
  }
}
