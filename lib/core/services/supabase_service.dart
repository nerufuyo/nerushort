import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:developer' as developer;
import '../config/environment_config.dart';
import '../constants/nerushort_config.dart';

/// Supabase service for NeruShort application
/// Following OOP principles with proper initialization
class SupabaseService {
  static SupabaseClient? _client;
  static bool _initialized = false;

  /// Initialize Supabase client
  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Supabase.initialize(
        url: EnvironmentConfig.supabaseUrl,
        anonKey: EnvironmentConfig.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          autoRefreshToken: true,
        ),
        realtimeClientOptions: const RealtimeClientOptions(
          logLevel: RealtimeLogLevel.info,
          timeout: Duration(seconds: 20),
        ),
        postgrestOptions: const PostgrestClientOptions(schema: 'public'),
        storageOptions: const StorageClientOptions(retryAttempts: 3),
        debug: NeruShortConfig.enableLogging,
      );

      _client = Supabase.instance.client;
      _initialized = true;

      if (NeruShortConfig.enableLogging) {
        developer.log(
          '✅ Supabase initialized successfully',
          name: 'SupabaseService',
        );
      }
    } catch (e) {
      if (NeruShortConfig.enableLogging) {
        developer.log(
          '❌ Supabase initialization failed: $e',
          name: 'SupabaseService',
        );
      }
      rethrow;
    }
  }

  /// Get Supabase client instance
  static SupabaseClient get client {
    if (!_initialized || _client == null) {
      throw Exception(
        'Supabase not initialized. Call SupabaseService.initialize() first.',
      );
    }
    return _client!;
  }

  /// Get current auth client
  static GoTrueClient get auth => client.auth;

  /// Get database client
  static SupabaseQueryBuilder from(String table) => client.from(table);

  /// Get storage client
  static SupabaseStorageClient get storage => client.storage;

  /// Get realtime client
  static RealtimeClient get realtime => client.realtime;

  /// Check if user is authenticated
  static bool get isAuthenticated => auth.currentUser != null;

  /// Get current user
  static User? get currentUser => auth.currentUser;

  /// Get current session
  static Session? get currentSession => auth.currentSession;

  /// Listen to auth state changes
  static Stream<AuthState> get authStateChanges => auth.onAuthStateChange;

  /// Cleanup resources (call on app dispose)
  static Future<void> dispose() async {
    try {
      await client.dispose();
      _initialized = false;
      _client = null;
    } catch (e) {
      if (NeruShortConfig.enableLogging) {
        developer.log(
          '⚠️ Supabase dispose warning: $e',
          name: 'SupabaseService',
        );
      }
    }
  }

  /// Health check for Supabase connection
  static Future<bool> healthCheck() async {
    try {
      await client.from('health_check').select('status').limit(1);
      return true;
    } catch (e) {
      if (NeruShortConfig.enableLogging) {
        developer.log(
          '🏥 Supabase health check failed: $e',
          name: 'SupabaseService',
        );
      }
      return false;
    }
  }

  /// Reset password
  static Future<void> resetPassword(String email) async {
    await auth.resetPasswordForEmail(
      email,
      redirectTo: '${EnvironmentConfig.supabaseUrl}/auth/callback',
    );
  }

  /// Sign out
  static Future<void> signOut() async {
    await auth.signOut();
  }
}

/// Riverpod provider for Supabase client
final supabaseProvider = Provider<SupabaseClient>((ref) {
  return SupabaseService.client;
});

/// Riverpod provider for auth state
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseService.authStateChanges;
});

/// Riverpod provider for current user
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (state) => state.session?.user,
    loading: () => null,
    error: (_, __) => null,
  );
});
