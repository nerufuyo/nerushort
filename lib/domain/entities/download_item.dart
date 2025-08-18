import 'video_info.dart';

/// Download item entity representing download state and progress
/// Following Clean Architecture principles
class DownloadItem {
  final String id;
  final VideoInfo videoInfo;
  final VideoQuality selectedQuality;
  final String downloadPath;
  final DownloadStatus status;
  final double progress; // 0.0 to 1.0
  final int downloadedBytes;
  final int totalBytes;
  final double downloadSpeed; // bytes per second
  final Duration? timeRemaining;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? errorMessage;
  final bool removeWatermark;
  final DownloadOptions options;

  const DownloadItem({
    required this.id,
    required this.videoInfo,
    required this.selectedQuality,
    required this.downloadPath,
    required this.status,
    required this.progress,
    required this.downloadedBytes,
    required this.totalBytes,
    required this.downloadSpeed,
    this.timeRemaining,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.errorMessage,
    required this.removeWatermark,
    required this.options,
  });

  /// Create new download item
  factory DownloadItem.create({
    required VideoInfo videoInfo,
    required VideoQuality selectedQuality,
    required String downloadPath,
    required bool removeWatermark,
    DownloadOptions? options,
  }) {
    return DownloadItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      videoInfo: videoInfo,
      selectedQuality: selectedQuality,
      downloadPath: downloadPath,
      status: DownloadStatus.pending,
      progress: 0.0,
      downloadedBytes: 0,
      totalBytes: selectedQuality.fileSize,
      downloadSpeed: 0.0,
      createdAt: DateTime.now(),
      removeWatermark: removeWatermark,
      options: options ?? DownloadOptions.defaultOptions(),
    );
  }

  /// Check if download is active
  bool get isActive {
    return status == DownloadStatus.downloading ||
        status == DownloadStatus.processing;
  }

  /// Check if download is completed successfully
  bool get isCompleted => status == DownloadStatus.completed;

  /// Check if download failed
  bool get isFailed => status == DownloadStatus.failed;

  /// Check if download can be retried
  bool get canRetry =>
      status == DownloadStatus.failed || status == DownloadStatus.cancelled;

  /// Check if download can be cancelled
  bool get canCancel =>
      status == DownloadStatus.pending || status == DownloadStatus.downloading;

  /// Get progress percentage
  double get progressPercentage => progress * 100;

  /// Get formatted download speed
  String get formattedSpeed {
    if (downloadSpeed < 1024) return '${downloadSpeed.toStringAsFixed(0)} B/s';
    if (downloadSpeed < 1048576)
      return '${(downloadSpeed / 1024).toStringAsFixed(1)} KB/s';
    return '${(downloadSpeed / 1048576).toStringAsFixed(1)} MB/s';
  }

  /// Get formatted file size progress
  String get formattedProgress {
    final downloaded = _formatBytes(downloadedBytes);
    final total = _formatBytes(totalBytes);
    return '$downloaded / $total';
  }

  /// Get estimated time remaining formatted
  String get formattedTimeRemaining {
    if (timeRemaining == null) return '--:--';

    final minutes = timeRemaining!.inMinutes;
    final seconds = timeRemaining!.inSeconds % 60;

    if (minutes > 0) {
      return '$minutes:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '0:${seconds.toString().padLeft(2, '0')}';
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(1)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(1)} GB';
  }

  DownloadItem copyWith({
    String? id,
    VideoInfo? videoInfo,
    VideoQuality? selectedQuality,
    String? downloadPath,
    DownloadStatus? status,
    double? progress,
    int? downloadedBytes,
    int? totalBytes,
    double? downloadSpeed,
    Duration? timeRemaining,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? errorMessage,
    bool? removeWatermark,
    DownloadOptions? options,
  }) {
    return DownloadItem(
      id: id ?? this.id,
      videoInfo: videoInfo ?? this.videoInfo,
      selectedQuality: selectedQuality ?? this.selectedQuality,
      downloadPath: downloadPath ?? this.downloadPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadSpeed: downloadSpeed ?? this.downloadSpeed,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      removeWatermark: removeWatermark ?? this.removeWatermark,
      options: options ?? this.options,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DownloadItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'DownloadItem(id: $id, status: $status, progress: ${progressPercentage.toStringAsFixed(1)}%)';
}

/// Download status enumeration
enum DownloadStatus {
  pending,
  downloading,
  processing, // Post-processing (watermark removal, format conversion)
  paused,
  completed,
  failed,
  cancelled,
}

/// Extension for DownloadStatus
extension DownloadStatusExtension on DownloadStatus {
  String get displayName {
    switch (this) {
      case DownloadStatus.pending:
        return 'Pending';
      case DownloadStatus.downloading:
        return 'Downloading';
      case DownloadStatus.processing:
        return 'Processing';
      case DownloadStatus.paused:
        return 'Paused';
      case DownloadStatus.completed:
        return 'Completed';
      case DownloadStatus.failed:
        return 'Failed';
      case DownloadStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isActive {
    return this == DownloadStatus.downloading ||
        this == DownloadStatus.processing;
  }

  bool get isCompleted => this == DownloadStatus.completed;

  bool get isFailed => this == DownloadStatus.failed;
}

/// Download options configuration
class DownloadOptions {
  final bool enableNotifications;
  final bool enableRetry;
  final int maxRetryAttempts;
  final bool requireWifi;
  final bool enableBackgroundDownload;
  final String customFileName;

  const DownloadOptions({
    required this.enableNotifications,
    required this.enableRetry,
    required this.maxRetryAttempts,
    required this.requireWifi,
    required this.enableBackgroundDownload,
    required this.customFileName,
  });

  /// Default download options (KISS - simple defaults)
  factory DownloadOptions.defaultOptions() {
    return const DownloadOptions(
      enableNotifications: true,
      enableRetry: true,
      maxRetryAttempts: 3,
      requireWifi: false,
      enableBackgroundDownload: true,
      customFileName: '',
    );
  }

  DownloadOptions copyWith({
    bool? enableNotifications,
    bool? enableRetry,
    int? maxRetryAttempts,
    bool? requireWifi,
    bool? enableBackgroundDownload,
    String? customFileName,
  }) {
    return DownloadOptions(
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableRetry: enableRetry ?? this.enableRetry,
      maxRetryAttempts: maxRetryAttempts ?? this.maxRetryAttempts,
      requireWifi: requireWifi ?? this.requireWifi,
      enableBackgroundDownload:
          enableBackgroundDownload ?? this.enableBackgroundDownload,
      customFileName: customFileName ?? this.customFileName,
    );
  }
}
