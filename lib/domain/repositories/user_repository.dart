import '../entities/user.dart';

/// User repository interface following Clean Architecture
/// Domain layer defines contracts, implementation is in data layer
abstract class UserRepository {
  /// Get current authenticated user
  Future<User?> getCurrentUser();

  /// Login with email and password
  Future<User> login({
    required String email,
    required String password,
  });

  /// Register new user
  Future<User> register({
    required String email,
    required String password,
    String? displayName,
  });

  /// Logout current user
  Future<void> logout();

  /// Send password reset email
  Future<void> sendPasswordReset(String email);

  /// Update user profile
  Future<User> updateProfile({
    String? displayName,
    String? avatarUrl,
  });

  /// Update user preferences
  Future<User> updatePreferences(UserPreferences preferences);

  /// Update user usage tracking
  Future<User> updateUsage(UserUsage usage);

  /// Check if user is authenticated
  Future<bool> isAuthenticated();

  /// Refresh user session
  Future<User> refreshSession();

  /// Delete user account
  Future<void> deleteAccount();

  /// Subscribe to premium plan
  Future<User> subscribeToPremium();

  /// Cancel premium subscription
  Future<User> cancelPremiumSubscription();

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges;

  /// Get user usage statistics
  Future<UserUsage> getUserUsage();

  /// Reset trial usage (admin function)
  Future<UserUsage> resetTrialUsage();
}
