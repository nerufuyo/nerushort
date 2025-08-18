import 'package:flutter_test/flutter_test.dart';
import 'package:nerushort/domain/entities/download_item.dart';
import 'package:nerushort/domain/entities/video_info.dart';

void main() {
  group('DownloadItem Entity Tests', () {
    late VideoInfo testVideoInfo;
    late VideoQuality testQuality;
    late DownloadItem testDownloadItem;

    setUp(() {
      testQuality = const VideoQuality(
        label: '1080p',
        width: 1920,
        height: 1080,
        bitrate: 4000,
        format: 'mp4',
        fileSize: 83886080, // 80MB in bytes
        downloadUrl: 'https://example.com/video_1080p.mp4',
      );

      testVideoInfo = VideoInfo(
        id: 'test_video_123',
        title: 'Test Video Title',
        description: 'Test description',
        thumbnailUrl: 'https://example.com/thumbnail.jpg',
        platform: 'YouTube',
        originalUrl: 'https://youtube.com/watch?v=test123',
        duration: const Duration(minutes: 5, seconds: 30),
        availableQualities: [testQuality],
        tags: ['test'],
        hasWatermark: false,
        type: VideoType.video,
      );

      testDownloadItem = DownloadItem.create(
        videoInfo: testVideoInfo,
        selectedQuality: testQuality,
        downloadPath: '/downloads/test_video.mp4',
        removeWatermark: false,
      );
    });

    test('should create DownloadItem with factory constructor', () {
      expect(testDownloadItem.id, isNotEmpty);
      expect(testDownloadItem.videoInfo, equals(testVideoInfo));
      expect(testDownloadItem.selectedQuality, equals(testQuality));
      expect(
        testDownloadItem.downloadPath,
        equals('/downloads/test_video.mp4'),
      );
      expect(testDownloadItem.status, equals(DownloadStatus.pending));
      expect(testDownloadItem.progress, equals(0.0));
      expect(testDownloadItem.downloadedBytes, equals(0));
      expect(testDownloadItem.totalBytes, equals(testQuality.fileSize));
      expect(testDownloadItem.removeWatermark, isFalse);
    });

    test('should create DownloadItem with custom options', () {
      final customOptions = DownloadOptions.defaultOptions().copyWith(
        enableNotifications: false,
        requireWifi: true,
      );

      final downloadWithOptions = DownloadItem.create(
        videoInfo: testVideoInfo,
        selectedQuality: testQuality,
        downloadPath: '/downloads/test_video.mp4',
        removeWatermark: true,
        options: customOptions,
      );

      expect(downloadWithOptions.options.enableNotifications, isFalse);
      expect(downloadWithOptions.options.requireWifi, isTrue);
      expect(downloadWithOptions.removeWatermark, isTrue);
    });

    test('should handle download status checks correctly', () {
      expect(testDownloadItem.isActive, isFalse);
      expect(testDownloadItem.isCompleted, isFalse);
      expect(testDownloadItem.isFailed, isFalse);
      expect(testDownloadItem.canRetry, isFalse);
      expect(testDownloadItem.canCancel, isTrue);

      // Test downloading status
      final downloadingItem = testDownloadItem.copyWith(
        status: DownloadStatus.downloading,
      );
      expect(downloadingItem.isActive, isTrue);
      expect(downloadingItem.canCancel, isTrue);

      // Test completed status
      final completedItem = testDownloadItem.copyWith(
        status: DownloadStatus.completed,
        progress: 1.0,
      );
      expect(completedItem.isCompleted, isTrue);
      expect(completedItem.isActive, isFalse);
      expect(completedItem.canCancel, isFalse);

      // Test failed status
      final failedItem = testDownloadItem.copyWith(
        status: DownloadStatus.failed,
        errorMessage: 'Network error',
      );
      expect(failedItem.isFailed, isTrue);
      expect(failedItem.canRetry, isTrue);
      expect(failedItem.canCancel, isFalse);
    });

    test('should calculate progress percentage correctly', () {
      expect(testDownloadItem.progressPercentage, equals(0.0));

      final halfwayItem = testDownloadItem.copyWith(progress: 0.5);
      expect(halfwayItem.progressPercentage, equals(50.0));

      final completeItem = testDownloadItem.copyWith(progress: 1.0);
      expect(completeItem.progressPercentage, equals(100.0));
    });

    test('should format download speed correctly', () {
      // Test bytes per second
      final slowItem = testDownloadItem.copyWith(downloadSpeed: 500);
      expect(slowItem.formattedSpeed, equals('500 B/s'));

      // Test kilobytes per second
      final mediumItem = testDownloadItem.copyWith(
        downloadSpeed: 1536,
      ); // 1.5 KB/s
      expect(mediumItem.formattedSpeed, equals('1.5 KB/s'));

      // Test megabytes per second
      final fastItem = testDownloadItem.copyWith(
        downloadSpeed: 2097152,
      ); // 2 MB/s
      expect(fastItem.formattedSpeed, equals('2.0 MB/s'));
    });

    test('should format progress correctly', () {
      final partialItem = testDownloadItem.copyWith(
        downloadedBytes: 41943040, // 40MB
        totalBytes: 83886080, // 80MB
      );
      expect(partialItem.formattedProgress, equals('40.0 MB / 80.0 MB'));

      final smallFileItem = testDownloadItem.copyWith(
        downloadedBytes: 512,
        totalBytes: 1024,
      );
      expect(smallFileItem.formattedProgress, equals('512 B / 1.0 KB'));
    });

    test('should format time remaining correctly', () {
      // Test no time remaining
      expect(testDownloadItem.formattedTimeRemaining, equals('--:--'));

      // Test seconds only
      final shortTimeItem = testDownloadItem.copyWith(
        timeRemaining: const Duration(seconds: 45),
      );
      expect(shortTimeItem.formattedTimeRemaining, equals('0:45'));

      // Test minutes and seconds
      final mediumTimeItem = testDownloadItem.copyWith(
        timeRemaining: const Duration(minutes: 2, seconds: 30),
      );
      expect(mediumTimeItem.formattedTimeRemaining, equals('2:30'));

      // Test single digit seconds
      final singleDigitItem = testDownloadItem.copyWith(
        timeRemaining: const Duration(minutes: 1, seconds: 5),
      );
      expect(singleDigitItem.formattedTimeRemaining, equals('1:05'));
    });

    test('should copy with new values correctly', () {
      final updatedItem = testDownloadItem.copyWith(
        status: DownloadStatus.downloading,
        progress: 0.75,
        downloadedBytes: 62914560, // 60MB
        downloadSpeed: 1048576, // 1MB/s
        startedAt: DateTime.now(),
      );

      expect(updatedItem.status, equals(DownloadStatus.downloading));
      expect(updatedItem.progress, equals(0.75));
      expect(updatedItem.downloadedBytes, equals(62914560));
      expect(updatedItem.downloadSpeed, equals(1048576));
      expect(updatedItem.startedAt, isNotNull);
      expect(updatedItem.id, equals(testDownloadItem.id)); // Unchanged
      expect(
        updatedItem.videoInfo,
        equals(testDownloadItem.videoInfo),
      ); // Unchanged
    });

    test('should handle processing status correctly', () {
      final processingItem = testDownloadItem.copyWith(
        status: DownloadStatus.processing,
        progress: 1.0,
        downloadedBytes: testQuality.fileSize,
      );

      expect(processingItem.isActive, isTrue);
      expect(processingItem.isCompleted, isFalse);
      expect(processingItem.canCancel, isFalse);
    });

    test('should validate equality and hashCode', () {
      final sameIdItem = testDownloadItem.copyWith(
        status: DownloadStatus.downloading,
        progress: 0.5,
      );

      expect(testDownloadItem, equals(sameIdItem)); // Same ID
      expect(testDownloadItem.hashCode, equals(sameIdItem.hashCode));

      // Create a new item with a manually different ID to test inequality
      final differentItem = DownloadItem(
        id: 'different_id_123',
        videoInfo: testVideoInfo,
        selectedQuality: testQuality,
        downloadPath: '/downloads/different.mp4',
        status: DownloadStatus.pending,
        progress: 0.0,
        downloadedBytes: 0,
        totalBytes: testQuality.fileSize,
        downloadSpeed: 0.0,
        createdAt: DateTime.now(),
        removeWatermark: false,
        options: DownloadOptions.defaultOptions(),
      );

      expect(
        testDownloadItem.id,
        isNot(equals(differentItem.id)),
      ); // Different ID
      expect(
        testDownloadItem,
        isNot(equals(differentItem)),
      ); // Different objects
    });

    test('should handle error states correctly', () {
      final errorItem = testDownloadItem.copyWith(
        status: DownloadStatus.failed,
        errorMessage: 'Connection timeout',
      );

      expect(errorItem.isFailed, isTrue);
      expect(errorItem.errorMessage, equals('Connection timeout'));
      expect(errorItem.canRetry, isTrue);
    });

    test('should handle timestamps correctly', () {
      final now = DateTime.now();
      final timedItem = testDownloadItem.copyWith(
        startedAt: now.subtract(const Duration(minutes: 5)),
        completedAt: now,
      );

      expect(timedItem.startedAt, isNotNull);
      expect(timedItem.completedAt, isNotNull);
      expect(timedItem.completedAt!.isAfter(timedItem.startedAt!), isTrue);
    });

    test('should handle watermark removal setting', () {
      final watermarkItem = testDownloadItem.copyWith(removeWatermark: true);
      expect(watermarkItem.removeWatermark, isTrue);

      final noWatermarkItem = testDownloadItem.copyWith(removeWatermark: false);
      expect(noWatermarkItem.removeWatermark, isFalse);
    });
  });

  group('DownloadStatus Extension Tests', () {
    test('should provide correct display names', () {
      expect(DownloadStatus.pending.displayName, equals('Pending'));
      expect(DownloadStatus.downloading.displayName, equals('Downloading'));
      expect(DownloadStatus.processing.displayName, equals('Processing'));
      expect(DownloadStatus.paused.displayName, equals('Paused'));
      expect(DownloadStatus.completed.displayName, equals('Completed'));
      expect(DownloadStatus.failed.displayName, equals('Failed'));
      expect(DownloadStatus.cancelled.displayName, equals('Cancelled'));
    });

    test('should determine active status correctly', () {
      expect(DownloadStatus.downloading.isActive, isTrue);
      expect(DownloadStatus.processing.isActive, isTrue);
      expect(DownloadStatus.pending.isActive, isFalse);
      expect(DownloadStatus.paused.isActive, isFalse);
      expect(DownloadStatus.completed.isActive, isFalse);
      expect(DownloadStatus.failed.isActive, isFalse);
      expect(DownloadStatus.cancelled.isActive, isFalse);
    });

    test('should determine completion status correctly', () {
      expect(DownloadStatus.completed.isCompleted, isTrue);
      expect(DownloadStatus.downloading.isCompleted, isFalse);
      expect(DownloadStatus.processing.isCompleted, isFalse);
      expect(DownloadStatus.failed.isCompleted, isFalse);
    });

    test('should determine failed status correctly', () {
      expect(DownloadStatus.failed.isFailed, isTrue);
      expect(DownloadStatus.completed.isFailed, isFalse);
      expect(DownloadStatus.downloading.isFailed, isFalse);
      expect(DownloadStatus.cancelled.isFailed, isFalse);
    });
  });

  group('DownloadOptions Tests', () {
    test('should create default options correctly', () {
      final defaultOptions = DownloadOptions.defaultOptions();

      expect(defaultOptions.enableNotifications, isTrue);
      expect(defaultOptions.enableRetry, isTrue);
      expect(defaultOptions.maxRetryAttempts, equals(3));
      expect(defaultOptions.requireWifi, isFalse);
      expect(defaultOptions.enableBackgroundDownload, isTrue);
      expect(defaultOptions.customFileName, equals(''));
    });

    test('should copy with new values correctly', () {
      final defaultOptions = DownloadOptions.defaultOptions();
      final customOptions = defaultOptions.copyWith(
        enableNotifications: false,
        maxRetryAttempts: 5,
        requireWifi: true,
        customFileName: 'my_video.mp4',
      );

      expect(customOptions.enableNotifications, isFalse);
      expect(customOptions.maxRetryAttempts, equals(5));
      expect(customOptions.requireWifi, isTrue);
      expect(customOptions.customFileName, equals('my_video.mp4'));
      // Unchanged values
      expect(customOptions.enableRetry, isTrue);
      expect(customOptions.enableBackgroundDownload, isTrue);
    });

    test('should handle all options variations', () {
      const restrictiveOptions = DownloadOptions(
        enableNotifications: false,
        enableRetry: false,
        maxRetryAttempts: 0,
        requireWifi: true,
        enableBackgroundDownload: false,
        customFileName: 'custom_name.mp4',
      );

      expect(restrictiveOptions.enableNotifications, isFalse);
      expect(restrictiveOptions.enableRetry, isFalse);
      expect(restrictiveOptions.maxRetryAttempts, equals(0));
      expect(restrictiveOptions.requireWifi, isTrue);
      expect(restrictiveOptions.enableBackgroundDownload, isFalse);
      expect(restrictiveOptions.customFileName, equals('custom_name.mp4'));
    });
  });
}
