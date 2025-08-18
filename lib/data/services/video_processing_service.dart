import 'dart:async';
import '../../domain/entities/video_info.dart';
import '../../core/errors/app_error.dart';

/// Service for advanced video processing features
/// Following SRP - handles watermark removal and quality enhancement
class VideoProcessingService {
  final Map<String, StreamController<VideoProcessingProgress>> _processingControllers = {};
  final Map<String, VideoProcessingProgress> _activeProcessing = {};

  /// Remove watermark from downloaded video
  Future<String> removeWatermark({
    required String inputPath,
    required String outputPath,
    required VideoInfo videoInfo,
  }) async {
    final progressController = StreamController<VideoProcessingProgress>();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _processingControllers[id] = progressController;

    final initialProgress = VideoProcessingProgress(
      id: id,
      inputPath: inputPath,
      outputPath: outputPath,
      status: ProcessingStatus.starting,
      progress: 0.0,
      startedAt: DateTime.now(),
    );

    _activeProcessing[id] = initialProgress;
    progressController.add(initialProgress);

    try {
      // Simulate watermark removal process
      await _performWatermarkRemoval(id, inputPath, outputPath, progressController);
      
      final completedProgress = _activeProcessing[id]!.copyWith(
        status: ProcessingStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      
      progressController.add(completedProgress);
      progressController.close();
      
      _processingControllers.remove(id);
      _activeProcessing.remove(id);
      
      return outputPath;
    } catch (e) {
      final failedProgress = _activeProcessing[id]!.copyWith(
        status: ProcessingStatus.failed,
        errorMessage: e.toString(),
      );
      
      progressController.add(failedProgress);
      progressController.close();
      
      _processingControllers.remove(id);
      _activeProcessing.remove(id);
      
      throw VideoError(
        message: 'Watermark removal failed: ${e.toString()}',
        code: 'WATERMARK_REMOVAL_FAILED',
      );
    }
  }

  /// Enhance video quality (upscale to HD)
  Future<String> enhanceQuality({
    required String inputPath,
    required String outputPath,
    required VideoQuality targetQuality,
  }) async {
    final progressController = StreamController<VideoProcessingProgress>();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _processingControllers[id] = progressController;

    final initialProgress = VideoProcessingProgress(
      id: id,
      inputPath: inputPath,
      outputPath: outputPath,
      status: ProcessingStatus.starting,
      progress: 0.0,
      startedAt: DateTime.now(),
    );

    _activeProcessing[id] = initialProgress;
    progressController.add(initialProgress);

    try {
      // Simulate quality enhancement process
      await _performQualityEnhancement(id, inputPath, outputPath, targetQuality, progressController);
      
      final completedProgress = _activeProcessing[id]!.copyWith(
        status: ProcessingStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      
      progressController.add(completedProgress);
      progressController.close();
      
      _processingControllers.remove(id);
      _activeProcessing.remove(id);
      
      return outputPath;
    } catch (e) {
      final failedProgress = _activeProcessing[id]!.copyWith(
        status: ProcessingStatus.failed,
        errorMessage: e.toString(),
      );
      
      progressController.add(failedProgress);
      progressController.close();
      
      _processingControllers.remove(id);
      _activeProcessing.remove(id);
      
      throw VideoError(
        message: 'Quality enhancement failed: ${e.toString()}',
        code: 'QUALITY_ENHANCEMENT_FAILED',
      );
    }
  }

  /// Get processing progress stream
  Stream<VideoProcessingProgress>? getProcessingProgress(String processingId) {
    return _processingControllers[processingId]?.stream;
  }

  /// Cancel active processing
  Future<bool> cancelProcessing(String processingId) async {
    if (!_activeProcessing.containsKey(processingId)) {
      return false;
    }

    final progress = _activeProcessing[processingId]!;
    if (progress.status == ProcessingStatus.completed || 
        progress.status == ProcessingStatus.failed) {
      return false;
    }

    final cancelledProgress = progress.copyWith(
      status: ProcessingStatus.cancelled,
    );

    _processingControllers[processingId]?.add(cancelledProgress);
    _processingControllers[processingId]?.close();
    _processingControllers.remove(processingId);
    _activeProcessing.remove(processingId);

    return true;
  }

  /// Get all active processing tasks
  List<VideoProcessingProgress> getActiveProcessing() {
    return _activeProcessing.values.toList();
  }

  /// Private method to simulate watermark removal
  Future<void> _performWatermarkRemoval(
    String id,
    String inputPath,
    String outputPath,
    StreamController<VideoProcessingProgress> controller,
  ) async {
    // Simulate processing steps
    final steps = [
      'Analyzing video structure...',
      'Detecting watermark patterns...',
      'Applying removal algorithms...',
      'Rendering clean video...',
      'Finalizing output...',
    ];

    for (int i = 0; i < steps.length; i++) {
      if (!_activeProcessing.containsKey(id)) {
        // Processing was cancelled
        return;
      }

      await Future.delayed(const Duration(seconds: 2));
      
      final progress = (i + 1) / steps.length;
      final currentStep = steps[i];
      
      final updatedProgress = _activeProcessing[id]!.copyWith(
        status: ProcessingStatus.processing,
        progress: progress,
        currentStep: currentStep,
      );
      
      _activeProcessing[id] = updatedProgress;
      controller.add(updatedProgress);
    }
  }

  /// Private method to simulate quality enhancement
  Future<void> _performQualityEnhancement(
    String id,
    String inputPath,
    String outputPath,
    VideoQuality targetQuality,
    StreamController<VideoProcessingProgress> controller,
  ) async {
    // Simulate processing steps
    final steps = [
      'Analyzing source quality...',
      'Preparing enhancement algorithms...',
      'Upscaling resolution...',
      'Enhancing sharpness and clarity...',
      'Optimizing bitrate...',
      'Rendering enhanced video...',
    ];

    for (int i = 0; i < steps.length; i++) {
      if (!_activeProcessing.containsKey(id)) {
        // Processing was cancelled
        return;
      }

      await Future.delayed(const Duration(seconds: 3));
      
      final progress = (i + 1) / steps.length;
      final currentStep = steps[i];
      
      final updatedProgress = _activeProcessing[id]!.copyWith(
        status: ProcessingStatus.processing,
        progress: progress,
        currentStep: currentStep,
      );
      
      _activeProcessing[id] = updatedProgress;
      controller.add(updatedProgress);
    }
  }

  /// Dispose all active processing
  void dispose() {
    for (final controller in _processingControllers.values) {
      controller.close();
    }
    _processingControllers.clear();
    _activeProcessing.clear();
  }
}

/// Progress tracking for video processing operations
class VideoProcessingProgress {
  final String id;
  final String inputPath;
  final String outputPath;
  final ProcessingStatus status;
  final double progress; // 0.0 to 1.0
  final String? currentStep;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? errorMessage;

  const VideoProcessingProgress({
    required this.id,
    required this.inputPath,
    required this.outputPath,
    required this.status,
    required this.progress,
    this.currentStep,
    required this.startedAt,
    this.completedAt,
    this.errorMessage,
  });

  VideoProcessingProgress copyWith({
    String? id,
    String? inputPath,
    String? outputPath,
    ProcessingStatus? status,
    double? progress,
    String? currentStep,
    DateTime? startedAt,
    DateTime? completedAt,
    String? errorMessage,
  }) {
    return VideoProcessingProgress(
      id: id ?? this.id,
      inputPath: inputPath ?? this.inputPath,
      outputPath: outputPath ?? this.outputPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      currentStep: currentStep ?? this.currentStep,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Get progress percentage
  double get progressPercentage => progress * 100;

  /// Check if processing is active
  bool get isActive {
    return status == ProcessingStatus.processing || status == ProcessingStatus.starting;
  }

  /// Check if processing completed successfully
  bool get isCompleted => status == ProcessingStatus.completed;

  /// Check if processing failed
  bool get isFailed => status == ProcessingStatus.failed;

  /// Check if processing was cancelled
  bool get isCancelled => status == ProcessingStatus.cancelled;
}

/// Processing status enumeration
enum ProcessingStatus {
  starting,
  processing,
  completed,
  failed,
  cancelled,
}

/// Extension for ProcessingStatus
extension ProcessingStatusExtension on ProcessingStatus {
  String get displayName {
    switch (this) {
      case ProcessingStatus.starting:
        return 'Starting';
      case ProcessingStatus.processing:
        return 'Processing';
      case ProcessingStatus.completed:
        return 'Completed';
      case ProcessingStatus.failed:
        return 'Failed';
      case ProcessingStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isActive {
    return this == ProcessingStatus.processing || this == ProcessingStatus.starting;
  }
}
