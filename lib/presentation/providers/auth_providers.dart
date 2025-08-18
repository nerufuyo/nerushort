import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/usecases/auth_usecase.dart';
import '../../data/datasources/auth_datasource.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../core/services/supabase_service.dart';

/// Riverpod providers for authentication and user management
/// Following dependency injection pattern for Clean Architecture

/// Auth data source provider
final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  final supabaseClient = ref.watch(supabaseProvider);
  return SupabaseAuthDataSource(supabaseClient);
});

/// User repository provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final authDataSource = ref.watch(authDataSourceProvider);
  return UserRepositoryImpl(authDataSource);
});

/// Auth use case provider
final authUseCaseProvider = Provider<AuthUseCase>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return AuthUseCase(userRepository);
});

/// Current user provider
final currentUserProvider = StreamProvider((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return userRepository.authStateChanges;
});

/// Authentication state provider (simplified boolean)
final isAuthenticatedProvider = Provider<bool>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// User usage provider for trial tracking
final userUsageProvider = FutureProvider((ref) async {
  final userRepository = ref.watch(userRepositoryProvider);
  try {
    return await userRepository.getUserUsage();
  } catch (e) {
    return null;
  }
});
