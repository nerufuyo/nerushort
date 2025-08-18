import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// Service for managing beta testing and feedback collection
class BetaTestingService {
  static final BetaTestingService _instance = BetaTestingService._internal();
  factory BetaTestingService() => _instance;
  BetaTestingService._internal();

  bool _isInitialized = false;
  bool _isBetaBuild = false;
  String? _testerId;
  Map<String, dynamic>? _deviceInfo;

  /// Initialize the beta testing service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _checkIfBetaBuild();
      await _collectDeviceInfo();
      await _generateTesterId();
      
      _isInitialized = true;
      
      if (kDebugMode) {
        print('✅ BetaTestingService initialized successfully');
        print('📱 Is Beta Build: $_isBetaBuild');
        print('🆔 Tester ID: $_testerId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Failed to initialize BetaTestingService: $e');
      }
    }
  }

  /// Check if this is a beta build
  Future<void> _checkIfBetaBuild() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      
      // Check if this is a beta build based on build signature or version
      _isBetaBuild = packageInfo.buildSignature.contains('beta') ||
                    packageInfo.version.contains('beta') ||
                    packageInfo.buildNumber.contains('beta') ||
                    kDebugMode; // Consider debug builds as beta
                    
    } catch (e) {
      _isBetaBuild = kDebugMode; // Default to debug mode status
      if (kDebugMode) {
        print('⚠️ Could not determine beta build status: $e');
      }
    }
  }

  /// Generate a unique tester ID
  Future<void> _generateTesterId() async {
    try {
      // Create a unique tester ID based on device info and app info
      final deviceId = _deviceInfo?['deviceId'] ?? 'unknown';
      final appVersion = _deviceInfo?['appVersion'] ?? '1.0.0';
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      _testerId = 'tester_${deviceId}_${appVersion}_$timestamp'.hashCode.toString();
    } catch (e) {
      _testerId = 'tester_unknown_${DateTime.now().millisecondsSinceEpoch}';
      if (kDebugMode) {
        print('⚠️ Could not generate tester ID: $e');
      }
    }
  }

  /// Collect device information for beta testing
  Future<void> _collectDeviceInfo() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      final packageInfo = await PackageInfo.fromPlatform();
      
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        _deviceInfo = {
          'platform': 'android',
          'device': androidInfo.device,
          'model': androidInfo.model,
          'manufacturer': androidInfo.manufacturer,
          'androidVersion': androidInfo.version.release,
          'apiLevel': androidInfo.version.sdkInt,
          'brand': androidInfo.brand,
          'hardware': androidInfo.hardware,
          'deviceId': androidInfo.id,
          'appVersion': packageInfo.version,
          'buildNumber': packageInfo.buildNumber,
        };
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        _deviceInfo = {
          'platform': 'ios',
          'device': iosInfo.model,
          'systemName': iosInfo.systemName,
          'systemVersion': iosInfo.systemVersion,
          'name': iosInfo.name,
          'deviceId': iosInfo.identifierForVendor ?? 'unknown',
          'appVersion': packageInfo.version,
          'buildNumber': packageInfo.buildNumber,
        };
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Could not collect device info: $e');
      }
    }
  }

  /// Check for app updates (simplified version for beta testing)
  Future<void> checkForUpdates() async {
    if (!_isBetaBuild || !_isInitialized) return;

    try {
      // In a real implementation, this would check your backend for updates
      // For now, we'll simulate the check
      final hasUpdate = await _simulateUpdateCheck();
      
      if (hasUpdate) {
        if (kDebugMode) {
          print('🔄 Beta update available (simulated)');
        }
        
        // Log the update check event
        await logBetaEvent(
          event: 'beta_update_available',
          parameters: {'update_version': 'simulated_version'},
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Error checking for updates: $e');
      }
    }
  }

  /// Simulate update check for beta testing
  Future<bool> _simulateUpdateCheck() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Return false for now (no updates available)
    return false;
  }

  /// Collect and send feedback
  Future<void> submitFeedback({
    required String feedback,
    required String category,
    Map<String, dynamic>? additionalData,
  }) async {
    if (!_isInitialized) return;

    try {
      final feedbackData = {
        'feedback': feedback,
        'category': category,
        'testerId': _testerId,
        'deviceInfo': _deviceInfo,
        'timestamp': DateTime.now().toIso8601String(),
        'appVersion': _deviceInfo?['appVersion'],
        'buildNumber': _deviceInfo?['buildNumber'],
        'isBetaBuild': _isBetaBuild,
        ...?additionalData,
      };

      // Send feedback to your backend or analytics service
      await _sendFeedbackToBackend(feedbackData);
      
      if (kDebugMode) {
        print('📤 Feedback submitted: ${jsonEncode(feedbackData)}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error submitting feedback: $e');
      }
    }
  }

  /// Send feedback to backend
  Future<void> _sendFeedbackToBackend(Map<String, dynamic> feedbackData) async {
    // Implement your feedback submission logic here
    // This could be sent to Supabase, Firebase, or your custom backend
    
    // For now, we'll just log it
    if (kDebugMode) {
      print('📊 Feedback data prepared for backend: ${jsonEncode(feedbackData)}');
    }
  }

  /// Log beta testing event
  Future<void> logBetaEvent({
    required String event,
    Map<String, dynamic>? parameters,
  }) async {
    if (!_isBetaBuild || !_isInitialized) return;

    try {
      final eventData = {
        'event': event,
        'testerId': _testerId,
        'timestamp': DateTime.now().toIso8601String(),
        'deviceInfo': _deviceInfo,
        ...?parameters,
      };

      // Log to analytics or your tracking system
      if (kDebugMode) {
        print('📈 Beta event logged: ${jsonEncode(eventData)}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error logging beta event: $e');
      }
    }
  }

  /// Get beta build information
  Map<String, dynamic> getBetaBuildInfo() {
    return {
      'isBetaBuild': _isBetaBuild,
      'testerId': _testerId,
      'deviceInfo': _deviceInfo,
      'isInitialized': _isInitialized,
    };
  }

  /// Check if this is a beta build
  bool get isBetaBuild => _isBetaBuild;

  /// Get tester ID
  String? get testerId => _testerId;

  /// Get device information
  Map<String, dynamic>? get deviceInfo => _deviceInfo;

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;
}

/// Feedback categories for beta testing
enum FeedbackCategory {
  bug('Bug Report'),
  feature('Feature Request'),
  performance('Performance Issue'),
  ui('UI/UX Feedback'),
  general('General Feedback');

  const FeedbackCategory(this.displayName);
  final String displayName;
}

/// Beta testing metrics
class BetaTestingMetrics {
  static const Map<String, String> eventNames = {
    'beta_session_start': 'Beta Session Started',
    'beta_session_end': 'Beta Session Ended',
    'beta_feature_used': 'Beta Feature Used',
    'beta_crash_occurred': 'Beta Crash Occurred',
    'beta_feedback_submitted': 'Beta Feedback Submitted',
    'beta_update_checked': 'Beta Update Checked',
    'beta_update_installed': 'Beta Update Installed',
  };

  static const Map<String, String> parameterNames = {
    'session_duration': 'session_duration_seconds',
    'feature_name': 'feature_name',
    'crash_type': 'crash_type',
    'feedback_category': 'feedback_category',
    'update_version': 'update_version',
  };
}
