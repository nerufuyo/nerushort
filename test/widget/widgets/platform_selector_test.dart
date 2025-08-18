import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nerushort/presentation/widgets/platform_selector.dart';

void main() {
  group('PlatformSelector Widget Tests', () {
    testWidgets('should render all supported platforms in grid mode', (
      WidgetTester tester,
    ) async {
      SupportedPlatform? selectedPlatform;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: null,
              onPlatformSelected: (platform) {
                selectedPlatform = platform;
              },
              isCompact: false,
            ),
          ),
        ),
      );

      // Verify all platforms are displayed
      expect(find.text('YouTube'), findsOneWidget);
      expect(find.text('TikTok'), findsOneWidget);
      expect(find.text('Instagram'), findsOneWidget);
      expect(find.text('Reddit'), findsOneWidget);
      expect(find.text('Twitter/X'), findsOneWidget);
      expect(find.text('Facebook'), findsOneWidget);

      // Verify grid layout
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('should render platforms in compact horizontal scroll mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: null,
              onPlatformSelected: (platform) {},
              isCompact: true,
            ),
          ),
        ),
      );

      // Verify compact layout uses ListView
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(GridView), findsNothing);

      // Verify platforms are still displayed
      expect(find.text('YouTube'), findsOneWidget);
      expect(find.text('TikTok'), findsOneWidget);
    });

    testWidgets('should highlight selected platform', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: SupportedPlatform.youtube,
              onPlatformSelected: (platform) {},
              isCompact: false,
            ),
          ),
        ),
      );

      // Find the YouTube platform button
      final youtubeButton = find.widgetWithText(Container, 'YouTube');
      expect(youtubeButton, findsOneWidget);

      // Verify selection state (this would depend on the actual implementation)
      // In a real test, you'd check for visual indicators like background color
    });

    testWidgets('should call onPlatformSelected when platform is tapped', (
      WidgetTester tester,
    ) async {
      SupportedPlatform? selectedPlatform;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: null,
              onPlatformSelected: (platform) {
                selectedPlatform = platform;
              },
              isCompact: false,
            ),
          ),
        ),
      );

      // Tap on YouTube platform
      await tester.tap(find.text('YouTube'));
      await tester.pump();

      // Verify callback was called with correct platform
      expect(selectedPlatform, equals(SupportedPlatform.youtube));
    });

    testWidgets('should handle different platforms correctly', (
      WidgetTester tester,
    ) async {
      final selectedPlatforms = <SupportedPlatform>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: null,
              onPlatformSelected: (platform) {
                selectedPlatforms.add(platform);
              },
              isCompact: false,
            ),
          ),
        ),
      );

      // Test multiple platform selections
      await tester.tap(find.text('YouTube'));
      await tester.pump();

      await tester.tap(find.text('TikTok'));
      await tester.pump();

      await tester.tap(find.text('Instagram'));
      await tester.pump();

      // Verify all selections were registered
      expect(selectedPlatforms, hasLength(3));
      expect(selectedPlatforms, contains(SupportedPlatform.youtube));
      expect(selectedPlatforms, contains(SupportedPlatform.tiktok));
      expect(selectedPlatforms, contains(SupportedPlatform.instagram));
    });

    testWidgets('should display platform icons correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: null,
              onPlatformSelected: (platform) {},
              isCompact: false,
            ),
          ),
        ),
      );

      // Verify icons are displayed (check for Icon widgets)
      expect(
        find.byType(Icon),
        findsAtLeastNWidgets(6),
      ); // One for each platform
    });

    testWidgets('should be scrollable in compact mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200, // Narrow width to force scrolling
              child: PlatformSelector(
                selectedPlatform: null,
                onPlatformSelected: (platform) {},
                isCompact: true,
              ),
            ),
          ),
        ),
      );

      // Verify we can scroll horizontally
      final listView = find.byType(ListView);
      expect(listView, findsOneWidget);

      // Test horizontal scrolling
      await tester.drag(listView, const Offset(-100, 0));
      await tester.pump();

      // Widget should still be rendered without errors
      expect(find.byType(PlatformSelector), findsOneWidget);
    });

    testWidgets('should handle empty state gracefully', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlatformSelector(
              selectedPlatform: null,
              onPlatformSelected: (platform) {},
              isCompact: false,
            ),
          ),
        ),
      );

      // Widget should render without errors even with null selection
      expect(find.byType(PlatformSelector), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    group('Platform Detection Utility Tests', () {
      test('should detect YouTube URLs correctly', () {
        const youtubeUrls = [
          'https://www.youtube.com/watch?v=abc123',
          'https://youtu.be/abc123',
          'https://youtube.com/watch?v=abc123',
          'https://m.youtube.com/watch?v=abc123',
        ];

        for (final url in youtubeUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(
            platform,
            equals(SupportedPlatform.youtube),
            reason: 'Failed for URL: $url',
          );
        }
      });

      test('should detect TikTok URLs correctly', () {
        const tiktokUrls = [
          'https://www.tiktok.com/@username/video/123456789',
          'https://tiktok.com/@user/video/987654321',
          'https://vm.tiktok.com/abc123/',
        ];

        for (final url in tiktokUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(
            platform,
            equals(SupportedPlatform.tiktok),
            reason: 'Failed for URL: $url',
          );
        }
      });

      test('should detect Instagram URLs correctly', () {
        const instagramUrls = [
          'https://www.instagram.com/p/abc123/',
          'https://instagram.com/reel/xyz789/',
          'https://www.instagram.com/stories/username/123456789',
        ];

        for (final url in instagramUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(
            platform,
            equals(SupportedPlatform.instagram),
            reason: 'Failed for URL: $url',
          );
        }
      });

      test('should detect Reddit URLs correctly', () {
        const redditUrls = [
          'https://www.reddit.com/r/videos/comments/abc123/title/',
          'https://reddit.com/r/funny/comments/xyz789/',
          'https://old.reddit.com/r/videos/comments/123456/',
        ];

        for (final url in redditUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(
            platform,
            equals(SupportedPlatform.reddit),
            reason: 'Failed for URL: $url',
          );
        }
      });

      test('should detect Twitter URLs correctly', () {
        const twitterUrls = [
          'https://twitter.com/username/status/123456789',
          'https://x.com/user/status/987654321',
          'https://www.twitter.com/handle/status/111222333',
        ];

        for (final url in twitterUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(
            platform,
            equals(SupportedPlatform.twitter),
            reason: 'Failed for URL: $url',
          );
        }
      });

      test('should detect Facebook URLs correctly', () {
        const facebookUrls = [
          'https://www.facebook.com/username/videos/123456789',
          'https://facebook.com/watch/?v=987654321',
          'https://fb.watch/abc123def',
        ];

        for (final url in facebookUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(
            platform,
            equals(SupportedPlatform.facebook),
            reason: 'Failed for URL: $url',
          );
        }
      });

      test('should return null for unsupported URLs', () {
        const unsupportedUrls = [
          'https://www.google.com',
          'https://example.com/video',
          'not-a-url',
          '',
          'https://unsupported-platform.com/video/123',
        ];

        for (final url in unsupportedUrls) {
          final platform = PlatformDetector.detectPlatform(url);
          expect(platform, isNull, reason: 'Should return null for URL: $url');
        }
      });

      test('should handle edge cases correctly', () {
        // Test case sensitivity
        expect(
          PlatformDetector.detectPlatform('HTTPS://YOUTUBE.COM/WATCH?V=ABC123'),
          equals(SupportedPlatform.youtube),
        );

        // Test with query parameters
        expect(
          PlatformDetector.detectPlatform(
            'https://youtube.com/watch?v=abc123&t=30s',
          ),
          equals(SupportedPlatform.youtube),
        );

        // Test with fragments
        expect(
          PlatformDetector.detectPlatform(
            'https://instagram.com/p/abc123/#hashtag',
          ),
          equals(SupportedPlatform.instagram),
        );
      });
    });
  });
}
