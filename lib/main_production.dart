import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_crashlytics/firebase_crashlytics.dart'; // Temporarily disabled for iOS
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import 'core/services/analytics_service.dart';
import 'core/services/production_config_service.dart';
import 'data/services/optimized_storage_service.dart';
import 'data/services/optimized_network_service.dart';
import 'presentation/widgets/performance_monitor_widget.dart';
import 'presentation/app/nerushort_app.dart';
import 'core/utils/log_service.dart';

/// Main application entry point with production-ready initialization
Future<void> main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize production configuration
  final configService = ProductionConfigService();
  await configService.initialize();

  // Initialize Firebase if enabled
  if (configService.analyticsEnabled) {
    await Firebase.initializeApp();
  }

  // Setup basic error handling (without Crashlytics for now)
  FlutterError.onError = (errorDetails) {
    LogService.error(
      'Flutter Error: ${errorDetails.exception}',
      error: errorDetails.exception,
      stackTrace: errorDetails.stack,
    );
    if (kDebugMode) {
      FlutterError.presentError(errorDetails);
    }
  };

  // Pass all uncaught asynchronous errors to logging
  PlatformDispatcher.instance.onError = (error, stack) {
    LogService.error('Platform Error: $error', error: error, stackTrace: stack);
    return true;
  };

  // Initialize analytics service
  final analyticsService = AnalyticsService();
  if (configService.analyticsEnabled) {
    await analyticsService.initialize();
  }

  // Initialize optimized services
  await OptimizedStorageService().initialize();
  OptimizedNetworkService().initialize();

  // Initialize localization
  await EasyLocalization.ensureInitialized();

  // Log app startup
  final startupStopwatch = Stopwatch()..start();

  // Run the app with error handling
  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('id', 'ID')],
        path: 'assets/localization',
        fallbackLocale: const Locale('en', 'US'),
        child: ProductionReadyApp(
          configService: configService,
          analyticsService: analyticsService,
          startupTime: startupStopwatch.elapsedMilliseconds,
        ),
      ),
    ),
  );
}

/// Production-ready app wrapper with monitoring and configuration
class ProductionReadyApp extends ConsumerStatefulWidget {
  final ProductionConfigService configService;
  final AnalyticsService analyticsService;
  final int startupTime;

  const ProductionReadyApp({
    super.key,
    required this.configService,
    required this.analyticsService,
    required this.startupTime,
  });

  @override
  ConsumerState<ProductionReadyApp> createState() => _ProductionReadyAppState();
}

class _ProductionReadyAppState extends ConsumerState<ProductionReadyApp>
    with WidgetsBindingObserver {
  late final DateTime _appStartTime;
  DateTime? _backgroundTime;

  @override
  void initState() {
    super.initState();
    _appStartTime = DateTime.now();
    WidgetsBinding.instance.addObserver(this);

    // Log app startup after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _logAppStartup();
      _logAppConfiguration();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        _handleAppResumed();
        break;
      case AppLifecycleState.paused:
        _handleAppPaused();
        break;
      case AppLifecycleState.detached:
        _handleAppDetached();
        break;
      case AppLifecycleState.inactive:
        // App is transitioning between states
        break;
      case AppLifecycleState.hidden:
        // App is hidden but still running
        break;
    }
  }

  void _handleAppResumed() {
    widget.analyticsService.logEvent(
      AnalyticsEvents.appResumed,
      parameters: {
        'session_duration_before_background': _backgroundTime != null
            ? DateTime.now().difference(_backgroundTime!).inSeconds
            : 0,
      },
    );
    _backgroundTime = null;
  }

  void _handleAppPaused() {
    _backgroundTime = DateTime.now();
    final sessionDuration = DateTime.now().difference(_appStartTime).inSeconds;

    widget.analyticsService.logEvent(
      AnalyticsEvents.appBackgrounded,
      parameters: {'session_duration_seconds': sessionDuration},
    );
  }

  void _handleAppDetached() {
    final totalSessionDuration = DateTime.now()
        .difference(_appStartTime)
        .inSeconds;

    widget.analyticsService.logUserEngagement(
      sessionDurationSeconds: totalSessionDuration,
      downloadsThisSession: 0, // TODO: Get from download service
      editsThisSession: 0, // TODO: Get from editing service
    );
  }

  void _logAppStartup() {
    final startupType = widget.startupTime < 1000
        ? 'hot'
        : widget.startupTime < 3000
        ? 'warm'
        : 'cold';

    widget.analyticsService.logAppStartup(
      startupTimeMs: widget.startupTime,
      startupType: startupType,
    );
  }

  void _logAppConfiguration() {
    widget.analyticsService.logAppConfiguration(
      appVersion: widget.configService.appVersion,
      buildNumber: widget.configService.buildNumber,
      platform: defaultTargetPlatform.name,
      deviceModel: 'Unknown', // TODO: Get actual device info
      osVersion: 'Unknown', // TODO: Get actual OS version
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrap with performance monitor in debug mode
    Widget app = NeruShortApp(
      configService: widget.configService,
      analyticsService: widget.analyticsService,
    );

    // Add performance monitoring in debug/development mode
    if (widget.configService.isDevelopment ||
        widget.configService.performanceMonitoringEnabled) {
      app = PerformanceMonitorWidget(
        showInProduction: widget.configService.performanceMonitoringEnabled,
        updateInterval: const Duration(seconds: 1),
        child: app,
      );
    }

    return app;
  }
}

/// Global error handler for production
class ProductionErrorHandler {
  static void initialize(AnalyticsService analyticsService) {
    // Handle Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      // Log to analytics
      analyticsService.recordFlutterError(details);

      // Log to console in debug mode
      if (kDebugMode) {
        FlutterError.presentError(details);
      }
    };

    // Handle errors outside Flutter framework
    PlatformDispatcher.instance.onError = (error, stack) {
      analyticsService.recordError(
        error,
        stack,
        context: {
          'error_type': 'platform_dispatcher',
          'error_source': 'outside_flutter_framework',
        },
        fatal: true,
      );

      return true;
    };
  }

  /// Custom error reporting for business logic errors
  static void reportBusinessError(
    String errorType,
    String errorMessage,
    StackTrace? stackTrace,
    AnalyticsService analyticsService, {
    Map<String, dynamic>? additionalContext,
  }) {
    analyticsService.recordError(
      Exception('Business Error: $errorType - $errorMessage'),
      stackTrace ?? StackTrace.current,
      context: {
        'error_type': errorType,
        'error_category': 'business_logic',
        ...?additionalContext,
      },
      fatal: false,
    );
  }
}

/// Production initialization helper
class ProductionInitializer {
  /// Validate production readiness
  static Future<bool> validateProductionReadiness(
    ProductionConfigService configService,
  ) async {
    final errors = configService.validateConfiguration();

    if (errors.isNotEmpty) {
      print('Production validation failed:');
      for (final error in errors) {
        print('  - $error');
      }
      return false;
    }

    // Additional production checks
    if (configService.isProduction) {
      // Check if required production services are available
      if (configService.supabaseUrl.isEmpty) {
        print('Production error: Supabase URL not configured');
        return false;
      }

      if (configService.firebaseProjectId.isEmpty) {
        print('Production error: Firebase project not configured');
        return false;
      }
    }

    return true;
  }

  /// Initialize production services
  static Future<void> initializeProductionServices(
    ProductionConfigService configService,
    AnalyticsService analyticsService,
  ) async {
    // Initialize error handling
    ProductionErrorHandler.initialize(analyticsService);

    // Log initialization success
    analyticsService.logEvent(
      'production_services_initialized',
      parameters: {
        'environment': configService.currentEnvironment.name,
        'analytics_enabled': configService.analyticsEnabled,
        'crash_reporting_enabled': configService.crashReportingEnabled,
        'ads_enabled': configService.adsEnabled,
      },
    );

    print(
      'Production services initialized for ${configService.currentEnvironment.name}',
    );
  }
}
