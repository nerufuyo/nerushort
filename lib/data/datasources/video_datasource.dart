// TODO: Implement video platform data sources in Phase 3
// This will handle API calls to various video platforms

import '../../domain/entities/video_info.dart';
import '../../domain/entities/download_item.dart';

abstract class VideoDataSource {
  Future<VideoInfo> extractVideoInfo(String url);
  Future<List<VideoQuality>> getAvailableQualities(
    String videoId,
    String platform,
  );
  Future<String> getDownloadUrl(
    String videoId,
    String platform,
    String quality,
  );
  Stream<DownloadItem> downloadVideo(
    VideoInfo videoInfo,
    VideoQuality quality,
    String downloadPath,
  );
}
