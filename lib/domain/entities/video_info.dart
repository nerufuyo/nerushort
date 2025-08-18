/// Video information entity for downloaded content
/// Clean Architecture - independent domain entity
class VideoInfo {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String originalUrl;
  final String platform;
  final Duration duration;
  final List<VideoQuality> availableQualities;
  final String? channelName;
  final String? channelUrl;
  final int? viewCount;
  final DateTime? publishedAt;
  final List<String> tags;
  final bool hasWatermark;
  final VideoType type;

  const VideoInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.originalUrl,
    required this.platform,
    required this.duration,
    required this.availableQualities,
    this.channelName,
    this.channelUrl,
    this.viewCount,
    this.publishedAt,
    required this.tags,
    required this.hasWatermark,
    required this.type,
  });

  /// Get best quality available
  VideoQuality? get bestQuality {
    if (availableQualities.isEmpty) return null;
    
    // Sort by resolution (higher is better)
    final sorted = List<VideoQuality>.from(availableQualities)
      ..sort((a, b) => b.height.compareTo(a.height));
    
    return sorted.first;
  }

  /// Get quality by preference
  VideoQuality? getQualityByPreference(String preferredQuality) {
    // Try to find exact match first
    for (final quality in availableQualities) {
      if (quality.label == preferredQuality) {
        return quality;
      }
    }
    
    // Fallback to best available
    return bestQuality;
  }

  /// Check if HD quality is available
  bool get hasHdQuality {
    return availableQualities.any((quality) => quality.height >= 720);
  }

  VideoInfo copyWith({
    String? id,
    String? title,
    String? description,
    String? thumbnailUrl,
    String? originalUrl,
    String? platform,
    Duration? duration,
    List<VideoQuality>? availableQualities,
    String? channelName,
    String? channelUrl,
    int? viewCount,
    DateTime? publishedAt,
    List<String>? tags,
    bool? hasWatermark,
    VideoType? type,
  }) {
    return VideoInfo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      originalUrl: originalUrl ?? this.originalUrl,
      platform: platform ?? this.platform,
      duration: duration ?? this.duration,
      availableQualities: availableQualities ?? this.availableQualities,
      channelName: channelName ?? this.channelName,
      channelUrl: channelUrl ?? this.channelUrl,
      viewCount: viewCount ?? this.viewCount,
      publishedAt: publishedAt ?? this.publishedAt,
      tags: tags ?? this.tags,
      hasWatermark: hasWatermark ?? this.hasWatermark,
      type: type ?? this.type,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VideoInfo && other.id == id && other.platform == platform;
  }

  @override
  int get hashCode => Object.hash(id, platform);

  @override
  String toString() => 'VideoInfo(id: $id, title: $title, platform: $platform)';
}

/// Video quality options
class VideoQuality {
  final String label;      // e.g., "720p", "1080p"
  final int width;
  final int height;
  final int bitrate;       // in kbps
  final String format;     // e.g., "mp4", "webm"
  final int fileSize;      // in bytes
  final String downloadUrl;

  const VideoQuality({
    required this.label,
    required this.width,
    required this.height,
    required this.bitrate,
    required this.format,
    required this.fileSize,
    required this.downloadUrl,
  });

  /// Get quality score for comparison (higher is better)
  int get qualityScore => width * height;

  /// Check if this is HD quality
  bool get isHd => height >= 720;

  /// Check if this is Full HD quality
  bool get isFullHd => height >= 1080;

  /// Format file size for display
  String get fileSizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1048576) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    if (fileSize < 1073741824) return '${(fileSize / 1048576).toStringAsFixed(1)} MB';
    return '${(fileSize / 1073741824).toStringAsFixed(1)} GB';
  }

  VideoQuality copyWith({
    String? label,
    int? width,
    int? height,
    int? bitrate,
    String? format,
    int? fileSize,
    String? downloadUrl,
  }) {
    return VideoQuality(
      label: label ?? this.label,
      width: width ?? this.width,
      height: height ?? this.height,
      bitrate: bitrate ?? this.bitrate,
      format: format ?? this.format,
      fileSize: fileSize ?? this.fileSize,
      downloadUrl: downloadUrl ?? this.downloadUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VideoQuality && 
           other.label == label && 
           other.width == width && 
           other.height == height;
  }

  @override
  int get hashCode => Object.hash(label, width, height);

  @override
  String toString() => 'VideoQuality(label: $label, resolution: ${width}x$height, size: $fileSizeFormatted)';
}

/// Video type enumeration
enum VideoType {
  video,
  slideshow,  // TikTok slideshows
  reel,       // Instagram reels
  short,      // YouTube shorts
  story,      // Instagram stories
}

/// Extension for VideoType
extension VideoTypeExtension on VideoType {
  String get displayName {
    switch (this) {
      case VideoType.video:
        return 'Video';
      case VideoType.slideshow:
        return 'Slideshow';
      case VideoType.reel:
        return 'Reel';
      case VideoType.short:
        return 'Short';
      case VideoType.story:
        return 'Story';
    }
  }

  bool get supportsEditing {
    switch (this) {
      case VideoType.video:
      case VideoType.reel:
      case VideoType.short:
        return true;
      case VideoType.slideshow:
      case VideoType.story:
        return false;
    }
  }
}
