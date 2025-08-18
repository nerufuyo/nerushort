import '../entities/video_info.dart';
import '../entities/download_item.dart';
import '../entities/user.dart';
import '../repositories/video_repository.dart';
import '../repositories/user_repository.dart';
import '../../core/errors/app_error.dart';
import '../../core/utils/url_validator.dart';
import '../../core/constants/app_constants.dart';

/// Use case for video download operations
/// Contains business logic for downloads following Clean Architecture
class DownloadUseCase {
  final VideoRepository _videoRepository;
  final UserRepository _userRepository;

  DownloadUseCase(this._videoRepository, this._userRepository);

  /// Download video with business logic validation
  Future<DownloadItem> downloadVideo({
    required String url,
    String? qualityPreference,
    bool removeWatermark = false,
    DownloadOptions? options,
  }) async {
    // Validate URL
    final urlValidation = UrlValidator.validateUrl(url);
    if (urlValidation != null) {
      throw urlValidation;
    }

    // Check user permissions
    final user = await _userRepository.getCurrentUser();
    if (user == null) {
      throw const AuthenticationError(
        message: 'Please login to download videos',
        code: 'NOT_AUTHENTICATED',
      );
    }

    // Check trial limits for free users
    if (!user.isPremium && !user.usage.canDownload) {
      throw const ValidationError(
        message:
            'Trial download limit reached. Upgrade to premium for unlimited downloads.',
        field: 'downloads',
        code: 'TRIAL_LIMIT_REACHED',
      );
    }

    // Check watermark removal permission
    if (removeWatermark && !user.isPremium) {
      throw const ValidationError(
        message: 'Watermark removal is only available for premium users',
        field: 'watermark',
        code: 'PREMIUM_FEATURE',
      );
    }

    try {
      // Extract video information
      final videoInfo = await _videoRepository.extractVideoInfo(url);

      // Validate video constraints
      _validateVideoConstraints(videoInfo);

      // Select quality
      final selectedQuality = _selectQuality(
        videoInfo,
        qualityPreference,
        user,
      );

      // Generate download path
      final downloadPath = _generateDownloadPath(videoInfo, selectedQuality);

      // Create download item
      final downloadItem = await _videoRepository.downloadVideo(
        videoInfo: videoInfo,
        quality: selectedQuality,
        downloadPath: downloadPath,
        removeWatermark: removeWatermark,
        options: options ?? DownloadOptions.defaultOptions(),
      );

      // Update user usage
      if (!user.isPremium) {
        final updatedUsage = user.usage.consumeDownload();
        await _userRepository.updateUsage(updatedUsage);
      }

      return downloadItem;
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Download failed: ${e.toString()}',
        code: 'DOWNLOAD_FAILED',
        data: e,
      );
    }
  }

  /// Get video information without downloading
  Future<VideoInfo> getVideoInfo(String url) async {
    final urlValidation = UrlValidator.validateUrl(url);
    if (urlValidation != null) {
      throw urlValidation;
    }

    try {
      return await _videoRepository.extractVideoInfo(url);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to get video info: ${e.toString()}',
        code: 'VIDEO_INFO_FAILED',
        data: e,
      );
    }
  }

  /// Cancel download
  Future<void> cancelDownload(String downloadId) async {
    try {
      await _videoRepository.cancelDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to cancel download: ${e.toString()}',
        code: 'CANCEL_FAILED',
        data: e,
      );
    }
  }

  /// Pause download
  Future<void> pauseDownload(String downloadId) async {
    try {
      await _videoRepository.pauseDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to pause download: ${e.toString()}',
        code: 'PAUSE_FAILED',
        data: e,
      );
    }
  }

  /// Resume download
  Future<void> resumeDownload(String downloadId) async {
    try {
      await _videoRepository.resumeDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to resume download: ${e.toString()}',
        code: 'RESUME_FAILED',
        data: e,
      );
    }
  }

  /// Retry failed download
  Future<void> retryDownload(String downloadId) async {
    try {
      await _videoRepository.retryDownload(downloadId);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to retry download: ${e.toString()}',
        code: 'RETRY_FAILED',
        data: e,
      );
    }
  }

  /// Get download queue
  Future<List<DownloadItem>> getDownloadQueue() async {
    try {
      return await _videoRepository.getDownloadQueue();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to get download queue: ${e.toString()}',
        code: 'QUEUE_FAILED',
        data: e,
      );
    }
  }

  /// Get download progress stream
  Stream<DownloadItem> getDownloadProgress(String downloadId) {
    return _videoRepository.getDownloadProgress(downloadId);
  }

  /// Clear completed downloads
  Future<void> clearCompletedDownloads() async {
    try {
      await _videoRepository.clearCompletedDownloads();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to clear downloads: ${e.toString()}',
        code: 'CLEAR_FAILED',
        data: e,
      );
    }
  }

  /// Check if user can download (business logic)
  Future<bool> canUserDownload() async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return false;

      return user.isPremium || user.usage.canDownload;
    } catch (e) {
      return false;
    }
  }

  /// Get remaining downloads for trial users
  Future<int> getRemainingDownloads() async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return 0;

      return user.isPremium
          ? -1
          : user.usage.downloadsRemaining; // -1 = unlimited
    } catch (e) {
      return 0;
    }
  }

  // Private helper methods

  void _validateVideoConstraints(VideoInfo videoInfo) {
    // Check video duration
    if (videoInfo.duration.inMinutes > AppConstants.maxVideoDurationMinutes) {
      throw ValidationError(
        message:
            'Video is too long. Maximum duration is ${AppConstants.maxVideoDurationMinutes} minutes.',
        field: 'duration',
        code: 'DURATION_TOO_LONG',
      );
    }

    // Check if video has available qualities
    if (videoInfo.availableQualities.isEmpty) {
      throw const PlatformError(
        message: 'No download qualities available for this video',
        platform: 'unknown',
        code: 'NO_QUALITIES',
      );
    }
  }

  VideoQuality _selectQuality(
    VideoInfo videoInfo,
    String? preference,
    User user,
  ) {
    // Use user preference if specified
    if (preference != null) {
      final quality = videoInfo.getQualityByPreference(preference);
      if (quality != null) return quality;
    }

    // Use user's default quality preference
    final defaultQuality = videoInfo.getQualityByPreference(
      user.preferences.defaultQuality,
    );
    if (defaultQuality != null) return defaultQuality;

    // Fallback to best available quality
    return videoInfo.bestQuality ?? videoInfo.availableQualities.first;
  }

  String _generateDownloadPath(VideoInfo videoInfo, VideoQuality quality) {
    // This is simplified - in real implementation, you'd use path_provider
    final sanitizedTitle = videoInfo.title.replaceAll(
      RegExp(r'[<>:"/\\|?*]'),
      '',
    );
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '/storage/emulated/0/Download/NeruShort/${sanitizedTitle}_$timestamp.${quality.format}';
  }
}
