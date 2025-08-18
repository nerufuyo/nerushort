import 'dart:io';
import 'dart:math';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../domain/entities/download_item.dart';
import '../../domain/entities/video_info.dart';

/// Optimized storage service for efficient file and database management
/// Features: Automatic cleanup, storage monitoring, database optimization
class OptimizedStorageService {
  static final OptimizedStorageService _instance =
      OptimizedStorageService._internal();
  factory OptimizedStorageService() => _instance;
  OptimizedStorageService._internal();

  Database? _database;
  String? _downloadsDirectory;
  String? _cacheDirectory;

  // Storage limits
  static const int maxStorageSize = 5 * 1024 * 1024 * 1024; // 5GB
  static const int maxCacheSize = 500 * 1024 * 1024; // 500MB
  static const int maxOldFilesAge = 30; // 30 days
  static const int cleanupThreshold = 80; // 80% storage usage triggers cleanup

  /// Initialize storage service
  Future<void> initialize() async {
    await _initializeDirectories();
    await _initializeDatabase();
    await _performInitialCleanup();
  }

  /// Initialize storage directories
  Future<void> _initializeDirectories() async {
    final appDir = await getApplicationDocumentsDirectory();
    _downloadsDirectory = path.join(appDir.path, 'downloads');
    _cacheDirectory = path.join(appDir.path, 'cache');

    // Create directories if they don't exist
    await Directory(_downloadsDirectory!).create(recursive: true);
    await Directory(_cacheDirectory!).create(recursive: true);

    print('Storage directories initialized:');
    print('Downloads: $_downloadsDirectory');
    print('Cache: $_cacheDirectory');
  }

  /// Initialize optimized database
  Future<void> _initializeDatabase() async {
    final dbPath = await getDatabasesPath();
    final dbFile = path.join(dbPath, 'nerushort_optimized.db');

    _database = await openDatabase(
      dbFile,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
      onConfigure: _configureDatabase,
    );

    print('Database initialized at: $dbFile');
  }

  /// Configure database for optimal performance
  Future<void> _configureDatabase(Database db) async {
    // Enable WAL mode for better concurrency
    await db.execute('PRAGMA journal_mode=WAL;');

    // Optimize for performance
    await db.execute('PRAGMA synchronous=NORMAL;');
    await db.execute('PRAGMA cache_size=10000;');
    await db.execute('PRAGMA temp_store=MEMORY;');

    // Enable foreign keys
    await db.execute('PRAGMA foreign_keys=ON;');
  }

  /// Create database tables with optimized schema
  Future<void> _createDatabase(Database db, int version) async {
    // Downloads table with indexes for performance
    await db.execute('''
      CREATE TABLE downloads (
        id TEXT PRIMARY KEY,
        video_title TEXT NOT NULL,
        video_url TEXT NOT NULL,
        thumbnail_url TEXT,
        thumbnail_path TEXT,
        duration INTEGER,
        quality_label TEXT NOT NULL,
        download_url TEXT NOT NULL,
        download_path TEXT NOT NULL,
        total_bytes INTEGER DEFAULT 0,
        downloaded_bytes INTEGER DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'pending',
        progress REAL DEFAULT 0.0,
        download_speed REAL DEFAULT 0.0,
        started_at INTEGER,
        completed_at INTEGER,
        error_message TEXT,
        remove_watermark INTEGER DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');

    // Create indexes for optimal query performance
    await db.execute('CREATE INDEX idx_downloads_status ON downloads(status);');
    await db.execute(
      'CREATE INDEX idx_downloads_created_at ON downloads(created_at);',
    );
    await db.execute(
      'CREATE INDEX idx_downloads_completed_at ON downloads(completed_at);',
    );

    // File tracking table for cleanup management
    await db.execute('''
      CREATE TABLE file_tracking (
        file_path TEXT PRIMARY KEY,
        file_size INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        last_accessed INTEGER NOT NULL,
        access_count INTEGER DEFAULT 1,
        file_type TEXT NOT NULL
      );
    ''');

    await db.execute(
      'CREATE INDEX idx_file_tracking_last_accessed ON file_tracking(last_accessed);',
    );
    await db.execute(
      'CREATE INDEX idx_file_tracking_file_type ON file_tracking(file_type);',
    );

    // Storage statistics table
    await db.execute('''
      CREATE TABLE storage_stats (
        date TEXT PRIMARY KEY,
        total_size INTEGER NOT NULL,
        downloads_size INTEGER NOT NULL,
        cache_size INTEGER NOT NULL,
        files_count INTEGER NOT NULL,
        cleanup_performed INTEGER DEFAULT 0
      );
    ''');
  }

  /// Upgrade database schema
  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      // Add new columns for optimization
      await db.execute(
        'ALTER TABLE downloads ADD COLUMN download_speed REAL DEFAULT 0.0;',
      );
      await db.execute('ALTER TABLE downloads ADD COLUMN started_at INTEGER;');
      await db.execute(
        'ALTER TABLE downloads ADD COLUMN completed_at INTEGER;',
      );
    }
  }

  /// Get optimized file path for download
  Future<String> getOptimizedDownloadPath(
    VideoInfo videoInfo,
    String quality,
  ) async {
    final sanitizedTitle = _sanitizeFileName(videoInfo.title);
    final extension = _getFileExtension(quality);
    final fileName = '${sanitizedTitle}_${quality}$extension';

    // Organize files by date for better management
    final now = DateTime.now();
    final dateFolder = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final downloadFolder = path.join(_downloadsDirectory!, dateFolder);

    await Directory(downloadFolder).create(recursive: true);

    final filePath = path.join(downloadFolder, fileName);

    // Track file in database
    await _trackFile(filePath, 0, 'download');

    return filePath;
  }

  /// Get cache file path
  Future<String> getCacheFilePath(String url, String type) async {
    final hash = _generateFileHash(url);
    final extension = type == 'thumbnail' ? '.jpg' : '.cache';
    final fileName = '$hash$extension';

    final filePath = path.join(_cacheDirectory!, fileName);

    // Track cache file
    await _trackFile(filePath, 0, type);

    return filePath;
  }

  /// Track file for cleanup management
  Future<void> _trackFile(
    String filePath,
    int fileSize,
    String fileType,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _database?.insert('file_tracking', {
      'file_path': filePath,
      'file_size': fileSize,
      'created_at': now,
      'last_accessed': now,
      'access_count': 1,
      'file_type': fileType,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Update file access for LRU tracking
  Future<void> updateFileAccess(String filePath) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    await _database?.execute(
      '''
      UPDATE file_tracking 
      SET last_accessed = ?, access_count = access_count + 1 
      WHERE file_path = ?
    ''',
      [now, filePath],
    );
  }

  /// Save download item to database with optimization
  Future<void> saveDownloadItem(DownloadItem item) async {
    final data = {
      'id': item.id,
      'video_title': item.videoInfo.title,
      'video_url': item.videoInfo.originalUrl,
      'thumbnail_url': item.videoInfo.thumbnailUrl,
      'thumbnail_path': '', // Will be set when thumbnail is downloaded
      'duration': item.videoInfo.duration.inSeconds,
      'quality_label': item.selectedQuality.label,
      'download_url': item.selectedQuality.downloadUrl,
      'download_path': item.downloadPath,
      'total_bytes': item.totalBytes,
      'downloaded_bytes': item.downloadedBytes,
      'status': item.status.toString().split('.').last,
      'progress': item.progress,
      'download_speed': item.downloadSpeed,
      'started_at': item.startedAt?.millisecondsSinceEpoch,
      'completed_at': item.completedAt?.millisecondsSinceEpoch,
      'error_message': item.errorMessage,
      'remove_watermark': item.removeWatermark ? 1 : 0,
      'created_at': item.createdAt.millisecondsSinceEpoch,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    };

    await _database?.insert(
      'downloads',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Update file tracking with actual size
    if (item.totalBytes > 0) {
      await _database?.execute(
        '''
        UPDATE file_tracking 
        SET file_size = ? 
        WHERE file_path = ?
      ''',
        [item.totalBytes, item.downloadPath],
      );
    }
  }

  /// Get download items with optimized query
  Future<List<DownloadItem>> getDownloadItems({
    String? status,
    int? limit,
    int? offset,
  }) async {
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (status != null) {
      whereClause = 'status = ?';
      whereArgs.add(status);
    }

    final results = await _database?.query(
      'downloads',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );

    return results?.map((row) => _downloadItemFromMap(row)).toList() ?? [];
  }

  /// Convert database row to DownloadItem
  DownloadItem _downloadItemFromMap(Map<String, dynamic> map) {
    // Create VideoInfo from stored data
    final videoInfo = VideoInfo(
      id: map['id'],
      title: map['video_title'],
      description: '',
      thumbnailUrl: map['thumbnail_url'] ?? '',
      originalUrl: map['video_url'],
      platform: 'unknown',
      duration: Duration(seconds: map['duration'] ?? 0),
      availableQualities: [
        VideoQuality(
          label: map['quality_label'],
          width: 1920, // Default values
          height: 1080,
          bitrate: 0,
          format: 'mp4',
          fileSize: map['total_bytes'] ?? 0,
          downloadUrl: map['download_url'],
        ),
      ],
      tags: [],
      hasWatermark: (map['remove_watermark'] ?? 0) == 1,
      type: VideoType.video,
    );

    return DownloadItem(
      id: map['id'],
      videoInfo: videoInfo,
      selectedQuality: VideoQuality(
        label: map['quality_label'],
        width: 1920,
        height: 1080,
        bitrate: 0,
        format: 'mp4',
        fileSize: map['total_bytes'] ?? 0,
        downloadUrl: map['download_url'],
      ),
      downloadPath: map['download_path'],
      status: _parseDownloadStatus(map['status']),
      progress: (map['progress'] ?? 0.0).toDouble(),
      downloadedBytes: map['downloaded_bytes'] ?? 0,
      totalBytes: map['total_bytes'] ?? 0,
      downloadSpeed: (map['download_speed'] ?? 0.0).toDouble(),
      timeRemaining: null, // Calculate dynamically if needed
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      startedAt: map['started_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['started_at'])
          : null,
      completedAt: map['completed_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completed_at'])
          : null,
      errorMessage: map['error_message'],
      removeWatermark: (map['remove_watermark'] ?? 0) == 1,
      options: DownloadOptions.defaultOptions(),
    );
  }

  /// Parse download status from string
  DownloadStatus _parseDownloadStatus(String status) {
    switch (status) {
      case 'pending':
        return DownloadStatus.pending;
      case 'downloading':
        return DownloadStatus.downloading;
      case 'paused':
        return DownloadStatus.paused;
      case 'completed':
        return DownloadStatus.completed;
      case 'failed':
        return DownloadStatus.failed;
      case 'cancelled':
        return DownloadStatus.cancelled;
      default:
        return DownloadStatus.pending;
    }
  }

  /// Perform initial cleanup on startup
  Future<void> _performInitialCleanup() async {
    final stats = await getStorageStats();
    final usagePercentage = (stats['total_size'] / maxStorageSize * 100)
        .round();

    if (usagePercentage >= cleanupThreshold) {
      print('Storage usage at $usagePercentage%, performing cleanup...');
      await performCleanup();
    }
  }

  /// Perform intelligent storage cleanup
  Future<Map<String, int>> performCleanup() async {
    final stats = {
      'deleted_files': 0,
      'freed_space': 0,
      'cache_cleared': 0,
      'old_downloads_removed': 0,
    };

    // 1. Clean up old cache files (LRU)
    final cacheCleanup = await _cleanupCacheFiles();
    stats['cache_cleared'] = cacheCleanup['deleted_files'] ?? 0;
    stats['freed_space'] =
        (stats['freed_space'] ?? 0) + (cacheCleanup['freed_space'] ?? 0);

    // 2. Remove old completed downloads
    final downloadsCleanup = await _cleanupOldDownloads();
    stats['old_downloads_removed'] = downloadsCleanup['deleted_files'] ?? 0;
    stats['freed_space'] =
        (stats['freed_space'] ?? 0) + (downloadsCleanup['freed_space'] ?? 0);

    // 3. Clean up orphaned files
    final orphanCleanup = await _cleanupOrphanedFiles();
    stats['deleted_files'] =
        (stats['deleted_files'] ?? 0) + (orphanCleanup['deleted_files'] ?? 0);
    stats['freed_space'] =
        (stats['freed_space'] ?? 0) + (orphanCleanup['freed_space'] ?? 0);

    // 4. Optimize database
    await _optimizeDatabase();

    // Record cleanup stats
    await _recordCleanupStats(stats);

    print(
      'Cleanup completed: ${stats['freed_space']} bytes freed, ${stats['deleted_files']} files removed',
    );

    return stats;
  }

  /// Clean up cache files using LRU strategy
  Future<Map<String, int>> _cleanupCacheFiles() async {
    final cacheFiles = await _database?.query(
      'file_tracking',
      where: 'file_type IN (?, ?)',
      whereArgs: ['thumbnail', 'cache'],
      orderBy: 'last_accessed ASC',
    );

    int deletedFiles = 0;
    int freedSpace = 0;
    int currentCacheSize = 0;

    // Calculate current cache size
    for (final file in cacheFiles ?? []) {
      currentCacheSize += file['file_size'] as int;
    }

    // Remove files if cache exceeds limit
    if (currentCacheSize > maxCacheSize) {
      final targetSize = (maxCacheSize * 0.8).round(); // Clean to 80% of limit
      int currentSize = currentCacheSize;

      for (final fileData in cacheFiles ?? []) {
        if (currentSize <= targetSize) break;

        final filePath = fileData['file_path'] as String;
        final fileSize = fileData['file_size'] as int;

        try {
          final file = File(filePath);
          if (await file.exists()) {
            await file.delete();
            currentSize -= fileSize;
            freedSpace += fileSize;
            deletedFiles++;
          }

          // Remove from tracking
          await _database?.delete(
            'file_tracking',
            where: 'file_path = ?',
            whereArgs: [filePath],
          );
        } catch (e) {
          print('Error deleting cache file $filePath: $e');
        }
      }
    }

    return {'deleted_files': deletedFiles, 'freed_space': freedSpace};
  }

  /// Clean up old completed downloads
  Future<Map<String, int>> _cleanupOldDownloads() async {
    final cutoffDate = DateTime.now().subtract(Duration(days: maxOldFilesAge));
    final cutoffMillis = cutoffDate.millisecondsSinceEpoch;

    final oldDownloads = await _database?.query(
      'downloads',
      where: 'status = ? AND completion_time < ?',
      whereArgs: ['completed', cutoffMillis],
    );

    int deletedFiles = 0;
    int freedSpace = 0;

    for (final download in oldDownloads ?? []) {
      final filePath = download['download_path'] as String;
      final fileSize = download['file_size'] as int;

      try {
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
          freedSpace += fileSize;
          deletedFiles++;
        }

        // Remove from downloads table
        await _database?.delete(
          'downloads',
          where: 'id = ?',
          whereArgs: [download['id']],
        );

        // Remove from file tracking
        await _database?.delete(
          'file_tracking',
          where: 'file_path = ?',
          whereArgs: [filePath],
        );
      } catch (e) {
        print('Error deleting old download $filePath: $e');
      }
    }

    return {'deleted_files': deletedFiles, 'freed_space': freedSpace};
  }

  /// Clean up orphaned files (files without database records)
  Future<Map<String, int>> _cleanupOrphanedFiles() async {
    int deletedFiles = 0;
    int freedSpace = 0;

    // Check downloads directory
    final downloadsDir = Directory(_downloadsDirectory!);
    if (await downloadsDir.exists()) {
      await for (final entity in downloadsDir.list(recursive: true)) {
        if (entity is File) {
          final isTracked = await _database?.query(
            'file_tracking',
            where: 'file_path = ?',
            whereArgs: [entity.path],
          );

          if (isTracked?.isEmpty ?? true) {
            try {
              final stat = await entity.stat();
              await entity.delete();
              freedSpace += stat.size;
              deletedFiles++;
            } catch (e) {
              print('Error deleting orphaned file ${entity.path}: $e');
            }
          }
        }
      }
    }

    return {'deleted_files': deletedFiles, 'freed_space': freedSpace};
  }

  /// Optimize database performance
  Future<void> _optimizeDatabase() async {
    try {
      // Vacuum database to reclaim space
      await _database?.execute('VACUUM;');

      // Analyze for query optimization
      await _database?.execute('ANALYZE;');

      print('Database optimization completed');
    } catch (e) {
      print('Error optimizing database: $e');
    }
  }

  /// Record cleanup statistics
  Future<void> _recordCleanupStats(Map<String, int> stats) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final storageStats = await getStorageStats();

    await _database?.insert('storage_stats', {
      'date': today,
      'total_size': storageStats['total_size'],
      'downloads_size': storageStats['downloads_size'],
      'cache_size': storageStats['cache_size'],
      'files_count': storageStats['files_count'],
      'cleanup_performed': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Get comprehensive storage statistics
  Future<Map<String, dynamic>> getStorageStats() async {
    int totalSize = 0;
    int downloadsSize = 0;
    int cacheSize = 0;
    int filesCount = 0;

    // Calculate downloads directory size
    final downloadsDir = Directory(_downloadsDirectory!);
    if (await downloadsDir.exists()) {
      await for (final entity in downloadsDir.list(recursive: true)) {
        if (entity is File) {
          try {
            final stat = await entity.stat();
            downloadsSize += stat.size;
            filesCount++;
          } catch (e) {
            // File might be inaccessible
          }
        }
      }
    }

    // Calculate cache directory size
    final cacheDir = Directory(_cacheDirectory!);
    if (await cacheDir.exists()) {
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          try {
            final stat = await entity.stat();
            cacheSize += stat.size;
            filesCount++;
          } catch (e) {
            // File might be inaccessible
          }
        }
      }
    }

    totalSize = downloadsSize + cacheSize;

    return {
      'total_size': totalSize,
      'downloads_size': downloadsSize,
      'cache_size': cacheSize,
      'files_count': filesCount,
      'max_storage_size': maxStorageSize,
      'max_cache_size': maxCacheSize,
      'usage_percentage': (totalSize / maxStorageSize * 100).round(),
      'cache_usage_percentage': (cacheSize / maxCacheSize * 100).round(),
      'downloads_directory': _downloadsDirectory,
      'cache_directory': _cacheDirectory,
    };
  }

  /// Sanitize filename for safe storage
  String _sanitizeFileName(String fileName) {
    // Remove or replace invalid characters
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .substring(0, min(fileName.length, 100)); // Limit length
  }

  /// Get file extension based on quality
  String _getFileExtension(String quality) {
    // Most video downloads are MP4
    return '.mp4';
  }

  /// Generate hash for cache file naming
  String _generateFileHash(String input) {
    return input.hashCode.abs().toString();
  }

  /// Delete specific download and its file
  Future<bool> deleteDownload(String downloadId) async {
    try {
      // Get download info
      final downloads = await _database?.query(
        'downloads',
        where: 'id = ?',
        whereArgs: [downloadId],
      );

      if (downloads?.isNotEmpty ?? false) {
        final download = downloads!.first;
        final filePath = download['download_path'] as String;

        // Delete file
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
        }

        // Remove from database
        await _database?.delete(
          'downloads',
          where: 'id = ?',
          whereArgs: [downloadId],
        );

        // Remove from file tracking
        await _database?.delete(
          'file_tracking',
          where: 'file_path = ?',
          whereArgs: [filePath],
        );

        return true;
      }
    } catch (e) {
      print('Error deleting download $downloadId: $e');
    }

    return false;
  }

  /// Get storage health score (0-100)
  Future<int> getStorageHealthScore() async {
    final stats = await getStorageStats();
    final usagePercentage = stats['usage_percentage'] as int;
    final cacheUsagePercentage = stats['cache_usage_percentage'] as int;

    // Calculate health score
    int score = 100;

    // Deduct points for high usage
    if (usagePercentage > 90) {
      score -= 30;
    } else if (usagePercentage > 70) {
      score -= 15;
    } else if (usagePercentage > 50) {
      score -= 5;
    }

    // Deduct points for high cache usage
    if (cacheUsagePercentage > 90) {
      score -= 20;
    } else if (cacheUsagePercentage > 70) {
      score -= 10;
    }

    // Check for orphaned files
    final orphanedCount = await _countOrphanedFiles();
    if (orphanedCount > 10) {
      score -= 15;
    } else if (orphanedCount > 5) {
      score -= 5;
    }

    return max(0, score);
  }

  /// Count orphaned files
  Future<int> _countOrphanedFiles() async {
    int count = 0;

    final downloadsDir = Directory(_downloadsDirectory!);
    if (await downloadsDir.exists()) {
      await for (final entity in downloadsDir.list(recursive: true)) {
        if (entity is File) {
          final isTracked = await _database?.query(
            'file_tracking',
            where: 'file_path = ?',
            whereArgs: [entity.path],
          );

          if (isTracked?.isEmpty ?? true) {
            count++;
          }
        }
      }
    }

    return count;
  }

  /// Dispose service and close database
  Future<void> dispose() async {
    await _database?.close();
    _database = null;
  }
}
