import '../config/environment_config.dart';

/// Supabase configuration for NeruShort
/// Following DRY principle - centralized configuration
class SupabaseConfig {
  SupabaseConfig._();

  // Supabase Project Configuration (from environment)
  static String get projectUrl => EnvironmentConfig.supabaseUrl;
  static String get anonKey => EnvironmentConfig.supabaseAnonKey;
  
  // Database table names (static constants)
  static const String usersTable = 'users';
  static const String userPreferencesTable = 'user_preferences';
  static const String userUsageTable = 'user_usage';
  static const String downloadHistoryTable = 'download_history';
  
  // Auth configuration
  static const bool enableAutoRefresh = true;
  static const bool persistSession = true;
  static const Duration authTimeout = Duration(seconds: 60);
  
  // Security settings
  static const bool enableRLS = true; // Row Level Security
  static const int maxSessionDuration = 24; // hours
}
