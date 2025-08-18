import '../entities/video_info.dart';
import '../entities/download_item.dart';
import '../repositories/video_repository.dart';
import '../repositories/user_repository.dart';
import '../../core/errors/app_error.dart';
import '../../core/utils/url_validator.dart';

/// Use case for video extraction and download functionality
/// Following Clean Architecture - contains business logic
class VideoUseCase {
  final VideoRepository _videoRepository;
  final UserRepository _userRepository;

  VideoUseCase(this._videoRepository, this._userRepository);

  /// Extract video information from URL with validation
  Future<VideoInfo> extractVideoInfo(String url) async {
    // Validate URL format
    if (!UrlValidator.isSupported(url)) {
      throw const ValidationError(
        message: 'Invalid URL format or unsupported platform',
        code: 'INVALID_URL',
        field: 'url',
      );
    }

    // Check if URL is supported
    final isSupported = await _videoRepository.isUrlSupported(url);
    if (!isSupported) {
      throw const ValidationError(
        message: 'Platform not supported',
        code: 'PLATFORM_NOT_SUPPORTED',
        field: 'platform',
      );
    }

    try {
      final videoInfo = await _videoRepository.extractVideoInfo(url);
      return videoInfo;
    } catch (e) {
      if (e is AppError) rethrow;
      throw NetworkError(
        message: 'Failed to extract video information',
        code: 'EXTRACTION_FAILED',
      );
    }
  }

  /// Download video with user quota validation
  Future<DownloadItem> downloadVideo({
    required VideoInfo videoInfo,
    required VideoQuality quality,
    required String downloadPath,
    bool removeWatermark = false,
    DownloadOptions? options,
  }) async {
    // Check user download quota
    final userUsage = await _userRepository.getUserUsage();
    if (userUsage.downloadsRemaining <= 0) {
      throw const QuotaExceededError(
        message: 'Download quota exceeded. Upgrade to premium or wait for quota reset.',
        code: 'DOWNLOAD_QUOTA_EXCEEDED',
      );
    }

    // Validate download path
    if (downloadPath.isEmpty) {
      throw const ValidationError(
        message: 'Download path cannot be empty',
        code: 'INVALID_DOWNLOAD_PATH',
        field: 'downloadPath',
      );
    }

    // Check if watermark removal is available for user
    if (removeWatermark) {
      final currentUser = await _userRepository.getCurrentUser();
      if (currentUser == null) {
        throw const AuthenticationError(
          message: 'User must be logged in for watermark removal',
          code: 'AUTH_REQUIRED',
        );
      }

      if (userUsage.editsRemaining <= 0 && !currentUser.isPremium) {
        throw const QuotaExceededError(
          message: 'Edit quota exceeded. Upgrade to premium or wait for quota reset.',
          code: 'EDIT_QUOTA_EXCEEDED',
        );
      }
    }

    try {
      final downloadItem = await _videoRepository.downloadVideo(
        videoInfo: videoInfo,
        quality: quality,
        downloadPath: downloadPath,
        removeWatermark: removeWatermark,
        options: options,
      );

      // Update user usage
      await _updateUserUsage(removeWatermark);

      return downloadItem;
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Download failed',
        code: 'DOWNLOAD_FAILED',
      );
    }
  }

  /// Get available video qualities for a video
  Future<List<VideoQuality>> getAvailableQualities(String url) async {
    if (!UrlValidator.isSupported(url)) {
      throw const ValidationError(
        message: 'Invalid URL format',
        code: 'INVALID_URL',
        field: 'url',
      );
    }

    try {
      final videoInfo = await _videoRepository.extractVideoInfo(url);
      final qualities = await _videoRepository.getAvailableQualities(
        videoInfo.id,
        videoInfo.platform,
      );
      
      return qualities;
    } catch (e) {
      if (e is AppError) rethrow;
      throw NetworkError(
        message: 'Failed to get available qualities',
        code: 'QUALITIES_FETCH_FAILED',
      );
    }
  }

  /// Cancel download by ID
  Future<void> cancelDownload(String downloadId) async {
    if (downloadId.isEmpty) {
      throw const ValidationError(
        message: 'Download ID cannot be empty',
        code: 'INVALID_DOWNLOAD_ID',
        field: 'downloadId',
      );
    }

    try {
      await _videoRepository.cancelDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Failed to cancel download',
        code: 'CANCEL_FAILED',
      );
    }
  }

  /// Pause download by ID
  Future<void> pauseDownload(String downloadId) async {
    if (downloadId.isEmpty) {
      throw const ValidationError(
        message: 'Download ID cannot be empty',
        code: 'INVALID_DOWNLOAD_ID',
        field: 'downloadId',
      );
    }

    try {
      await _videoRepository.pauseDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Failed to pause download',
        code: 'PAUSE_FAILED',
      );
    }
  }

  /// Resume download by ID
  Future<void> resumeDownload(String downloadId) async {
    if (downloadId.isEmpty) {
      throw const ValidationError(
        message: 'Download ID cannot be empty',
        code: 'INVALID_DOWNLOAD_ID',
        field: 'downloadId',
      );
    }

    try {
      await _videoRepository.resumeDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Failed to resume download',
        code: 'RESUME_FAILED',
      );
    }
  }

  /// Get download progress stream
  Stream<DownloadItem> getDownloadProgress(String downloadId) {
    if (downloadId.isEmpty) {
      throw const ValidationError(
        message: 'Download ID cannot be empty',
        code: 'INVALID_DOWNLOAD_ID',
        field: 'downloadId',
      );
    }

    return _videoRepository.getDownloadProgress(downloadId);
  }

  /// Get download queue
  Future<List<DownloadItem>> getDownloadQueue() async {
    try {
      return await _videoRepository.getDownloadQueue();
    } catch (e) {
      if (e is AppError) rethrow;
      throw NetworkError(
        message: 'Failed to get download queue',
        code: 'QUEUE_FETCH_FAILED',
      );
    }
  }

  /// Retry failed download
  Future<void> retryDownload(String downloadId) async {
    if (downloadId.isEmpty) {
      throw const ValidationError(
        message: 'Download ID cannot be empty',
        code: 'INVALID_DOWNLOAD_ID',
        field: 'downloadId',
      );
    }

    try {
      await _videoRepository.retryDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Failed to retry download',
        code: 'RETRY_FAILED',
      );
    }
  }

  /// Clear completed downloads
  Future<void> clearCompletedDownloads() async {
    try {
      await _videoRepository.clearCompletedDownloads();
    } catch (e) {
      if (e is AppError) rethrow;
      throw DownloadError(
        message: 'Failed to clear downloads',
        code: 'CLEAR_FAILED',
      );
    }
  }

  /// Validate video URL format and platform support
  Future<bool> validateVideoUrl(String url) async {
    if (!UrlValidator.isSupported(url)) {
      return false;
    }

    try {
      return await _videoRepository.validateVideoUrl(url);
    } catch (e) {
      return false;
    }
  }

  /// Get platform type from URL
  String? getPlatformType(String url) {
    if (!UrlValidator.isSupported(url)) {
      return null;
    }

    return _videoRepository.getPlatformType(url);
  }

  /// Private method to update user usage after download/edit
  Future<void> _updateUserUsage(bool usedEdit) async {
    try {
      final currentUsage = await _userRepository.getUserUsage();
      final updatedUsage = currentUsage.copyWith(
        downloadsRemaining: currentUsage.downloadsRemaining - 1,
        editsRemaining: usedEdit 
            ? currentUsage.editsRemaining - 1 
            : currentUsage.editsRemaining,
      );
      
      await _userRepository.updateUsage(updatedUsage);
    } catch (e) {
      // Log error but don't block the download
      // In production, you might want to handle this differently
    }
  }
}
