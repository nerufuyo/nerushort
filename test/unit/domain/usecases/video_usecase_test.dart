import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nerushort/domain/usecases/video_usecase.dart';
import 'package:nerushort/domain/repositories/video_repository.dart';
import 'package:nerushort/domain/repositories/user_repository.dart';
import 'package:nerushort/domain/entities/video_info.dart';
import 'package:nerushort/domain/entities/download_item.dart';
import 'package:nerushort/domain/entities/user.dart';
import 'package:nerushort/core/errors/app_error.dart';

// Mock classes
class MockVideoRepository extends Mock implements VideoRepository {}

class MockUserRepository extends Mock implements UserRepository {}

// Fake classes for mocktail fallback values
class FakeUserUsage extends Fake implements UserUsage {}

class FakeVideoInfo extends Fake implements VideoInfo {}

class FakeVideoQuality extends Fake implements VideoQuality {}

class FakeDownloadOptions extends Fake implements DownloadOptions {}

void main() {
  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(FakeUserUsage());
    registerFallbackValue(FakeVideoInfo());
    registerFallbackValue(FakeVideoQuality());
    registerFallbackValue(FakeDownloadOptions());
  });

  group('VideoUseCase Tests', () {
    late VideoUseCase videoUseCase;
    late MockVideoRepository mockVideoRepository;
    late MockUserRepository mockUserRepository;
    late VideoInfo testVideoInfo;
    late VideoQuality testQuality;
    late User testUser;
    late UserUsage testUsage;
    late UserPreferences testPreferences;

    setUp(() {
      mockVideoRepository = MockVideoRepository();
      mockUserRepository = MockUserRepository();
      videoUseCase = VideoUseCase(mockVideoRepository, mockUserRepository);

      // Test data setup
      testQuality = const VideoQuality(
        label: '1080p',
        width: 1920,
        height: 1080,
        bitrate: 4000,
        format: 'mp4',
        fileSize: 83886080,
        downloadUrl: 'https://example.com/video.mp4',
      );

      testVideoInfo = VideoInfo(
        id: 'test_video_123',
        title: 'Test Video',
        description: 'Test description',
        thumbnailUrl: 'https://example.com/thumb.jpg',
        platform: 'YouTube',
        originalUrl: 'https://youtube.com/watch?v=test123',
        duration: const Duration(minutes: 5),
        availableQualities: [testQuality],
        tags: ['test'],
        hasWatermark: false,
        type: VideoType.video,
      );

      testPreferences = UserPreferences.defaultPreferences();

      testUsage = UserUsage(
        downloadsCount: 5,
        editsCount: 2,
        downloadsRemaining: 5,
        editsRemaining: 8,
        lastResetDate: DateTime.now(),
        isTrialActive: true,
      );

      testUser = User(
        id: 'user_123',
        email: 'test@example.com',
        displayName: 'Test User',
        isPremium: false,
        createdAt: DateTime.now(),
        preferences: testPreferences,
        usage: testUsage,
      );
    });

    group('extractVideoInfo', () {
      const validUrl = 'https://youtube.com/watch?v=test123';
      const invalidUrl = 'not-a-valid-url';

      test('should extract video info successfully with valid URL', () async {
        // Arrange
        when(
          () => mockVideoRepository.isUrlSupported(validUrl),
        ).thenAnswer((_) async => true);
        when(
          () => mockVideoRepository.extractVideoInfo(validUrl),
        ).thenAnswer((_) async => testVideoInfo);

        // Act
        final result = await videoUseCase.extractVideoInfo(validUrl);

        // Assert
        expect(result, equals(testVideoInfo));
        verify(() => mockVideoRepository.isUrlSupported(validUrl)).called(1);
        verify(() => mockVideoRepository.extractVideoInfo(validUrl)).called(1);
      });

      test('should throw ValidationError for invalid URL format', () async {
        // Act & Assert
        expect(
          () => videoUseCase.extractVideoInfo(invalidUrl),
          throwsA(
            isA<ValidationError>().having(
              (e) => e.code,
              'error code',
              'INVALID_URL',
            ),
          ),
        );

        verifyNever(() => mockVideoRepository.isUrlSupported(any()));
        verifyNever(() => mockVideoRepository.extractVideoInfo(any()));
      });

      test('should throw ValidationError for unsupported platform', () async {
        // Arrange
        when(
          () => mockVideoRepository.isUrlSupported(validUrl),
        ).thenAnswer((_) async => false);

        // Act & Assert
        expect(
          () => videoUseCase.extractVideoInfo(validUrl),
          throwsA(
            isA<ValidationError>().having(
              (e) => e.code,
              'error code',
              'PLATFORM_NOT_SUPPORTED',
            ),
          ),
        );

        verify(() => mockVideoRepository.isUrlSupported(validUrl)).called(1);
        verifyNever(() => mockVideoRepository.extractVideoInfo(any()));
      });

      test(
        'should throw NetworkError when repository throws exception',
        () async {
          // Arrange
          when(
            () => mockVideoRepository.isUrlSupported(validUrl),
          ).thenAnswer((_) async => true);
          when(
            () => mockVideoRepository.extractVideoInfo(validUrl),
          ).thenThrow(Exception('Network error'));

          // Act & Assert
          expect(
            () => videoUseCase.extractVideoInfo(validUrl),
            throwsA(
              isA<NetworkError>().having(
                (e) => e.code,
                'error code',
                'EXTRACTION_FAILED',
              ),
            ),
          );
        },
      );
    });

    group('downloadVideo', () {
      const downloadPath = '/downloads/test_video.mp4';

      setUp(() {
        // Default setup for successful download
        when(
          () => mockUserRepository.getUserUsage(),
        ).thenAnswer((_) async => testUsage);
        when(
          () => mockUserRepository.getCurrentUser(),
        ).thenAnswer((_) async => testUser);
        when(
          () => mockUserRepository.updateUsage(any()),
        ).thenAnswer((_) async => testUser);
      });

      test('should download video successfully', () async {
        // Arrange
        final expectedDownloadItem = DownloadItem.create(
          videoInfo: testVideoInfo,
          selectedQuality: testQuality,
          downloadPath: downloadPath,
          removeWatermark: false,
        );

        when(
          () => mockVideoRepository.downloadVideo(
            videoInfo: testVideoInfo,
            quality: testQuality,
            downloadPath: downloadPath,
            removeWatermark: false,
            options: null,
          ),
        ).thenAnswer((_) async => expectedDownloadItem);

        // Act
        final result = await videoUseCase.downloadVideo(
          videoInfo: testVideoInfo,
          quality: testQuality,
          downloadPath: downloadPath,
        );

        // Assert
        expect(result.videoInfo, equals(testVideoInfo));
        expect(result.selectedQuality, equals(testQuality));
        expect(result.downloadPath, equals(downloadPath));

        verify(
          () => mockUserRepository.getUserUsage(),
        ).called(greaterThanOrEqualTo(1));
        verify(
          () => mockVideoRepository.downloadVideo(
            videoInfo: testVideoInfo,
            quality: testQuality,
            downloadPath: downloadPath,
            removeWatermark: false,
            options: null,
          ),
        ).called(1);
      });

      test(
        'should throw QuotaExceededError when download quota exceeded',
        () async {
          // Arrange
          when(
            () => mockUserRepository.getUserUsage(),
          ).thenAnswer((_) async => testUsage.copyWith(downloadsRemaining: 0));

          // Act & Assert
          expect(
            () => videoUseCase.downloadVideo(
              videoInfo: testVideoInfo,
              quality: testQuality,
              downloadPath: downloadPath,
            ),
            throwsA(
              isA<QuotaExceededError>().having(
                (e) => e.code,
                'error code',
                'DOWNLOAD_QUOTA_EXCEEDED',
              ),
            ),
          );

          verifyNever(
            () => mockVideoRepository.downloadVideo(
              videoInfo: any(named: 'videoInfo'),
              quality: any(named: 'quality'),
              downloadPath: any(named: 'downloadPath'),
              removeWatermark: any(named: 'removeWatermark'),
              options: any(named: 'options'),
            ),
          );
        },
      );

      test('should throw ValidationError for empty download path', () async {
        // Act & Assert
        expect(
          () => videoUseCase.downloadVideo(
            videoInfo: testVideoInfo,
            quality: testQuality,
            downloadPath: '',
          ),
          throwsA(
            isA<ValidationError>().having(
              (e) => e.code,
              'error code',
              'INVALID_DOWNLOAD_PATH',
            ),
          ),
        );
      });

      test('should handle watermark removal for premium user', () async {
        // Arrange
        final premiumUser = testUser.copyWith(isPremium: true);
        when(
          () => mockUserRepository.getCurrentUser(),
        ).thenAnswer((_) async => premiumUser);

        final expectedDownloadItem = DownloadItem.create(
          videoInfo: testVideoInfo,
          selectedQuality: testQuality,
          downloadPath: downloadPath,
          removeWatermark: true,
        );

        when(
          () => mockVideoRepository.downloadVideo(
            videoInfo: testVideoInfo,
            quality: testQuality,
            downloadPath: downloadPath,
            removeWatermark: true,
            options: null,
          ),
        ).thenAnswer((_) async => expectedDownloadItem);

        // Act
        final result = await videoUseCase.downloadVideo(
          videoInfo: testVideoInfo,
          quality: testQuality,
          downloadPath: downloadPath,
          removeWatermark: true,
        );

        // Assert
        expect(result.removeWatermark, isTrue);
        verify(() => mockUserRepository.getCurrentUser()).called(1);
      });

      test(
        'should throw QuotaExceededError for watermark removal when edit quota exceeded',
        () async {
          // Arrange
          when(
            () => mockUserRepository.getUserUsage(),
          ).thenAnswer((_) async => testUsage.copyWith(editsRemaining: 0));

          // Act & Assert
          expect(
            () => videoUseCase.downloadVideo(
              videoInfo: testVideoInfo,
              quality: testQuality,
              downloadPath: downloadPath,
              removeWatermark: true,
            ),
            throwsA(
              isA<QuotaExceededError>().having(
                (e) => e.code,
                'error code',
                'EDIT_QUOTA_EXCEEDED',
              ),
            ),
          );
        },
      );

      test(
        'should throw AuthenticationError for watermark removal when user not logged in',
        () async {
          // Arrange
          when(
            () => mockUserRepository.getCurrentUser(),
          ).thenAnswer((_) async => null);

          // Act & Assert
          expect(
            () => videoUseCase.downloadVideo(
              videoInfo: testVideoInfo,
              quality: testQuality,
              downloadPath: downloadPath,
              removeWatermark: true,
            ),
            throwsA(
              isA<AuthenticationError>().having(
                (e) => e.code,
                'error code',
                'AUTH_REQUIRED',
              ),
            ),
          );
        },
      );
    });

    group('getAvailableQualities', () {
      const validUrl = 'https://youtube.com/watch?v=test123';
      const invalidUrl = 'invalid-url';

      test('should return available qualities for valid URL', () async {
        // Arrange
        final expectedQualities = [testQuality];
        when(
          () => mockVideoRepository.extractVideoInfo(validUrl),
        ).thenAnswer((_) async => testVideoInfo);
        when(
          () => mockVideoRepository.getAvailableQualities(
            testVideoInfo.id,
            testVideoInfo.platform,
          ),
        ).thenAnswer((_) async => expectedQualities);

        // Act
        final result = await videoUseCase.getAvailableQualities(validUrl);

        // Assert
        expect(result, equals(expectedQualities));
        verify(() => mockVideoRepository.extractVideoInfo(validUrl)).called(1);
        verify(
          () => mockVideoRepository.getAvailableQualities(
            testVideoInfo.id,
            testVideoInfo.platform,
          ),
        ).called(1);
      });

      test('should throw ValidationError for invalid URL', () async {
        // Act & Assert
        expect(
          () => videoUseCase.getAvailableQualities(invalidUrl),
          throwsA(
            isA<ValidationError>().having(
              (e) => e.code,
              'error code',
              'INVALID_URL',
            ),
          ),
        );
      });
    });

    group('Download Management', () {
      const downloadId = 'download_123';

      test('should cancel download successfully', () async {
        // Arrange
        when(
          () => mockVideoRepository.cancelDownload(downloadId),
        ).thenAnswer((_) async {});

        // Act
        await videoUseCase.cancelDownload(downloadId);

        // Assert
        verify(() => mockVideoRepository.cancelDownload(downloadId)).called(1);
      });

      test('should throw ValidationError for empty download ID', () async {
        // Act & Assert
        expect(
          () => videoUseCase.cancelDownload(''),
          throwsA(
            isA<ValidationError>().having(
              (e) => e.code,
              'error code',
              'INVALID_DOWNLOAD_ID',
            ),
          ),
        );
      });

      test('should pause download successfully', () async {
        // Arrange
        when(
          () => mockVideoRepository.pauseDownload(downloadId),
        ).thenAnswer((_) async {});

        // Act
        await videoUseCase.pauseDownload(downloadId);

        // Assert
        verify(() => mockVideoRepository.pauseDownload(downloadId)).called(1);
      });

      test('should resume download successfully', () async {
        // Arrange
        when(
          () => mockVideoRepository.resumeDownload(downloadId),
        ).thenAnswer((_) async {});

        // Act
        await videoUseCase.resumeDownload(downloadId);

        // Assert
        verify(() => mockVideoRepository.resumeDownload(downloadId)).called(1);
      });

      test('should retry download successfully', () async {
        // Arrange
        when(
          () => mockVideoRepository.retryDownload(downloadId),
        ).thenAnswer((_) async {});

        // Act
        await videoUseCase.retryDownload(downloadId);

        // Assert
        verify(() => mockVideoRepository.retryDownload(downloadId)).called(1);
      });

      test('should get download progress stream', () {
        // Arrange
        final downloadItem = DownloadItem.create(
          videoInfo: testVideoInfo,
          selectedQuality: testQuality,
          downloadPath: '/downloads/test.mp4',
          removeWatermark: false,
        );

        when(
          () => mockVideoRepository.getDownloadProgress(downloadId),
        ).thenAnswer((_) => Stream.value(downloadItem));

        // Act
        final stream = videoUseCase.getDownloadProgress(downloadId);

        // Assert
        expect(stream, emits(downloadItem));
        verify(
          () => mockVideoRepository.getDownloadProgress(downloadId),
        ).called(1);
      });

      test('should get download queue successfully', () async {
        // Arrange
        final expectedQueue = [
          DownloadItem.create(
            videoInfo: testVideoInfo,
            selectedQuality: testQuality,
            downloadPath: '/downloads/test1.mp4',
            removeWatermark: false,
          ),
        ];

        when(
          () => mockVideoRepository.getDownloadQueue(),
        ).thenAnswer((_) async => expectedQueue);

        // Act
        final result = await videoUseCase.getDownloadQueue();

        // Assert
        expect(result, equals(expectedQueue));
        verify(() => mockVideoRepository.getDownloadQueue()).called(1);
      });

      test('should clear completed downloads successfully', () async {
        // Arrange
        when(
          () => mockVideoRepository.clearCompletedDownloads(),
        ).thenAnswer((_) async {});

        // Act
        await videoUseCase.clearCompletedDownloads();

        // Assert
        verify(() => mockVideoRepository.clearCompletedDownloads()).called(1);
      });
    });

    group('URL Validation', () {
      const validUrl = 'https://youtube.com/watch?v=test123';
      const invalidUrl = 'invalid-url';

      test('should validate video URL successfully', () async {
        // Arrange
        when(
          () => mockVideoRepository.validateVideoUrl(validUrl),
        ).thenAnswer((_) async => true);

        // Act
        final result = await videoUseCase.validateVideoUrl(validUrl);

        // Assert
        expect(result, isTrue);
        verify(() => mockVideoRepository.validateVideoUrl(validUrl)).called(1);
      });

      test('should return false for invalid URL format', () async {
        // Act
        final result = await videoUseCase.validateVideoUrl(invalidUrl);

        // Assert
        expect(result, isFalse);
        verifyNever(() => mockVideoRepository.validateVideoUrl(any()));
      });

      test('should return false when repository throws exception', () async {
        // Arrange
        when(
          () => mockVideoRepository.validateVideoUrl(validUrl),
        ).thenThrow(Exception('Network error'));

        // Act
        final result = await videoUseCase.validateVideoUrl(validUrl);

        // Assert
        expect(result, isFalse);
      });

      test('should get platform type correctly', () {
        // Arrange
        when(
          () => mockVideoRepository.getPlatformType(validUrl),
        ).thenReturn('YouTube');

        // Act
        final result = videoUseCase.getPlatformType(validUrl);

        // Assert
        expect(result, equals('YouTube'));
        verify(() => mockVideoRepository.getPlatformType(validUrl)).called(1);
      });

      test('should return null for invalid URL when getting platform type', () {
        // Act
        final result = videoUseCase.getPlatformType(invalidUrl);

        // Assert
        expect(result, isNull);
        verifyNever(() => mockVideoRepository.getPlatformType(any()));
      });
    });

    group('Error Handling', () {
      test('should rethrow AppError from repository', () async {
        // Arrange
        const appError = NetworkError(
          message: 'Network error',
          code: 'NETWORK_ERROR',
        );

        when(
          () => mockVideoRepository.isUrlSupported(any()),
        ).thenAnswer((_) async => true);
        when(
          () => mockVideoRepository.extractVideoInfo(any()),
        ).thenThrow(appError);

        // Act & Assert
        expect(
          () =>
              videoUseCase.extractVideoInfo('https://youtube.com/watch?v=test'),
          throwsA(equals(appError)),
        );
      });

      test(
        'should handle repository exceptions and convert to appropriate errors',
        () async {
          // Arrange
          when(
            () => mockVideoRepository.getDownloadQueue(),
          ).thenThrow(Exception('Database error'));

          // Act & Assert
          expect(
            () => videoUseCase.getDownloadQueue(),
            throwsA(
              isA<NetworkError>().having(
                (e) => e.code,
                'error code',
                'QUEUE_FETCH_FAILED',
              ),
            ),
          );
        },
      );
    });
  });
}
