import '../entities/user.dart';
import '../repositories/user_repository.dart';
import '../../core/errors/app_error.dart';

/// Use case for user authentication operations
/// Following Clean Architecture - contains business logic
class AuthUseCase {
  final UserRepository _userRepository;

  AuthUseCase(this._userRepository);

  /// Login user with validation
  Future<User> login({
    required String email,
    required String password,
  }) async {
    // Validate input (business logic)
    if (email.isEmpty) {
      throw const ValidationError(
        message: 'Email is required',
        field: 'email',
        code: 'REQUIRED',
      );
    }

    if (password.isEmpty) {
      throw const ValidationError(
        message: 'Password is required',
        field: 'password',
        code: 'REQUIRED',
      );
    }

    if (!_isValidEmail(email)) {
      throw const ValidationError(
        message: 'Please enter a valid email address',
        field: 'email',
        code: 'INVALID_FORMAT',
      );
    }

    try {
      final user = await _userRepository.login(
        email: email.trim().toLowerCase(),
        password: password,
      );

      // Update last login time
      return await _userRepository.updateUsage(
        user.usage.copyWith(),
      );
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Login failed: ${e.toString()}',
        code: 'LOGIN_FAILED',
        data: e,
      );
    }
  }

  /// Register new user with validation
  Future<User> register({
    required String email,
    required String password,
    required String confirmPassword,
    String? displayName,
  }) async {
    // Validate input
    if (email.isEmpty) {
      throw const ValidationError(
        message: 'Email is required',
        field: 'email',
        code: 'REQUIRED',
      );
    }

    if (password.isEmpty) {
      throw const ValidationError(
        message: 'Password is required',
        field: 'password',
        code: 'REQUIRED',
      );
    }

    if (confirmPassword.isEmpty) {
      throw const ValidationError(
        message: 'Please confirm your password',
        field: 'confirmPassword',
        code: 'REQUIRED',
      );
    }

    if (!_isValidEmail(email)) {
      throw const ValidationError(
        message: 'Please enter a valid email address',
        field: 'email',
        code: 'INVALID_FORMAT',
      );
    }

    if (password.length < 6) {
      throw const ValidationError(
        message: 'Password must be at least 6 characters',
        field: 'password',
        code: 'TOO_SHORT',
      );
    }

    if (password != confirmPassword) {
      throw const ValidationError(
        message: 'Passwords do not match',
        field: 'confirmPassword',
        code: 'MISMATCH',
      );
    }

    try {
      return await _userRepository.register(
        email: email.trim().toLowerCase(),
        password: password,
        displayName: displayName?.trim(),
      );
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Registration failed: ${e.toString()}',
        code: 'REGISTRATION_FAILED',
        data: e,
      );
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _userRepository.logout();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Logout failed: ${e.toString()}',
        code: 'LOGOUT_FAILED',
        data: e,
      );
    }
  }

  /// Send password reset email
  Future<void> sendPasswordReset(String email) async {
    if (email.isEmpty) {
      throw const ValidationError(
        message: 'Email is required',
        field: 'email',
        code: 'REQUIRED',
      );
    }

    if (!_isValidEmail(email)) {
      throw const ValidationError(
        message: 'Please enter a valid email address',
        field: 'email',
        code: 'INVALID_FORMAT',
      );
    }

    try {
      await _userRepository.sendPasswordReset(email.trim().toLowerCase());
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to send password reset: ${e.toString()}',
        code: 'RESET_FAILED',
        data: e,
      );
    }
  }

  /// Get current user
  Future<User?> getCurrentUser() async {
    try {
      return await _userRepository.getCurrentUser();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to get current user: ${e.toString()}',
        code: 'GET_USER_FAILED',
        data: e,
      );
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    try {
      return await _userRepository.isAuthenticated();
    } catch (e) {
      return false; // Safe fallback
    }
  }

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _userRepository.authStateChanges;

  /// Refresh user session
  Future<User> refreshSession() async {
    try {
      return await _userRepository.refreshSession();
    } catch (e) {
      if (e is AppError) rethrow;
      throw UnknownError(
        message: 'Failed to refresh session: ${e.toString()}',
        code: 'REFRESH_FAILED',
        data: e,
      );
    }
  }

  // Private helper methods

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
