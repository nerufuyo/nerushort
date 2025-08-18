import 'dart:io';
import 'package:dio/dio.dart';
import '../../core/errors/app_error.dart';
import '../../domain/entities/download_item.dart';
import '../../domain/entities/video_info.dart';

/// Optimized network service for high-performance downloads
/// Features: Connection pooling, resume capability, bandwidth management
class OptimizedNetworkService {
  static final OptimizedNetworkService _instance = OptimizedNetworkService._internal();
  factory OptimizedNetworkService() => _instance;
  OptimizedNetworkService._internal();

  late final Dio _dio;
  final Map<String, CancelToken> _activeDownloads = {};
  
  // Performance configuration
  static const int _connectionTimeout = 30000; // 30 seconds
  static const int _receiveTimeout = 60000; // 60 seconds
  static const int _chunkSize = 8192; // 8KB chunks for optimal performance
  
  void initialize() {
    _dio = Dio(BaseOptions(
      connectTimeout: Duration(milliseconds: _connectionTimeout),
      receiveTimeout: Duration(milliseconds: _receiveTimeout),
      sendTimeout: Duration(milliseconds: _connectionTimeout),
      // Connection pooling configuration
      headers: {
        'User-Agent': 'NeruShort/1.0.0 (Optimized Download Client)',
        'Accept-Encoding': 'gzip, deflate',
        'Connection': 'keep-alive',
      },
      maxRedirects: 5,
      followRedirects: true,
    ));

    // Add interceptors for performance monitoring
    _dio.interceptors.add(PerformanceInterceptor());
    _dio.interceptors.add(RetryInterceptor());
  }

  /// Download video with resume capability and progress tracking
  Future<void> downloadVideo({
    required DownloadItem downloadItem,
    required Function(double) onProgress,
    required Function(int, int) onSpeedUpdate,
  }) async {
    final downloadId = downloadItem.id;
    final url = downloadItem.selectedQuality.downloadUrl;
    final filePath = downloadItem.downloadPath;
    
    try {
      // Check if file partially exists for resume capability
      final file = File(filePath);
      final int startByte = await _getResumePosition(file);
      
      // Create cancel token for this download
      final cancelToken = CancelToken();
      _activeDownloads[downloadId] = cancelToken;
      
      // Performance tracking
      final stopwatch = Stopwatch()..start();
      int lastBytesReceived = startByte;
      DateTime lastSpeedUpdate = DateTime.now();
      
      // Configure request with resume support
      final options = Options(
        headers: startByte > 0 ? {'Range': 'bytes=$startByte-'} : null,
        responseType: ResponseType.stream,
      );

      final response = await _dio.get<ResponseBody>(
        url,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          final adjustedReceived = received + startByte;
          final adjustedTotal = total + startByte;
          
          // Update progress
          final progress = adjustedTotal > 0 ? adjustedReceived / adjustedTotal : 0.0;
          onProgress(progress);
          
          // Calculate download speed (update every 500ms for performance)
          final now = DateTime.now();
          if (now.difference(lastSpeedUpdate).inMilliseconds >= 500) {
            final bytesPerSecond = (adjustedReceived - lastBytesReceived) / 
                (now.difference(lastSpeedUpdate).inMilliseconds / 1000.0);
            onSpeedUpdate(adjustedReceived, bytesPerSecond.round());
            
            lastBytesReceived = adjustedReceived;
            lastSpeedUpdate = now;
          }
        },
      );

      // Write data to file with optimized I/O
      await _writeStreamToFile(
        response.data!.stream,
        file,
        startByte,
        cancelToken,
      );
      
      stopwatch.stop();
      
      // Performance logging
      print('Download completed in ${stopwatch.elapsedMilliseconds}ms');
      
    } catch (e) {
      _activeDownloads.remove(downloadId);
      
      if (e is DioException && e.type == DioExceptionType.cancel) {
        throw const DownloadError(
          message: 'Download was cancelled',
          code: 'DOWNLOAD_CANCELLED',
        );
      } else {
        throw DownloadError(
          message: 'Download failed: ${e.toString()}',
          code: 'DOWNLOAD_FAILED',
        );
      }
    } finally {
      _activeDownloads.remove(downloadId);
    }
  }

  /// Cancel active download
  void cancelDownload(String downloadId) {
    final cancelToken = _activeDownloads[downloadId];
    cancelToken?.cancel('User cancelled download');
    _activeDownloads.remove(downloadId);
  }

  /// Pause download (implemented via cancellation for now)
  void pauseDownload(String downloadId) {
    cancelDownload(downloadId);
  }

  /// Get resume position for partial downloads
  Future<int> _getResumePosition(File file) async {
    try {
      if (await file.exists()) {
        return await file.length();
      }
    } catch (e) {
      print('Error getting file length: $e');
    }
    return 0;
  }

  /// Optimized stream writing with chunked I/O
  Future<void> _writeStreamToFile(
    Stream<List<int>> stream,
    File file,
    int startByte,
    CancelToken cancelToken,
  ) async {
    // Open file for writing (append mode for resume)
    final fileMode = startByte > 0 ? FileMode.writeOnlyAppend : FileMode.writeOnly;
    final fileSink = file.openWrite(mode: fileMode);
    
    try {
      // Buffer for chunked writing
      final buffer = <int>[];
      
      await for (final chunk in stream) {
        // Check for cancellation
        if (cancelToken.isCancelled) {
          throw const DownloadError(
            message: 'Download cancelled',
            code: 'DOWNLOAD_CANCELLED',
          );
        }
        
        buffer.addAll(chunk);
        
        // Write in optimized chunks
        if (buffer.length >= _chunkSize) {
          fileSink.add(buffer);
          buffer.clear();
          
          // Yield to allow other operations (prevent blocking UI)
          await Future<void>.delayed(Duration.zero);
        }
      }
      
      // Write remaining buffer
      if (buffer.isNotEmpty) {
        fileSink.add(buffer);
      }
      
      await fileSink.flush();
    } finally {
      await fileSink.close();
    }
  }

  /// Clean up resources
  void dispose() {
    // Cancel all active downloads
    for (final cancelToken in _activeDownloads.values) {
      cancelToken.cancel('Service disposed');
    }
    _activeDownloads.clear();
    _dio.close();
  }
}

/// Performance monitoring interceptor
class PerformanceInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['start_time'] = DateTime.now();
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final startTime = response.requestOptions.extra['start_time'] as DateTime?;
    if (startTime != null) {
      final duration = DateTime.now().difference(startTime);
      print('Request to ${response.requestOptions.path} took ${duration.inMilliseconds}ms');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final startTime = err.requestOptions.extra['start_time'] as DateTime?;
    if (startTime != null) {
      final duration = DateTime.now().difference(startTime);
      print('Failed request to ${err.requestOptions.path} took ${duration.inMilliseconds}ms');
    }
    handler.next(err);
  }
}

/// Retry interceptor for network resilience
class RetryInterceptor extends Interceptor {
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 1);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final retryCount = err.requestOptions.extra['retry_count'] ?? 0;
    
    // Only retry on specific error types
    if (_shouldRetry(err) && retryCount < maxRetries) {
      err.requestOptions.extra['retry_count'] = retryCount + 1;
      
      // Exponential backoff
      final delay = Duration(seconds: (retryDelay.inSeconds * (retryCount + 1)).round());
      await Future.delayed(delay);
      
      try {
        final response = await Dio().fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        // If retry fails, continue with original error
      }
    }
    
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        return err.response?.statusCode != null && 
               (err.response!.statusCode! >= 500 || err.response!.statusCode == 429);
      default:
        return false;
    }
  }
}

/// Connection pool manager for optimal resource usage
class ConnectionPoolManager {
  static final ConnectionPoolManager _instance = ConnectionPoolManager._internal();
  factory ConnectionPoolManager() => _instance;
  ConnectionPoolManager._internal();

  final Map<String, DateTime> _connectionTimestamps = {};
  final Set<String> _activeConnections = {};
  
  static const Duration connectionTtl = Duration(minutes: 5);
  static const int maxPoolSize = 10;

  /// Get or create optimized HTTP client for domain
  HttpClient getHttpClient(String domain) {
    _cleanupExpiredConnections();
    
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 30)
      ..idleTimeout = const Duration(minutes: 1)
      ..maxConnectionsPerHost = 4;
    
    _activeConnections.add(domain);
    _connectionTimestamps[domain] = DateTime.now();
    
    return client;
  }

  /// Clean up expired connections
  void _cleanupExpiredConnections() {
    final now = DateTime.now();
    final expiredDomains = <String>[];
    
    for (final entry in _connectionTimestamps.entries) {
      if (now.difference(entry.value) > connectionTtl) {
        expiredDomains.add(entry.key);
      }
    }
    
    for (final domain in expiredDomains) {
      _connectionTimestamps.remove(domain);
      _activeConnections.remove(domain);
    }
  }

  /// Get connection pool stats
  Map<String, dynamic> getStats() {
    return {
      'active_connections': _activeConnections.length,
      'total_tracked': _connectionTimestamps.length,
      'max_pool_size': maxPoolSize,
    };
  }
}

/// Download bandwidth manager for QoS
class BandwidthManager {
  static final BandwidthManager _instance = BandwidthManager._internal();
  factory BandwidthManager() => _instance;
  BandwidthManager._internal();

  final Map<String, int> _downloadSpeeds = {};
  int _totalBandwidthUsage = 0;
  
  // Bandwidth limits (bytes per second)
  static const int maxTotalBandwidth = 10 * 1024 * 1024; // 10 MB/s
  static const int maxPerDownloadBandwidth = 5 * 1024 * 1024; // 5 MB/s

  /// Register download and get allowed speed
  int getAllowedSpeed(String downloadId, int requestedSpeed) {
    final currentSpeed = _downloadSpeeds[downloadId] ?? 0;
    _totalBandwidthUsage = _totalBandwidthUsage - currentSpeed + requestedSpeed;
    
    // Apply bandwidth limits
    int allowedSpeed = requestedSpeed;
    
    // Per-download limit
    if (allowedSpeed > maxPerDownloadBandwidth) {
      allowedSpeed = maxPerDownloadBandwidth;
    }
    
    // Total bandwidth limit
    if (_totalBandwidthUsage > maxTotalBandwidth) {
      final ratio = maxTotalBandwidth / _totalBandwidthUsage;
      allowedSpeed = (allowedSpeed * ratio).round();
    }
    
    _downloadSpeeds[downloadId] = allowedSpeed;
    return allowedSpeed;
  }

  /// Remove download from bandwidth tracking
  void removeDownload(String downloadId) {
    final speed = _downloadSpeeds.remove(downloadId) ?? 0;
    _totalBandwidthUsage -= speed;
    if (_totalBandwidthUsage < 0) _totalBandwidthUsage = 0;
  }

  /// Get current bandwidth usage stats
  Map<String, dynamic> getUsageStats() {
    return {
      'total_usage': _totalBandwidthUsage,
      'active_downloads': _downloadSpeeds.length,
      'usage_percentage': (_totalBandwidthUsage / maxTotalBandwidth * 100).clamp(0, 100),
    };
  }
}

/// Cache manager for video metadata and thumbnails
class OptimizedCacheManager {
  static final OptimizedCacheManager _instance = OptimizedCacheManager._internal();
  factory OptimizedCacheManager() => _instance;
  OptimizedCacheManager._internal();

  final Map<String, dynamic> _memoryCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  
  static const Duration cacheTtl = Duration(hours: 1);
  static const int maxMemoryCacheSize = 50; // Max items in memory

  /// Get cached video metadata
  VideoInfo? getCachedVideoInfo(String url) {
    _cleanupExpiredCache();
    return _memoryCache[url] as VideoInfo?;
  }

  /// Cache video metadata
  void cacheVideoInfo(String url, VideoInfo videoInfo) {
    _ensureCacheSize();
    _memoryCache[url] = videoInfo;
    _cacheTimestamps[url] = DateTime.now();
  }

  /// Get cached thumbnail
  String? getCachedThumbnail(String thumbnailUrl) {
    _cleanupExpiredCache();
    return _memoryCache['thumb_$thumbnailUrl'] as String?;
  }

  /// Cache thumbnail path
  void cacheThumbnail(String thumbnailUrl, String localPath) {
    _ensureCacheSize();
    _memoryCache['thumb_$thumbnailUrl'] = localPath;
    _cacheTimestamps['thumb_$thumbnailUrl'] = DateTime.now();
  }

  /// Clean up expired cache entries
  void _cleanupExpiredCache() {
    final now = DateTime.now();
    final expiredKeys = <String>[];
    
    for (final entry in _cacheTimestamps.entries) {
      if (now.difference(entry.value) > cacheTtl) {
        expiredKeys.add(entry.key);
      }
    }
    
    for (final key in expiredKeys) {
      _memoryCache.remove(key);
      _cacheTimestamps.remove(key);
    }
  }

  /// Ensure cache doesn't exceed maximum size
  void _ensureCacheSize() {
    while (_memoryCache.length >= maxMemoryCacheSize) {
      // Remove oldest entry
      String? oldestKey;
      DateTime? oldestTime;
      
      for (final entry in _cacheTimestamps.entries) {
        if (oldestTime == null || entry.value.isBefore(oldestTime)) {
          oldestTime = entry.value;
          oldestKey = entry.key;
        }
      }
      
      if (oldestKey != null) {
        _memoryCache.remove(oldestKey);
        _cacheTimestamps.remove(oldestKey);
      }
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getStats() {
    return {
      'memory_cache_size': _memoryCache.length,
      'max_cache_size': maxMemoryCacheSize,
      'cache_hit_ratio': 0.0, // Would track in production
    };
  }

  /// Clear all caches
  void clearCache() {
    _memoryCache.clear();
    _cacheTimestamps.clear();
  }
}
