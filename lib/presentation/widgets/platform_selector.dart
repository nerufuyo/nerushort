import 'package:flutter/material.dart';

/// Supported platforms for video downloading
enum SupportedPlatform {
  youtube('YouTube', Icons.play_circle_fill, Color(0xFFFF0000)),
  tiktok('TikTok', Icons.music_note, Color(0xFF000000)),
  instagram('Instagram', Icons.camera_alt, Color(0xFFE4405F)),
  reddit('Reddit', Icons.forum, Color(0xFFFF4500)),
  twitter('Twitter/X', Icons.alternate_email, Color(0xFF1DA1F2)),
  facebook('Facebook', Icons.facebook, Color(0xFF1877F2));

  const SupportedPlatform(this.displayName, this.icon, this.color);
  final String displayName;
  final IconData icon;
  final Color color;
}

/// Platform selector widget for choosing video source
class PlatformSelector extends StatelessWidget {
  final SupportedPlatform? selectedPlatform;
  final Function(SupportedPlatform) onPlatformSelected;
  final bool isCompact;

  const PlatformSelector({
    super.key,
    this.selectedPlatform,
    required this.onPlatformSelected,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _buildCompactSelector(context);
    }
    return _buildGridSelector(context);
  }

  Widget _buildGridSelector(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            'Select Platform',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3,
          ),
          itemCount: SupportedPlatform.values.length,
          itemBuilder: (context, index) {
            final platform = SupportedPlatform.values[index];
            final isSelected = selectedPlatform == platform;

            return GestureDetector(
              onTap: () => onPlatformSelected(platform),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? platform.color.withValues(alpha: 0.1)
                      : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? platform.color
                        : Theme.of(context).dividerColor,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: platform.color.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      platform.icon,
                      color: isSelected ? platform.color : null,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        platform.displayName,
                        style: TextStyle(
                          color: isSelected ? platform.color : null,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCompactSelector(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: SupportedPlatform.values.length,
        itemBuilder: (context, index) {
          final platform = SupportedPlatform.values[index];
          final isSelected = selectedPlatform == platform;

          return GestureDetector(
            onTap: () => onPlatformSelected(platform),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? platform.color.withValues(alpha: 0.1)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isSelected
                      ? platform.color
                      : Theme.of(context).dividerColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    platform.icon,
                    color: isSelected ? platform.color : null,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    platform.displayName,
                    style: TextStyle(
                      color: isSelected ? platform.color : null,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Platform detection utility
class PlatformDetector {
  static SupportedPlatform? detectPlatform(String url) {
    final cleanUrl = url.toLowerCase().trim();

    if (cleanUrl.contains('youtube.com') || cleanUrl.contains('youtu.be')) {
      return SupportedPlatform.youtube;
    } else if (cleanUrl.contains('tiktok.com') ||
        cleanUrl.contains('vm.tiktok.com')) {
      return SupportedPlatform.tiktok;
    } else if (cleanUrl.contains('instagram.com')) {
      return SupportedPlatform.instagram;
    } else if (cleanUrl.contains('reddit.com') ||
        cleanUrl.contains('redd.it')) {
      return SupportedPlatform.reddit;
    } else if (cleanUrl.contains('twitter.com') ||
        cleanUrl.contains('x.com') ||
        cleanUrl.contains('t.co')) {
      return SupportedPlatform.twitter;
    } else if (cleanUrl.contains('facebook.com') ||
        cleanUrl.contains('fb.com') ||
        cleanUrl.contains('fb.watch')) {
      return SupportedPlatform.facebook;
    }

    return null;
  }

  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  static String? validatePlatformUrl(String url, SupportedPlatform platform) {
    if (!isValidUrl(url)) {
      return 'Please enter a valid URL';
    }

    final detectedPlatform = detectPlatform(url);
    if (detectedPlatform == null) {
      return 'Platform not supported. Please use a URL from ${platform.displayName}';
    }

    if (detectedPlatform != platform) {
      return 'URL doesn\'t match selected platform. Expected ${platform.displayName}, found ${detectedPlatform.displayName}';
    }

    return null; // Valid
  }
}
