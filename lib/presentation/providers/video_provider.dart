import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../data/services/video_extraction_service.dart';
import '../../data/services/video_download_service.dart';
import '../../data/repositories/video_repository_impl.dart';
import '../../domain/repositories/video_repository.dart';
import '../../domain/usecases/video_usecase.dart';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/download_item.dart';
import 'auth_providers.dart';

/// Provider for video extraction service factory
final videoExtractionServiceProvider = Provider<VideoExtractionFactory>((ref) {
  return VideoExtractionFactory();
});

/// Provider for video download service
final videoDownloadServiceProvider = Provider<VideoDownloadService>((ref) {
  return VideoDownloadService();
});

/// Provider for video repository implementation
final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  final downloadService = ref.watch(videoDownloadServiceProvider);
  return VideoRepositoryImpl(downloadService);
});

/// Provider for video use case
final videoUseCaseProvider = Provider<VideoUseCase>((ref) {
  final videoRepository = ref.watch(videoRepositoryProvider);
  final userRepository = ref.watch(userRepositoryProvider);
  return VideoUseCase(videoRepository, userRepository);
});

/// Provider for current video extraction state
final videoExtractionStateProvider = StateProvider<VideoExtractionState>((ref) {
  return const VideoExtractionState.initial();
});

/// Provider for video download queue
final downloadQueueProvider =
    StateNotifierProvider<DownloadQueueNotifier, List<DownloadItem>>((ref) {
      final downloadService = ref.watch(videoDownloadServiceProvider);
      return DownloadQueueNotifier(downloadService);
    });

/// State for video extraction
class VideoExtractionState {
  final bool isLoading;
  final VideoInfo? videoInfo;
  final String? error;

  const VideoExtractionState({
    required this.isLoading,
    this.videoInfo,
    this.error,
  });

  const VideoExtractionState.initial() : this(isLoading: false);
  const VideoExtractionState.loading() : this(isLoading: true);
  const VideoExtractionState.success(VideoInfo videoInfo)
    : this(isLoading: false, videoInfo: videoInfo);
  const VideoExtractionState.error(String error)
    : this(isLoading: false, error: error);

  VideoExtractionState copyWith({
    bool? isLoading,
    VideoInfo? videoInfo,
    String? error,
  }) {
    return VideoExtractionState(
      isLoading: isLoading ?? this.isLoading,
      videoInfo: videoInfo ?? this.videoInfo,
      error: error ?? this.error,
    );
  }
}

/// Notifier for managing download queue
class DownloadQueueNotifier extends StateNotifier<List<DownloadItem>> {
  final VideoDownloadService _downloadService;

  DownloadQueueNotifier(this._downloadService) : super([]);

  /// Start a new download
  Future<void> startDownload({
    required VideoInfo videoInfo,
    required VideoQuality selectedQuality,
    required String downloadPath,
    required bool removeWatermark,
    DownloadOptions? options,
  }) async {
    try {
      final downloadStream = _downloadService.downloadVideo(
        videoInfo: videoInfo,
        selectedQuality: selectedQuality,
        downloadPath: downloadPath,
        removeWatermark: removeWatermark,
        options: options,
      );

      downloadStream.listen(
        (downloadItem) {
          _updateDownloadItem(downloadItem);
        },
        onError: (error) {
          // Handle download error
          developer.log('Download error: $error', name: 'VideoProvider');
        },
        onDone: () {
          // Download completed or cancelled
          _refreshQueue();
        },
      );

      _refreshQueue();
    } catch (e) {
      developer.log('Failed to start download: $e', name: 'VideoProvider');
    }
  }

  /// Cancel a download
  Future<void> cancelDownload(String downloadId) async {
    try {
      await _downloadService.cancelDownload(downloadId);
      _refreshQueue();
    } catch (e) {
      developer.log('Failed to cancel download: $e', name: 'VideoProvider');
    }
  }

  /// Refresh the download queue
  void _refreshQueue() {
    final activeDownloads = _downloadService.getActiveDownloads();
    state = activeDownloads;
  }

  /// Update a specific download item in the queue
  void _updateDownloadItem(DownloadItem updatedItem) {
    state = state.map((item) {
      return item.id == updatedItem.id ? updatedItem : item;
    }).toList();
  }
}
