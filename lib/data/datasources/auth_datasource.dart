import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/user.dart' as domain;
import '../../core/errors/app_error.dart';
import '../../core/constants/supabase_config.dart';
import '../models/user_model.dart';

/// Authentication data source interface
abstract class AuthDataSource {
  Future<domain.User> login(String email, String password);
  Future<domain.User> register(String email, String password, String? displayName);
  Future<void> logout();
  Future<void> sendPasswordReset(String email);
  Future<domain.User?> getCurrentUser();
  Future<bool> isAuthenticated();
  Stream<domain.User?> get authStateChanges;
  Future<domain.User> refreshSession();
}

/// Supabase implementation of authentication data source
/// Following Clean Architecture - concrete implementation
class SupabaseAuthDataSource implements AuthDataSource {
  final SupabaseClient _client;

  SupabaseAuthDataSource(this._client);

  @override
  Future<domain.User> login(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw const AuthenticationError(
          message: 'Login failed - no user returned',
          code: 'LOGIN_FAILED',
        );
      }

      // Get or create user profile
      return await _getOrCreateUserProfile(response.user!);
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      throw UnknownError(
        message: 'Login failed: ${e.toString()}',
        code: 'LOGIN_ERROR',
        data: e,
      );
    }
  }

  @override
  Future<domain.User> register(String email, String password, String? displayName) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: displayName != null ? {'display_name': displayName} : null,
      );

      if (response.user == null) {
        throw const AuthenticationError(
          message: 'Registration failed - no user returned',
          code: 'REGISTRATION_FAILED',
        );
      }

      // Create user profile
      return await _createUserProfile(response.user!, displayName);
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      throw UnknownError(
        message: 'Registration failed: ${e.toString()}',
        code: 'REGISTRATION_ERROR',
        data: e,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      throw UnknownError(
        message: 'Logout failed: ${e.toString()}',
        code: 'LOGOUT_ERROR',
        data: e,
      );
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      throw UnknownError(
        message: 'Password reset failed: ${e.toString()}',
        code: 'PASSWORD_RESET_ERROR',
        data: e,
      );
    }
  }

  @override
  Future<domain.User?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      return await _getUserProfile(user.id);
    } catch (e) {
      // Return null for safe fallback
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return _client.auth.currentUser != null;
  }

  @override
  Stream<domain.User?> get authStateChanges {
    return _client.auth.onAuthStateChange.asyncMap((data) async {
      final user = data.session?.user;
      if (user == null) return null;

      try {
        return await _getUserProfile(user.id);
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<domain.User> refreshSession() async {
    try {
      final response = await _client.auth.refreshSession();
      
      if (response.user == null) {
        throw const AuthenticationError(
          message: 'Session refresh failed',
          code: 'REFRESH_FAILED',
        );
      }

      return await _getUserProfile(response.user!.id);
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } catch (e) {
      throw UnknownError(
        message: 'Session refresh failed: ${e.toString()}',
        code: 'REFRESH_ERROR',
        data: e,
      );
    }
  }

  // Private helper methods

  Future<domain.User> _getOrCreateUserProfile(User user) async {
    try {
      return await _getUserProfile(user.id);
    } catch (e) {
      // If profile doesn't exist, create it
      return await _createUserProfile(user, user.userMetadata?['display_name']);
    }
  }

  Future<domain.User> _getUserProfile(String userId) async {
    try {
      final response = await _client
          .from(SupabaseConfig.usersTable)
          .select('''
            id,
            email,
            display_name,
            avatar_url,
            is_premium,
            created_at,
            last_login_at,
            preferences:user_preferences(
              language,
              theme,
              enable_notifications,
              download_location,
              auto_cleanup,
              default_quality,
              remove_watermark_by_default
            ),
            usage:user_usage(
              downloads_count,
              edits_count,
              downloads_remaining,
              edits_remaining,
              last_reset_date,
              is_trial_active
            )
          ''')
          .eq('id', userId)
          .single();

      final userModel = UserModel.fromJson(response);
      return userModel.toEntity();
    } catch (e) {
      throw StorageError(
        message: 'Failed to get user profile: ${e.toString()}',
        code: 'PROFILE_FETCH_ERROR',
      );
    }
  }

  Future<domain.User> _createUserProfile(User user, String? displayName) async {
    try {
      final now = DateTime.now();
      
      // Create user record
      await _client.from(SupabaseConfig.usersTable).insert({
        'id': user.id,
        'email': user.email!,
        'display_name': displayName,
        'is_premium': false,
        'created_at': now.toIso8601String(),
        'last_login_at': now.toIso8601String(),
      });

      // Create user preferences
      await _client.from(SupabaseConfig.userPreferencesTable).insert({
        'user_id': user.id,
        'language': 'en',
        'theme': 'system',
        'enable_notifications': true,
        'download_location': '/storage/emulated/0/Download/NeruShort',
        'auto_cleanup': true,
        'default_quality': '720p',
        'remove_watermark_by_default': false,
      });

      // Create user usage
      await _client.from(SupabaseConfig.userUsageTable).insert({
        'user_id': user.id,
        'downloads_count': 0,
        'edits_count': 0,
        'downloads_remaining': 10,
        'edits_remaining': 10,
        'last_reset_date': now.toIso8601String(),
        'is_trial_active': true,
      });

      // Return the created user profile
      return await _getUserProfile(user.id);
    } catch (e) {
      throw StorageError(
        message: 'Failed to create user profile: ${e.toString()}',
        code: 'PROFILE_CREATE_ERROR',
      );
    }
  }

  AppError _mapAuthException(AuthException e) {
    switch (e.statusCode) {
      case '400':
        if (e.message.contains('Invalid login credentials')) {
          return const AuthenticationError(
            message: 'Invalid email or password',
            code: 'INVALID_CREDENTIALS',
          );
        }
        if (e.message.contains('User already registered')) {
          return const AuthenticationError(
            message: 'Email address already registered',
            code: 'EMAIL_EXISTS',
          );
        }
        return AuthenticationError(
          message: e.message,
          code: 'AUTH_ERROR',
        );
      case '422':
        return const ValidationError(
          message: 'Invalid email format',
          field: 'email',
          code: 'INVALID_EMAIL',
        );
      case '429':
        return const AuthenticationError(
          message: 'Too many requests. Please try again later',
          code: 'RATE_LIMITED',
        );
      default:
        return AuthenticationError(
          message: e.message,
          code: e.statusCode ?? 'AUTH_ERROR',
        );
    }
  }
}
