import 'dart:async';
import '../../domain/entities/video_info.dart';
import '../../domain/entities/download_item.dart';
import '../../core/errors/app_error.dart';

/// Service for managing video downloads with progress tracking
/// Following SRP - single responsibility for download management
class VideoDownloadService {
  final Map<String, StreamController<DownloadItem>> _downloadControllers = {};
  final Map<String, DownloadItem> _activeDownloads = {};

  /// Start video download with progress tracking
  Stream<DownloadItem> downloadVideo({
    required VideoInfo videoInfo,
    required VideoQuality selectedQuality,
    required String downloadPath,
    required bool removeWatermark,
    DownloadOptions? options,
  }) {
    final controller = StreamController<DownloadItem>();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _downloadControllers[id] = controller;

    // Create download item using factory method
    final downloadItem = DownloadItem.create(
      videoInfo: videoInfo,
      selectedQuality: selectedQuality,
      downloadPath: downloadPath,
      removeWatermark: removeWatermark,
      options: options,
    );

    _activeDownloads[id] = downloadItem;

    // Start async download
    _performDownload(downloadItem)
        .then((_) {
          _downloadControllers.remove(id);
          _activeDownloads.remove(id);
        })
        .catchError((error) {
          controller.addError(error);
          _downloadControllers.remove(id);
          _activeDownloads.remove(id);
        });

    return controller.stream;
  }

  /// Cancel active download
  Future<bool> cancelDownload(String downloadId) async {
    if (!_activeDownloads.containsKey(downloadId)) {
      return false;
    }

    final item = _activeDownloads[downloadId]!;
    if (!item.canCancel) {
      return false;
    }

    // Update status to cancelled
    final cancelledItem = item.copyWith(status: DownloadStatus.cancelled);

    _downloadControllers[downloadId]?.add(cancelledItem);
    _downloadControllers[downloadId]?.close();
    _downloadControllers.remove(downloadId);
    _activeDownloads.remove(downloadId);

    return true;
  }

  /// Get all active downloads
  List<DownloadItem> getActiveDownloads() {
    return _activeDownloads.values.toList();
  }

  /// Check if download is active
  bool isDownloadActive(String downloadId) {
    return _activeDownloads.containsKey(downloadId);
  }

  /// Private method to perform actual download
  Future<void> _performDownload(DownloadItem item) async {
    final controller = _downloadControllers[item.id];
    if (controller == null) return;

    try {
      // Update status to downloading
      var currentItem = item.copyWith(
        status: DownloadStatus.downloading,
        startedAt: DateTime.now(),
      );
      controller.add(currentItem);

      // Simulate download progress
      for (int i = 0; i <= 100; i++) {
        if (!_activeDownloads.containsKey(item.id)) {
          // Download was cancelled
          return;
        }

        await Future.delayed(const Duration(milliseconds: 50));

        final progress = i / 100.0;
        final downloadedBytes = (currentItem.totalBytes * progress).round();
        final speed = i > 0
            ? downloadedBytes / (i * 0.05)
            : 0.0; // bytes per second

        currentItem = currentItem.copyWith(
          progress: progress,
          downloadedBytes: downloadedBytes,
          downloadSpeed: speed,
        );

        controller.add(currentItem);
      }

      // Update status to processing if watermark removal is needed
      if (item.removeWatermark) {
        currentItem = currentItem.copyWith(status: DownloadStatus.processing);
        controller.add(currentItem);

        // Simulate processing time
        await Future.delayed(const Duration(seconds: 2));
      }

      // Complete download
      final completedItem = currentItem.copyWith(
        status: DownloadStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      controller.add(completedItem);
      controller.close();
    } catch (e) {
      final failedItem = item.copyWith(
        status: DownloadStatus.failed,
        errorMessage: e.toString(),
      );
      controller.add(failedItem);
      controller.close();
      throw DownloadError(
        message: 'Download failed: ${e.toString()}',
        url: item.videoInfo.originalUrl,
        code: 'DOWNLOAD_FAILED',
      );
    }
  }

  /// Dispose all active downloads
  void dispose() {
    for (final controller in _downloadControllers.values) {
      controller.close();
    }
    _downloadControllers.clear();
    _activeDownloads.clear();
  }
}
