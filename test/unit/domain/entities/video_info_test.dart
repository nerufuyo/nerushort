import 'package:flutter_test/flutter_test.dart';
import 'package:nerushort/domain/entities/video_info.dart';

void main() {
  group('VideoInfo Entity Tests', () {
    late VideoInfo testVideoInfo;
    late List<VideoQuality> testQualities;

    setUp(() {
      testQualities = [
        const VideoQuality(
          label: '720p',
          width: 1280,
          height: 720,
          bitrate: 2500,
          format: 'mp4',
          fileSize: 52428800, // 50MB in bytes
          downloadUrl: 'https://example.com/video_720p.mp4',
        ),
        const VideoQuality(
          label: '1080p',
          width: 1920,
          height: 1080,
          bitrate: 4000,
          format: 'mp4',
          fileSize: 83886080, // 80MB in bytes
          downloadUrl: 'https://example.com/video_1080p.mp4',
        ),
      ];

      testVideoInfo = VideoInfo(
        id: 'test_video_123',
        title: 'Test Video Title',
        description: 'This is a test video description',
        thumbnailUrl: 'https://example.com/thumbnail.jpg',
        platform: 'YouTube',
        originalUrl: 'https://youtube.com/watch?v=test123',
        duration: const Duration(minutes: 5, seconds: 30),
        viewCount: 1000000,
        channelName: 'Test Channel',
        publishedAt: DateTime(2024, 1, 15),
        availableQualities: testQualities,
        tags: ['test', 'video', 'demo'],
        hasWatermark: false,
        type: VideoType.video,
      );
    });

    test('should create VideoInfo with all required fields', () {
      expect(testVideoInfo.id, equals('test_video_123'));
      expect(testVideoInfo.title, equals('Test Video Title'));
      expect(testVideoInfo.platform, equals('YouTube'));
      expect(
        testVideoInfo.originalUrl,
        equals('https://youtube.com/watch?v=test123'),
      );
      expect(
        testVideoInfo.duration,
        equals(const Duration(minutes: 5, seconds: 30)),
      );
      expect(testVideoInfo.type, equals(VideoType.video));
      expect(testVideoInfo.hasWatermark, isFalse);
    });

    test('should have correct available qualities', () {
      expect(testVideoInfo.availableQualities, hasLength(2));
      expect(testVideoInfo.availableQualities.first.label, equals('720p'));
      expect(testVideoInfo.availableQualities.last.label, equals('1080p'));
    });

    test('should get best quality correctly', () {
      final bestQuality = testVideoInfo.bestQuality;
      expect(bestQuality, isNotNull);
      expect(bestQuality!.label, equals('1080p'));
      expect(bestQuality.height, equals(1080));
    });

    test('should get quality by preference', () {
      final preferredQuality = testVideoInfo.getQualityByPreference('720p');
      expect(preferredQuality, isNotNull);
      expect(preferredQuality!.label, equals('720p'));

      // Test fallback to best quality
      final nonExistentQuality = testVideoInfo.getQualityByPreference('4K');
      expect(nonExistentQuality, isNotNull);
      expect(
        nonExistentQuality!.label,
        equals('1080p'),
      ); // Should return best quality
    });

    test('should check HD quality availability correctly', () {
      expect(testVideoInfo.hasHdQuality, isTrue);

      // Test with no HD qualities
      final sdVideo = testVideoInfo.copyWith(
        availableQualities: [
          const VideoQuality(
            label: '480p',
            width: 640,
            height: 480,
            bitrate: 1000,
            format: 'mp4',
            fileSize: 20971520, // 20MB
            downloadUrl: 'https://example.com/video_480p.mp4',
          ),
        ],
      );
      expect(sdVideo.hasHdQuality, isFalse);
    });

    test('should format duration correctly', () {
      // Test duration formatting
      const shortDuration = Duration(seconds: 45);
      const mediumDuration = Duration(minutes: 2, seconds: 30);
      const longDuration = Duration(hours: 1, minutes: 30, seconds: 15);

      expect(shortDuration.inSeconds, equals(45));
      expect(mediumDuration.inSeconds, equals(150));
      expect(longDuration.inSeconds, equals(5415));
    });

    test('should handle view count correctly', () {
      expect(testVideoInfo.viewCount, equals(1000000));

      // Test different view count scenarios
      final lowViewVideo = testVideoInfo.copyWith(viewCount: 999);
      final highViewVideo = testVideoInfo.copyWith(viewCount: 1500000);

      expect(lowViewVideo.viewCount, equals(999));
      expect(highViewVideo.viewCount, equals(1500000));
    });

    test('should validate required fields are not empty', () {
      expect(testVideoInfo.id, isNotEmpty);
      expect(testVideoInfo.title, isNotEmpty);
      expect(testVideoInfo.originalUrl, isNotEmpty);
      expect(testVideoInfo.platform, isNotEmpty);
      expect(testVideoInfo.description, isNotEmpty);
      expect(testVideoInfo.thumbnailUrl, isNotEmpty);
    });

    test('should handle optional fields correctly', () {
      final minimalVideo = VideoInfo(
        id: 'minimal_video',
        title: 'Minimal Video',
        description: 'Minimal description',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        platform: 'TikTok',
        originalUrl: 'https://tiktok.com/@user/video/123',
        duration: const Duration(seconds: 30),
        availableQualities: [testQualities.first],
        tags: [],
        hasWatermark: true,
        type: VideoType.short,
        // Optional fields not provided
        channelName: null,
        channelUrl: null,
        viewCount: null,
        publishedAt: null,
      );

      expect(minimalVideo.channelName, isNull);
      expect(minimalVideo.channelUrl, isNull);
      expect(minimalVideo.viewCount, isNull);
      expect(minimalVideo.publishedAt, isNull);
      expect(minimalVideo.tags, isEmpty);
    });

    test('should copy with new values correctly', () {
      final updatedVideo = testVideoInfo.copyWith(
        title: 'Updated Title',
        viewCount: 2000000,
        hasWatermark: true,
      );

      expect(updatedVideo.title, equals('Updated Title'));
      expect(updatedVideo.viewCount, equals(2000000));
      expect(updatedVideo.hasWatermark, isTrue);
      expect(updatedVideo.id, equals(testVideoInfo.id)); // Unchanged
      expect(
        updatedVideo.platform,
        equals(testVideoInfo.platform),
      ); // Unchanged
    });

    test('should handle different platforms correctly', () {
      final platforms = [
        'YouTube',
        'TikTok',
        'Instagram',
        'Reddit',
        'Twitter',
        'Facebook',
      ];

      for (final platform in platforms) {
        final platformVideo = testVideoInfo.copyWith(platform: platform);
        expect(platformVideo.platform, equals(platform));
      }
    });

    test('should handle different video types correctly', () {
      for (final type in VideoType.values) {
        final typeVideo = testVideoInfo.copyWith(type: type);
        expect(typeVideo.type, equals(type));
        expect(typeVideo.type.displayName, isNotEmpty);
      }
    });

    test('should handle edge cases for duration', () {
      // Very short video
      final shortVideo = testVideoInfo.copyWith(
        duration: const Duration(seconds: 1),
      );
      expect(shortVideo.duration.inSeconds, equals(1));

      // Very long video
      final longVideo = testVideoInfo.copyWith(
        duration: const Duration(hours: 10, minutes: 30, seconds: 45),
      );
      expect(longVideo.duration.inHours, equals(10));
      expect(longVideo.duration.inMinutes, equals(630));
    });

    test('should validate URL format for different platforms', () {
      final urlPatterns = {
        'YouTube': 'https://youtube.com/watch?v=test123',
        'TikTok': 'https://tiktok.com/@user/video/123',
        'Instagram': 'https://instagram.com/p/ABC123/',
        'Reddit': 'https://reddit.com/r/videos/comments/abc123/',
      };

      for (final entry in urlPatterns.entries) {
        final platformVideo = testVideoInfo.copyWith(
          platform: entry.key,
          originalUrl: entry.value,
        );

        expect(platformVideo.platform, equals(entry.key));
        expect(platformVideo.originalUrl, equals(entry.value));
        expect(platformVideo.originalUrl, contains('https://'));
      }
    });

    test('should handle tags correctly', () {
      expect(testVideoInfo.tags, isNotNull);
      expect(testVideoInfo.tags, hasLength(3));
      expect(testVideoInfo.tags, containsAll(['test', 'video', 'demo']));

      final videoWithoutTags = testVideoInfo.copyWith(tags: []);
      expect(videoWithoutTags.tags, isEmpty);

      final videoWithManyTags = testVideoInfo.copyWith(
        tags: ['tag1', 'tag2', 'tag3', 'tag4', 'tag5'],
      );
      expect(videoWithManyTags.tags, hasLength(5));
    });

    test('should validate equality and hashCode', () {
      final identicalVideo = VideoInfo(
        id: testVideoInfo.id,
        title: testVideoInfo.title,
        description: testVideoInfo.description,
        thumbnailUrl: testVideoInfo.thumbnailUrl,
        platform: testVideoInfo.platform,
        originalUrl: testVideoInfo.originalUrl,
        duration: testVideoInfo.duration,
        viewCount: testVideoInfo.viewCount,
        channelName: testVideoInfo.channelName,
        publishedAt: testVideoInfo.publishedAt,
        availableQualities: testVideoInfo.availableQualities,
        tags: testVideoInfo.tags,
        hasWatermark: testVideoInfo.hasWatermark,
        type: testVideoInfo.type,
      );

      expect(testVideoInfo, equals(identicalVideo));
      expect(testVideoInfo.hashCode, equals(identicalVideo.hashCode));

      final differentVideo = testVideoInfo.copyWith(id: 'different_id');
      expect(testVideoInfo, isNot(equals(differentVideo)));
    });

    test('should handle quality selection scenarios', () {
      expect(testVideoInfo.availableQualities, isNotEmpty);

      // Test getting best quality
      final bestQuality = testVideoInfo.bestQuality;
      expect(bestQuality, isNotNull);
      expect(bestQuality!.label, equals('1080p'));
      expect(bestQuality.height, equals(1080));

      // Test getting lowest quality
      final lowestQuality = testVideoInfo.availableQualities.reduce(
        (a, b) => a.height < b.height ? a : b,
      );
      expect(lowestQuality.label, equals('720p'));
      expect(lowestQuality.height, equals(720));
    });

    test('should handle watermark property correctly', () {
      expect(testVideoInfo.hasWatermark, isFalse);

      final watermarkedVideo = testVideoInfo.copyWith(hasWatermark: true);
      expect(watermarkedVideo.hasWatermark, isTrue);
    });

    test('should support video editing based on type', () {
      expect(testVideoInfo.type.supportsEditing, isTrue);

      final slideshow = testVideoInfo.copyWith(type: VideoType.slideshow);
      expect(slideshow.type.supportsEditing, isFalse);

      final story = testVideoInfo.copyWith(type: VideoType.story);
      expect(story.type.supportsEditing, isFalse);
    });
  });

  group('VideoQuality Entity Tests', () {
    late VideoQuality testQuality;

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
    });

    test('should create VideoQuality with all required fields', () {
      expect(testQuality.label, equals('1080p'));
      expect(testQuality.width, equals(1920));
      expect(testQuality.height, equals(1080));
      expect(testQuality.bitrate, equals(4000));
      expect(testQuality.format, equals('mp4'));
      expect(testQuality.fileSize, equals(83886080));
      expect(testQuality.downloadUrl, isNotEmpty);
    });

    test('should calculate quality score correctly', () {
      expect(testQuality.qualityScore, equals(1920 * 1080));

      const lowerQuality = VideoQuality(
        label: '720p',
        width: 1280,
        height: 720,
        bitrate: 2500,
        format: 'mp4',
        fileSize: 52428800,
        downloadUrl: 'https://example.com/video_720p.mp4',
      );

      expect(lowerQuality.qualityScore, equals(1280 * 720));
      expect(testQuality.qualityScore, greaterThan(lowerQuality.qualityScore));
    });

    test('should identify HD and Full HD correctly', () {
      expect(testQuality.isHd, isTrue);
      expect(testQuality.isFullHd, isTrue);

      const sdQuality = VideoQuality(
        label: '480p',
        width: 640,
        height: 480,
        bitrate: 1000,
        format: 'mp4',
        fileSize: 20971520,
        downloadUrl: 'https://example.com/video_480p.mp4',
      );

      expect(sdQuality.isHd, isFalse);
      expect(sdQuality.isFullHd, isFalse);

      const hdQuality = VideoQuality(
        label: '720p',
        width: 1280,
        height: 720,
        bitrate: 2500,
        format: 'mp4',
        fileSize: 52428800,
        downloadUrl: 'https://example.com/video_720p.mp4',
      );

      expect(hdQuality.isHd, isTrue);
      expect(hdQuality.isFullHd, isFalse);
    });

    test('should format file size correctly', () {
      // Test different file sizes
      const smallFile = VideoQuality(
        label: '240p',
        width: 320,
        height: 240,
        bitrate: 500,
        format: 'mp4',
        fileSize: 500, // 500 bytes
        downloadUrl: 'https://example.com/small.mp4',
      );
      expect(smallFile.fileSizeFormatted, equals('500 B'));

      const kbFile = VideoQuality(
        label: '360p',
        width: 640,
        height: 360,
        bitrate: 800,
        format: 'mp4',
        fileSize: 5120, // 5 KB
        downloadUrl: 'https://example.com/kb.mp4',
      );
      expect(kbFile.fileSizeFormatted, equals('5.0 KB'));

      expect(testQuality.fileSizeFormatted, equals('80.0 MB'));

      const gbFile = VideoQuality(
        label: '4K',
        width: 3840,
        height: 2160,
        bitrate: 15000,
        format: 'mp4',
        fileSize: 2147483648, // 2 GB
        downloadUrl: 'https://example.com/4k.mp4',
      );
      expect(gbFile.fileSizeFormatted, equals('2.0 GB'));
    });

    test('should copy with new values correctly', () {
      final updatedQuality = testQuality.copyWith(
        label: '1080p HD',
        bitrate: 5000,
      );

      expect(updatedQuality.label, equals('1080p HD'));
      expect(updatedQuality.bitrate, equals(5000));
      expect(updatedQuality.width, equals(testQuality.width)); // Unchanged
      expect(updatedQuality.height, equals(testQuality.height)); // Unchanged
    });

    test('should validate equality and hashCode', () {
      final identicalQuality = VideoQuality(
        label: testQuality.label,
        width: testQuality.width,
        height: testQuality.height,
        bitrate: testQuality.bitrate,
        format: testQuality.format,
        fileSize: testQuality.fileSize,
        downloadUrl: testQuality.downloadUrl,
      );

      expect(testQuality, equals(identicalQuality));
      expect(testQuality.hashCode, equals(identicalQuality.hashCode));

      final differentQuality = testQuality.copyWith(label: '720p');
      expect(testQuality, isNot(equals(differentQuality)));
    });

    test('should handle different video formats', () {
      const webmQuality = VideoQuality(
        label: '1080p',
        width: 1920,
        height: 1080,
        bitrate: 3500,
        format: 'webm',
        fileSize: 70000000,
        downloadUrl: 'https://example.com/video.webm',
      );

      expect(webmQuality.format, equals('webm'));
      expect(webmQuality.isFullHd, isTrue);
    });
  });

  group('VideoType Extension Tests', () {
    test('should provide correct display names', () {
      expect(VideoType.video.displayName, equals('Video'));
      expect(VideoType.slideshow.displayName, equals('Slideshow'));
      expect(VideoType.reel.displayName, equals('Reel'));
      expect(VideoType.short.displayName, equals('Short'));
      expect(VideoType.story.displayName, equals('Story'));
    });

    test('should determine editing support correctly', () {
      expect(VideoType.video.supportsEditing, isTrue);
      expect(VideoType.reel.supportsEditing, isTrue);
      expect(VideoType.short.supportsEditing, isTrue);
      expect(VideoType.slideshow.supportsEditing, isFalse);
      expect(VideoType.story.supportsEditing, isFalse);
    });
  });
}
