import 'package:firebase_analytics/firebase_analytics.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart'; // Temporarily disabled
// import 'package:firebase_performance/firebase_performance.dart'; // Temporarily disabled
import 'package:flutter/foundation.dart';
import '../utils/log_service.dart';

/// Comprehensive analytics service for production monitoring
/// Tracks user behavior, performance metrics, and crash reporting
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  late final FirebaseAnalytics _analytics;
  // late final FirebaseCrashlytics _crashlytics; // Temporarily disabled
  // late final FirebasePerformance _performance; // Temporarily disabled

  bool _isInitialized = false;

  /// Initialize analytics services
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _analytics = FirebaseAnalytics.instance;
      // _crashlytics = FirebaseCrashlytics.instance; // Temporarily disabled
      // _performance = FirebasePerformance.instance; // Temporarily disabled

      // Enable crash collection in release mode
      // await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode); // Temporarily disabled

      // Set custom keys for crash reporting
      // await _crashlytics.setCustomKey('app_version', '1.0.0'); // Temporarily disabled
      // await _crashlytics.setCustomKey(
      //   'build_mode',
      //   kDebugMode ? 'debug' : 'release',
      // ); // Temporarily disabled

      // Enable performance monitoring
      // await _performance.setPerformanceCollectionEnabled(!kDebugMode); // Temporarily disabled

      _isInitialized = true;

      // Log initialization
      await logEvent(
        'analytics_initialized',
        parameters: {
          'timestamp': DateTime.now().toIso8601String(),
          'debug_mode': kDebugMode,
        },
      );

      LogService.info(
        'Analytics service initialized successfully',
        tag: 'AnalyticsService',
      );
    } catch (e) {
      LogService.error(
        'Error initializing analytics',
        tag: 'AnalyticsService',
        error: e,
      );
      // Don't throw - analytics failure shouldn't break the app
    }
  }

  /// Log custom events for user behavior tracking
  Future<void> logEvent(
    String eventName, {
    Map<String, Object>? parameters,
  }) async {
    if (!_isInitialized) return;

    try {
      await _analytics.logEvent(name: eventName, parameters: parameters);
    } catch (e) {
      LogService.error(
        'Error logging event $eventName',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Track screen views
  Future<void> logScreenView(String screenName, {String? screenClass}) async {
    if (!_isInitialized) return;

    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass ?? screenName,
      );
    } catch (e) {
      LogService.error(
        'Error logging screen view $screenName',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Track user properties
  Future<void> setUserProperty(String name, String value) async {
    if (!_isInitialized) return;

    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e) {
      LogService.error(
        'Error setting user property $name',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Set user identifier for crash reporting
  Future<void> setUserId(String userId) async {
    if (!_isInitialized) return;

    try {
      await _analytics.setUserId(id: userId);
      // await _crashlytics.setUserIdentifier(userId); // Temporarily disabled
    } catch (e) {
      LogService.error(
        'Error setting user ID',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Log download events
  Future<void> logDownloadStarted({
    required String platform,
    required String quality,
    required String videoId,
    bool isHd = false,
    bool removeWatermark = false,
  }) async {
    await logEvent(
      'download_started',
      parameters: {
        'platform': platform,
        'quality': quality,
        'video_id': videoId,
        'is_hd': isHd,
        'remove_watermark': removeWatermark,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log download completion
  Future<void> logDownloadCompleted({
    required String platform,
    required String quality,
    required String videoId,
    required int fileSizeBytes,
    required int durationSeconds,
    bool isHd = false,
    bool removeWatermark = false,
  }) async {
    await logEvent(
      'download_completed',
      parameters: {
        'platform': platform,
        'quality': quality,
        'video_id': videoId,
        'file_size_mb': (fileSizeBytes / (1024 * 1024)).round(),
        'duration_seconds': durationSeconds,
        'is_hd': isHd,
        'remove_watermark': removeWatermark,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log download failures
  Future<void> logDownloadFailed({
    required String platform,
    required String quality,
    required String videoId,
    required String errorType,
    required String errorMessage,
  }) async {
    await logEvent(
      'download_failed',
      parameters: {
        'platform': platform,
        'quality': quality,
        'video_id': videoId,
        'error_type': errorType,
        'error_message': errorMessage,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );

    // Also log to crashlytics for detailed error tracking
    // await _crashlytics.recordError( // Temporarily disabled
    //   Exception('Download failed: $errorMessage'),
    //   null,
    //   fatal: false,
    //   information: [
    //     DiagnosticsProperty('platform', platform),
    //     DiagnosticsProperty('quality', quality),
    //     DiagnosticsProperty('video_id', videoId),
    //     DiagnosticsProperty('error_type', errorType),
    //   ],
    // ); // Temporarily disabled
  }

  /// Log video editing events
  Future<void> logVideoEditingStarted({
    required String operation,
    required String videoId,
    required int videoDurationSeconds,
  }) async {
    await logEvent(
      'video_editing_started',
      parameters: {
        'operation': operation,
        'video_id': videoId,
        'video_duration_seconds': videoDurationSeconds,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log premium feature usage
  Future<void> logPremiumFeatureUsed({
    required String featureName,
    required String userTier,
    bool isTrialUse = false,
  }) async {
    await logEvent(
      'premium_feature_used',
      parameters: {
        'feature_name': featureName,
        'user_tier': userTier,
        'is_trial_use': isTrialUse,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log ad viewing events
  Future<void> logAdViewed({
    required String adType,
    required String placement,
    bool isRewarded = false,
  }) async {
    await logEvent(
      'ad_viewed',
      parameters: {
        'ad_type': adType,
        'placement': placement,
        'is_rewarded': isRewarded,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log subscription events
  Future<void> logSubscriptionEvent({
    required String eventType, // started, completed, cancelled, expired
    required String planType,
    String? revenue,
  }) async {
    final parameters = <String, Object>{
      'event_type': eventType,
      'plan_type': planType,
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (revenue != null) {
      parameters['revenue'] = revenue;
    }

    await logEvent('subscription_event', parameters: parameters);
  }

  /// Log performance metrics
  Future<void> logPerformanceMetric({
    required String metricName,
    required double value,
    String? unit,
  }) async {
    await logEvent(
      'performance_metric',
      parameters: {
        'metric_name': metricName,
        'value': value,
        'unit': unit ?? '',
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log app startup performance
  Future<void> logAppStartup({
    required int startupTimeMs,
    required String startupType, // cold, warm, hot
  }) async {
    await logEvent(
      'app_startup',
      parameters: {
        'startup_time_ms': startupTimeMs,
        'startup_type': startupType,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Create and start a performance trace
  dynamic startTrace(String traceName) {
    // return _performance.newTrace(traceName); // Temporarily disabled
    LogService.info('Performance trace started: $traceName', tag: 'Analytics');
    return null; // Return null when Firebase Performance is disabled
  }

  /// Record non-fatal errors
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    Map<String, dynamic>? context,
    bool fatal = false,
  }) async {
    if (!_isInitialized) return;

    try {
      final information = <DiagnosticsNode>[];

      if (context != null) {
        for (final entry in context.entries) {
          information.add(DiagnosticsProperty(entry.key, entry.value));
        }
      }

      // await _crashlytics.recordError( // Temporarily disabled
      //   exception,
      //   stackTrace,
      //   fatal: fatal,
      //   information: information,
      // ); // Temporarily disabled
      LogService.error('Error recorded: $exception', tag: 'AnalyticsService'); // Temporary logging
    } catch (e) {
      LogService.error(
        'Error recording crash',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Record Flutter errors
  Future<void> recordFlutterError(FlutterErrorDetails errorDetails) async {
    if (!_isInitialized) return;

    try {
      // await _crashlytics.recordFlutterFatalError(errorDetails); // Temporarily disabled
      LogService.error('Flutter error: ${errorDetails.exception}', tag: 'AnalyticsService'); // Temporary logging
    } catch (e) {
      LogService.error(
        'Error recording Flutter error',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Set custom crash keys for debugging
  Future<void> setCrashKey(String key, String value) async {
    if (!_isInitialized) return;

    try {
      // await _crashlytics.setCustomKey(key, value); // Temporarily disabled
      LogService.info('Custom key set: $key = $value', tag: 'AnalyticsService'); // Temporary logging
    } catch (e) {
      LogService.error(
        'Error setting crash key $key',
        tag: 'AnalyticsService',
        error: e,
      );
    }
  }

  /// Log user engagement metrics
  Future<void> logUserEngagement({
    required int sessionDurationSeconds,
    required int downloadsThisSession,
    required int editsThisSession,
  }) async {
    await logEvent(
      'user_engagement',
      parameters: {
        'session_duration_seconds': sessionDurationSeconds,
        'downloads_this_session': downloadsThisSession,
        'edits_this_session': editsThisSession,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log app configuration for debugging
  Future<void> logAppConfiguration({
    required String appVersion,
    required String buildNumber,
    required String platform,
    required String deviceModel,
    required String osVersion,
  }) async {
    await logEvent(
      'app_configuration',
      parameters: {
        'app_version': appVersion,
        'build_number': buildNumber,
        'platform': platform,
        'device_model': deviceModel,
        'os_version': osVersion,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );

    // Also set as user properties for better segmentation
    await setUserProperty('app_version', appVersion);
    await setUserProperty('platform', platform);
    await setUserProperty('device_model', deviceModel);
  }

  /// Get current session ID for tracking
  String get sessionId => DateTime.now().millisecondsSinceEpoch.toString();

  /// Log feature discovery (when users find new features)
  Future<void> logFeatureDiscovery({
    required String featureName,
    required String discoveryMethod, // navigation, search, tooltip, etc.
  }) async {
    await logEvent(
      'feature_discovery',
      parameters: {
        'feature_name': featureName,
        'discovery_method': discoveryMethod,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Log user feedback and ratings
  Future<void> logUserFeedback({
    required int rating,
    String? feedback,
    required String context, // download, editing, general
  }) async {
    final parameters = <String, Object>{
      'rating': rating,
      'context': context,
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (feedback != null && feedback.isNotEmpty) {
      parameters['has_feedback'] = true;
      parameters['feedback_length'] = feedback.length;
    }

    await logEvent('user_feedback', parameters: parameters);
  }

  /// Log app crashes manually (for custom crash detection)
  Future<void> logCustomCrash({
    required String crashType,
    required String errorMessage,
    Map<String, dynamic>? additionalData,
  }) async {
    await recordError(
      Exception('Custom crash: $crashType - $errorMessage'),
      StackTrace.current,
      context: {
        'crash_type': crashType,
        'error_message': errorMessage,
        ...?additionalData,
      },
      fatal: false,
    );
  }

  /// Dispose of analytics service
  void dispose() {
    // Firebase services don't need explicit disposal
    _isInitialized = false;
  }
}

/// Analytics events constants for consistency
class AnalyticsEvents {
  // App lifecycle
  static const String appStarted = 'app_started';
  static const String appBackgrounded = 'app_backgrounded';
  static const String appResumed = 'app_resumed';

  // Download events
  static const String downloadStarted = 'download_started';
  static const String downloadCompleted = 'download_completed';
  static const String downloadFailed = 'download_failed';
  static const String downloadCancelled = 'download_cancelled';

  // Video processing
  static const String videoProcessingStarted = 'video_processing_started';
  static const String videoProcessingCompleted = 'video_processing_completed';
  static const String videoProcessingFailed = 'video_processing_failed';

  // User interactions
  static const String urlPasted = 'url_pasted';
  static const String qualitySelected = 'quality_selected';
  static const String shareClicked = 'share_clicked';
  static const String settingsOpened = 'settings_opened';

  // Premium features
  static const String premiumFeatureAttempted = 'premium_feature_attempted';
  static const String premiumFeatureUsed = 'premium_feature_used';
  static const String subscriptionStarted = 'subscription_started';

  // Ads
  static const String adShown = 'ad_shown';
  static const String adClicked = 'ad_clicked';
  static const String rewardedAdCompleted = 'rewarded_ad_completed';

  // Errors
  static const String errorOccurred = 'error_occurred';
  static const String crashDetected = 'crash_detected';
}

/// User properties constants
class UserProperties {
  static const String userTier = 'user_tier';
  static const String totalDownloads = 'total_downloads';
  static const String totalEdits = 'total_edits';
  static const String favoriteQuality = 'favorite_quality';
  static const String mostUsedPlatform = 'most_used_platform';
  static const String subscriptionStatus = 'subscription_status';
  static const String appVersion = 'app_version';
  static const String platform = 'platform';
  static const String deviceModel = 'device_model';
  static const String registrationDate = 'registration_date';
  static const String lastActiveDate = 'last_active_date';
}
