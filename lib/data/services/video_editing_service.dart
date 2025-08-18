import 'dart:async';
import '../../domain/entities/video_info.dart';
import '../../core/errors/app_error.dart';

/// Service for video editing and trimming operations
/// Following SRP - handles video trimming and editing features
class VideoEditingService {
  final Map<String, StreamController<VideoEditingProgress>> _editingControllers = {};
  final Map<String, VideoEditingProgress> _activeEditing = {};

  VideoEditingService();

  /// Trim video to specified duration for shorts/clips
  Future<String> trimVideo({
    required String inputPath,
    required String outputPath,
    required Duration startTime,
    required Duration endTime,
    required VideoInfo videoInfo,
  }) async {
    final progressController = StreamController<VideoEditingProgress>();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _editingControllers[id] = progressController;

    // Validate trim parameters
    if (startTime >= endTime) {
      throw const ValidationError(
        message: 'Start time must be before end time',
        code: 'INVALID_TRIM_RANGE',
        field: 'trimRange',
      );
    }

    if (endTime > videoInfo.duration) {
      throw ValidationError(
        message: 'End time cannot exceed video duration (${videoInfo.duration.inSeconds}s)',
        code: 'TRIM_EXCEEDS_DURATION',
        field: 'endTime',
      );
    }

    final trimDuration = endTime - startTime;
    if (trimDuration > const Duration(minutes: 5)) {
      throw const ValidationError(
        message: 'Trimmed video cannot exceed 5 minutes',
        code: 'TRIM_TOO_LONG',
        field: 'duration',
      );
    }

    final initialProgress = VideoEditingProgress(
      id: id,
      inputPath: inputPath,
      outputPath: outputPath,
      operation: EditingOperation.trimming,
      status: EditingStatus.starting,
      progress: 0.0,
      startTime: startTime,
      endTime: endTime,
      startedAt: DateTime.now(),
    );

    _activeEditing[id] = initialProgress;
    progressController.add(initialProgress);

    try {
      // Perform trimming operation
      await _performVideoTrimming(id, inputPath, outputPath, startTime, endTime, progressController);
      
      final completedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      
      progressController.add(completedProgress);
      progressController.close();
      
      _editingControllers.remove(id);
      _activeEditing.remove(id);
      
      return outputPath;
    } catch (e) {
      final failedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.failed,
        errorMessage: e.toString(),
      );
      
      progressController.add(failedProgress);
      progressController.close();
      
      _editingControllers.remove(id);
      _activeEditing.remove(id);
      
      throw VideoError(
        message: 'Video trimming failed: ${e.toString()}',
        code: 'TRIMMING_FAILED',
      );
    }
  }

  /// Add custom watermark overlay to video
  Future<String> addCustomWatermark({
    required String inputPath,
    required String outputPath,
    required String watermarkText,
    required WatermarkPosition position,
    required WatermarkStyle style,
  }) async {
    final progressController = StreamController<VideoEditingProgress>();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _editingControllers[id] = progressController;

    final initialProgress = VideoEditingProgress(
      id: id,
      inputPath: inputPath,
      outputPath: outputPath,
      operation: EditingOperation.watermarking,
      status: EditingStatus.starting,
      progress: 0.0,
      startedAt: DateTime.now(),
    );

    _activeEditing[id] = initialProgress;
    progressController.add(initialProgress);

    try {
      // Perform watermark addition
      await _performWatermarkOverlay(id, inputPath, outputPath, watermarkText, position, style, progressController);
      
      final completedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      
      progressController.add(completedProgress);
      progressController.close();
      
      _editingControllers.remove(id);
      _activeEditing.remove(id);
      
      return outputPath;
    } catch (e) {
      final failedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.failed,
        errorMessage: e.toString(),
      );
      
      progressController.add(failedProgress);
      progressController.close();
      
      _editingControllers.remove(id);
      _activeEditing.remove(id);
      
      throw VideoError(
        message: 'Watermark overlay failed: ${e.toString()}',
        code: 'WATERMARK_OVERLAY_FAILED',
      );
    }
  }

  /// Extract specific frame as thumbnail
  Future<String> extractFrame({
    required String inputPath,
    required String outputPath,
    required Duration timestamp,
  }) async {
    final progressController = StreamController<VideoEditingProgress>();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _editingControllers[id] = progressController;

    final initialProgress = VideoEditingProgress(
      id: id,
      inputPath: inputPath,
      outputPath: outputPath,
      operation: EditingOperation.frameExtraction,
      status: EditingStatus.starting,
      progress: 0.0,
      startedAt: DateTime.now(),
    );

    _activeEditing[id] = initialProgress;
    progressController.add(initialProgress);

    try {
      // Perform frame extraction
      await _performFrameExtraction(id, inputPath, outputPath, timestamp, progressController);
      
      final completedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.completed,
        progress: 1.0,
        completedAt: DateTime.now(),
      );
      
      progressController.add(completedProgress);
      progressController.close();
      
      _editingControllers.remove(id);
      _activeEditing.remove(id);
      
      return outputPath;
    } catch (e) {
      final failedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.failed,
        errorMessage: e.toString(),
      );
      
      progressController.add(failedProgress);
      progressController.close();
      
      _editingControllers.remove(id);
      _activeEditing.remove(id);
      
      throw VideoError(
        message: 'Frame extraction failed: ${e.toString()}',
        code: 'FRAME_EXTRACTION_FAILED',
      );
    }
  }

  /// Get editing progress stream
  Stream<VideoEditingProgress>? getEditingProgress(String editingId) {
    return _editingControllers[editingId]?.stream;
  }

  /// Cancel active editing operation
  Future<bool> cancelEditing(String editingId) async {
    if (!_activeEditing.containsKey(editingId)) {
      return false;
    }

    final progress = _activeEditing[editingId]!;
    if (progress.status == EditingStatus.completed || 
        progress.status == EditingStatus.failed) {
      return false;
    }

    final cancelledProgress = progress.copyWith(
      status: EditingStatus.cancelled,
    );

    _editingControllers[editingId]?.add(cancelledProgress);
    _editingControllers[editingId]?.close();
    _editingControllers.remove(editingId);
    _activeEditing.remove(editingId);

    return true;
  }

  /// Get all active editing operations
  List<VideoEditingProgress> getActiveEditing() {
    return _activeEditing.values.toList();
  }

  /// Private method to simulate video trimming
  Future<void> _performVideoTrimming(
    String id,
    String inputPath,
    String outputPath,
    Duration startTime,
    Duration endTime,
    StreamController<VideoEditingProgress> controller,
  ) async {
    final steps = [
      'Analyzing video timeline...',
      'Seeking to start position...',
      'Extracting video segment...',
      'Processing audio track...',
      'Encoding trimmed video...',
      'Finalizing output...',
    ];

    for (int i = 0; i < steps.length; i++) {
      if (!_activeEditing.containsKey(id)) {
        return; // Cancelled
      }

      await Future.delayed(const Duration(seconds: 2));
      
      final progress = (i + 1) / steps.length;
      final currentStep = steps[i];
      
      final updatedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.processing,
        progress: progress,
        currentStep: currentStep,
      );
      
      _activeEditing[id] = updatedProgress;
      controller.add(updatedProgress);
    }
  }

  /// Private method to simulate watermark overlay
  Future<void> _performWatermarkOverlay(
    String id,
    String inputPath,
    String outputPath,
    String watermarkText,
    WatermarkPosition position,
    WatermarkStyle style,
    StreamController<VideoEditingProgress> controller,
  ) async {
    final steps = [
      'Preparing watermark overlay...',
      'Analyzing video dimensions...',
      'Positioning watermark...',
      'Applying text styling...',
      'Rendering overlay...',
      'Finalizing video...',
    ];

    for (int i = 0; i < steps.length; i++) {
      if (!_activeEditing.containsKey(id)) {
        return; // Cancelled
      }

      await Future.delayed(const Duration(seconds: 2));
      
      final progress = (i + 1) / steps.length;
      final currentStep = steps[i];
      
      final updatedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.processing,
        progress: progress,
        currentStep: currentStep,
      );
      
      _activeEditing[id] = updatedProgress;
      controller.add(updatedProgress);
    }
  }

  /// Private method to simulate frame extraction
  Future<void> _performFrameExtraction(
    String id,
    String inputPath,
    String outputPath,
    Duration timestamp,
    StreamController<VideoEditingProgress> controller,
  ) async {
    final steps = [
      'Seeking to timestamp...',
      'Extracting frame...',
      'Optimizing image quality...',
      'Saving thumbnail...',
    ];

    for (int i = 0; i < steps.length; i++) {
      if (!_activeEditing.containsKey(id)) {
        return; // Cancelled
      }

      await Future.delayed(const Duration(milliseconds: 500));
      
      final progress = (i + 1) / steps.length;
      final currentStep = steps[i];
      
      final updatedProgress = _activeEditing[id]!.copyWith(
        status: EditingStatus.processing,
        progress: progress,
        currentStep: currentStep,
      );
      
      _activeEditing[id] = updatedProgress;
      controller.add(updatedProgress);
    }
  }

  /// Dispose all active editing operations
  void dispose() {
    for (final controller in _editingControllers.values) {
      controller.close();
    }
    _editingControllers.clear();
    _activeEditing.clear();
  }
}

/// Progress tracking for video editing operations
class VideoEditingProgress {
  final String id;
  final String inputPath;
  final String outputPath;
  final EditingOperation operation;
  final EditingStatus status;
  final double progress; // 0.0 to 1.0
  final String? currentStep;
  final Duration? startTime; // For trimming
  final Duration? endTime; // For trimming
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? errorMessage;

  const VideoEditingProgress({
    required this.id,
    required this.inputPath,
    required this.outputPath,
    required this.operation,
    required this.status,
    required this.progress,
    this.currentStep,
    this.startTime,
    this.endTime,
    required this.startedAt,
    this.completedAt,
    this.errorMessage,
  });

  VideoEditingProgress copyWith({
    String? id,
    String? inputPath,
    String? outputPath,
    EditingOperation? operation,
    EditingStatus? status,
    double? progress,
    String? currentStep,
    Duration? startTime,
    Duration? endTime,
    DateTime? startedAt,
    DateTime? completedAt,
    String? errorMessage,
  }) {
    return VideoEditingProgress(
      id: id ?? this.id,
      inputPath: inputPath ?? this.inputPath,
      outputPath: outputPath ?? this.outputPath,
      operation: operation ?? this.operation,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      currentStep: currentStep ?? this.currentStep,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Get progress percentage
  double get progressPercentage => progress * 100;

  /// Check if editing is active
  bool get isActive {
    return status == EditingStatus.processing || status == EditingStatus.starting;
  }

  /// Check if editing completed successfully
  bool get isCompleted => status == EditingStatus.completed;

  /// Check if editing failed
  bool get isFailed => status == EditingStatus.failed;

  /// Get trim duration (if trimming operation)
  Duration? get trimDuration {
    if (operation == EditingOperation.trimming && startTime != null && endTime != null) {
      return endTime! - startTime!;
    }
    return null;
  }
}

/// Editing operation types
enum EditingOperation {
  trimming,
  watermarking,
  frameExtraction,
}

/// Editing status enumeration
enum EditingStatus {
  starting,
  processing,
  completed,
  failed,
  cancelled,
}

/// Watermark position options
enum WatermarkPosition {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  center,
}

/// Watermark style configuration
class WatermarkStyle {
  final double fontSize;
  final String fontColor;
  final String backgroundColor;
  final double opacity;
  final double padding;

  const WatermarkStyle({
    this.fontSize = 24.0,
    this.fontColor = '#FFFFFF',
    this.backgroundColor = '#000000',
    this.opacity = 0.7,
    this.padding = 10.0,
  });
}

/// Extensions for enums
extension EditingOperationExtension on EditingOperation {
  String get displayName {
    switch (this) {
      case EditingOperation.trimming:
        return 'Video Trimming';
      case EditingOperation.watermarking:
        return 'Watermark Overlay';
      case EditingOperation.frameExtraction:
        return 'Frame Extraction';
    }
  }
}

extension EditingStatusExtension on EditingStatus {
  String get displayName {
    switch (this) {
      case EditingStatus.starting:
        return 'Starting';
      case EditingStatus.processing:
        return 'Processing';
      case EditingStatus.completed:
        return 'Completed';
      case EditingStatus.failed:
        return 'Failed';
      case EditingStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isActive {
    return this == EditingStatus.processing || this == EditingStatus.starting;
  }
}

extension WatermarkPositionExtension on WatermarkPosition {
  String get displayName {
    switch (this) {
      case WatermarkPosition.topLeft:
        return 'Top Left';
      case WatermarkPosition.topRight:
        return 'Top Right';
      case WatermarkPosition.bottomLeft:
        return 'Bottom Left';
      case WatermarkPosition.bottomRight:
        return 'Bottom Right';
      case WatermarkPosition.center:
        return 'Center';
    }
  }
}
