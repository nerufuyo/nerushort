import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../../data/services/video_processing_service.dart';
import '../../data/services/premium_feature_service.dart';
import '../../data/services/video_editing_service.dart';
import '../../domain/entities/video_info.dart';
import 'auth_providers.dart';

/// Provider for video processing service
final videoProcessingServiceProvider = Provider<VideoProcessingService>((ref) {
  return VideoProcessingService();
});

/// Provider for premium feature service
final premiumFeatureServiceProvider = Provider<PremiumFeatureService>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return PremiumFeatureService(userRepository);
});

/// Provider for video editing service
final videoEditingServiceProvider = Provider<VideoEditingService>((ref) {
  return VideoEditingService();
});

/// Provider for video processing queue state
final processingQueueProvider =
    StateNotifierProvider<
      ProcessingQueueNotifier,
      List<VideoProcessingProgress>
    >((ref) {
      final processingService = ref.watch(videoProcessingServiceProvider);
      return ProcessingQueueNotifier(processingService);
    });

/// Provider for video editing queue state
final editingQueueProvider =
    StateNotifierProvider<EditingQueueNotifier, List<VideoEditingProgress>>((
      ref,
    ) {
      final editingService = ref.watch(videoEditingServiceProvider);
      return EditingQueueNotifier(editingService);
    });

/// Provider for premium feature access state
final premiumFeatureAccessProvider =
    FutureProvider.family<bool, PremiumFeature>((ref, feature) async {
      final premiumService = ref.watch(premiumFeatureServiceProvider);

      switch (feature) {
        case PremiumFeature.hdDownload:
          return await premiumService.canAccessHDQuality();
        case PremiumFeature.watermarkRemoval:
          return await premiumService.canRemoveWatermark();
        case PremiumFeature.videoTrimming:
          return await premiumService.canAccessVideoTrimming();
        case PremiumFeature.unlimitedDownloads:
          // Check if user has premium for unlimited downloads
          final hasAccess = await premiumService.canAccessHDQuality();
          return hasAccess;
      }
    });

/// Provider for remaining quota for features
final featureQuotaProvider = FutureProvider.family<int, PremiumFeature>((
  ref,
  feature,
) async {
  final premiumService = ref.watch(premiumFeatureServiceProvider);
  return await premiumService.getRemainingQuota(feature);
});

/// Notifier for managing video processing queue
class ProcessingQueueNotifier
    extends StateNotifier<List<VideoProcessingProgress>> {
  final VideoProcessingService _processingService;

  ProcessingQueueNotifier(this._processingService) : super([]);

  /// Start watermark removal
  Future<void> startWatermarkRemoval({
    required String inputPath,
    required String outputPath,
    required VideoInfo videoInfo,
  }) async {
    try {
      await _processingService.removeWatermark(
        inputPath: inputPath,
        outputPath: outputPath,
        videoInfo: videoInfo,
      );
      _refreshQueue();
    } catch (e) {
      developer.log(
        'Failed to start watermark removal: $e',
        name: 'AdvancedFeatures',
      );
    }
  }

  /// Start quality enhancement
  Future<void> startQualityEnhancement({
    required String inputPath,
    required String outputPath,
    required VideoQuality targetQuality,
  }) async {
    try {
      await _processingService.enhanceQuality(
        inputPath: inputPath,
        outputPath: outputPath,
        targetQuality: targetQuality,
      );
      _refreshQueue();
    } catch (e) {
      developer.log(
        'Failed to start quality enhancement: $e',
        name: 'AdvancedFeatures',
      );
    }
  }

  /// Cancel processing operation
  Future<void> cancelProcessing(String processingId) async {
    try {
      await _processingService.cancelProcessing(processingId);
      _refreshQueue();
    } catch (e) {
      developer.log(
        'Failed to cancel processing: $e',
        name: 'AdvancedFeatures',
      );
    }
  }

  /// Refresh the processing queue
  void _refreshQueue() {
    final activeProcessing = _processingService.getActiveProcessing();
    state = activeProcessing;
  }
}

/// Notifier for managing video editing queue
class EditingQueueNotifier extends StateNotifier<List<VideoEditingProgress>> {
  final VideoEditingService _editingService;

  EditingQueueNotifier(this._editingService) : super([]);

  /// Start video trimming
  Future<void> startVideoTrimming({
    required String inputPath,
    required String outputPath,
    required Duration startTime,
    required Duration endTime,
    required VideoInfo videoInfo,
  }) async {
    try {
      await _editingService.trimVideo(
        inputPath: inputPath,
        outputPath: outputPath,
        startTime: startTime,
        endTime: endTime,
        videoInfo: videoInfo,
      );
      _refreshQueue();
    } catch (e) {
      developer.log(
        'Failed to start video trimming: $e',
        name: 'AdvancedFeatures',
      );
    }
  }

  /// Start custom watermark overlay
  Future<void> startWatermarkOverlay({
    required String inputPath,
    required String outputPath,
    required String watermarkText,
    required WatermarkPosition position,
    required WatermarkStyle style,
  }) async {
    try {
      await _editingService.addCustomWatermark(
        inputPath: inputPath,
        outputPath: outputPath,
        watermarkText: watermarkText,
        position: position,
        style: style,
      );
      _refreshQueue();
    } catch (e) {
      developer.log(
        'Failed to start watermark overlay: $e',
        name: 'AdvancedFeatures',
      );
    }
  }

  /// Start frame extraction
  Future<void> startFrameExtraction({
    required String inputPath,
    required String outputPath,
    required Duration timestamp,
  }) async {
    try {
      await _editingService.extractFrame(
        inputPath: inputPath,
        outputPath: outputPath,
        timestamp: timestamp,
      );
      _refreshQueue();
    } catch (e) {
      developer.log(
        'Failed to start frame extraction: $e',
        name: 'AdvancedFeatures',
      );
    }
  }

  /// Cancel editing operation
  Future<void> cancelEditing(String editingId) async {
    try {
      await _editingService.cancelEditing(editingId);
      _refreshQueue();
    } catch (e) {
      developer.log('Failed to cancel editing: $e', name: 'AdvancedFeatures');
    }
  }

  /// Refresh the editing queue
  void _refreshQueue() {
    final activeEditing = _editingService.getActiveEditing();
    state = activeEditing;
  }
}
