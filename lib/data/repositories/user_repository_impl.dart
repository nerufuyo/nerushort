import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/auth_datasource.dart';
import '../../core/errors/app_error.dart';

/// User repository implementation following Clean Architecture
/// Implements the domain contract using data sources
class UserRepositoryImpl implements UserRepository {
  final AuthDataSource _authDataSource;

  UserRepositoryImpl(this._authDataSource);

  @override
  Future<User?> getCurrentUser() async {
    try {
      return await _authDataSource.getCurrentUser();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to get current user: ${e.toString()}',
        code: 'GET_USER_FAILED',
        data: e,
      );
    }
  }

  @override
  Future<User> login({required String email, required String password}) async {
    try {
      return await _authDataSource.login(email, password);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Login failed: ${e.toString()}',
        code: 'LOGIN_FAILED',
        data: e,
      );
    }
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      return await _authDataSource.register(email, password, displayName);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Registration failed: ${e.toString()}',
        code: 'REGISTRATION_FAILED',
        data: e,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _authDataSource.logout();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Logout failed: ${e.toString()}',
        code: 'LOGOUT_FAILED',
        data: e,
      );
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _authDataSource.sendPasswordReset(email);
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Password reset failed: ${e.toString()}',
        code: 'PASSWORD_RESET_FAILED',
        data: e,
      );
    }
  }

  @override
  Future<User> updateProfile({String? displayName, String? avatarUrl}) async {
    // TODO: Implement profile update in next iteration
    throw const UnknownError(
      message: 'Profile update not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }

  @override
  Future<User> updatePreferences(UserPreferences preferences) async {
    // TODO: Implement preferences update in next iteration
    throw const UnknownError(
      message: 'Preferences update not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }

  @override
  Future<User> updateUsage(UserUsage usage) async {
    // TODO: Implement usage update in next iteration
    throw const UnknownError(
      message: 'Usage update not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }

  @override
  Future<bool> isAuthenticated() async {
    try {
      return await _authDataSource.isAuthenticated();
    } catch (e) {
      return false; // Safe fallback
    }
  }

  @override
  Future<User> refreshSession() async {
    try {
      return await _authDataSource.refreshSession();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Session refresh failed: ${e.toString()}',
        code: 'REFRESH_FAILED',
        data: e,
      );
    }
  }

  @override
  Future<void> deleteAccount() async {
    // TODO: Implement account deletion in next iteration
    throw const UnknownError(
      message: 'Account deletion not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }

  @override
  Future<User> subscribeToPremium() async {
    // TODO: Implement premium subscription in Phase 5
    throw const UnknownError(
      message: 'Premium subscription not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }

  @override
  Future<User> cancelPremiumSubscription() async {
    // TODO: Implement premium cancellation in Phase 5
    throw const UnknownError(
      message: 'Premium cancellation not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }

  @override
  Stream<User?> get authStateChanges => _authDataSource.authStateChanges;

  @override
  Future<UserUsage> getUserUsage() async {
    final user = await getCurrentUser();
    if (user == null) {
      throw const AuthenticationError(
        message: 'User not authenticated',
        code: 'NOT_AUTHENTICATED',
      );
    }
    return user.usage;
  }

  @override
  Future<UserUsage> resetTrialUsage() async {
    // TODO: Implement trial reset (admin function) in next iteration
    throw const UnknownError(
      message: 'Trial reset not yet implemented',
      code: 'NOT_IMPLEMENTED',
    );
  }
}
