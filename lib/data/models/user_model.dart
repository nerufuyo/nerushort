import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// User data model for API communication
/// Following DRY principle with code generation
@freezed
class UserModel with _$UserModel {
  const UserModel._();

  const factory UserModel({
    required String id,
    required String email,
    @JsonKey(name: 'display_name') String? displayName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'is_premium') required bool isPremium,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'last_login_at') DateTime? lastLoginAt,
    required UserPreferencesModel preferences,
    required UserUsageModel usage,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Convert to domain entity
  User toEntity() {
    return User(
      id: id,
      email: email,
      displayName: displayName,
      avatarUrl: avatarUrl,
      isPremium: isPremium,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt,
      preferences: preferences.toEntity(),
      usage: usage.toEntity(),
    );
  }

  /// Create from domain entity
  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      avatarUrl: user.avatarUrl,
      isPremium: user.isPremium,
      createdAt: user.createdAt,
      lastLoginAt: user.lastLoginAt,
      preferences: UserPreferencesModel.fromEntity(user.preferences),
      usage: UserUsageModel.fromEntity(user.usage),
    );
  }
}

@freezed
class UserPreferencesModel with _$UserPreferencesModel {
  const UserPreferencesModel._();

  const factory UserPreferencesModel({
    required String language,
    required String theme,
    @JsonKey(name: 'enable_notifications') required bool enableNotifications,
    @JsonKey(name: 'download_location') required String downloadLocation,
    @JsonKey(name: 'auto_cleanup') required bool autoCleanup,
    @JsonKey(name: 'default_quality') required String defaultQuality,
    @JsonKey(name: 'remove_watermark_by_default')
    required bool removeWatermarkByDefault,
  }) = _UserPreferencesModel;

  factory UserPreferencesModel.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesModelFromJson(json);

  /// Convert to domain entity
  UserPreferences toEntity() {
    return UserPreferences(
      language: language,
      theme: theme,
      enableNotifications: enableNotifications,
      downloadLocation: downloadLocation,
      autoCleanup: autoCleanup,
      defaultQuality: defaultQuality,
      removeWatermarkByDefault: removeWatermarkByDefault,
    );
  }

  /// Create from domain entity
  factory UserPreferencesModel.fromEntity(UserPreferences preferences) {
    return UserPreferencesModel(
      language: preferences.language,
      theme: preferences.theme,
      enableNotifications: preferences.enableNotifications,
      downloadLocation: preferences.downloadLocation,
      autoCleanup: preferences.autoCleanup,
      defaultQuality: preferences.defaultQuality,
      removeWatermarkByDefault: preferences.removeWatermarkByDefault,
    );
  }
}

@freezed
class UserUsageModel with _$UserUsageModel {
  const UserUsageModel._();

  const factory UserUsageModel({
    @JsonKey(name: 'downloads_count') required int downloadsCount,
    @JsonKey(name: 'edits_count') required int editsCount,
    @JsonKey(name: 'downloads_remaining') required int downloadsRemaining,
    @JsonKey(name: 'edits_remaining') required int editsRemaining,
    @JsonKey(name: 'last_reset_date') required DateTime lastResetDate,
    @JsonKey(name: 'is_trial_active') required bool isTrialActive,
  }) = _UserUsageModel;

  factory UserUsageModel.fromJson(Map<String, dynamic> json) =>
      _$UserUsageModelFromJson(json);

  /// Convert to domain entity
  UserUsage toEntity() {
    return UserUsage(
      downloadsCount: downloadsCount,
      editsCount: editsCount,
      downloadsRemaining: downloadsRemaining,
      editsRemaining: editsRemaining,
      lastResetDate: lastResetDate,
      isTrialActive: isTrialActive,
    );
  }

  /// Create from domain entity
  factory UserUsageModel.fromEntity(UserUsage usage) {
    return UserUsageModel(
      downloadsCount: usage.downloadsCount,
      editsCount: usage.editsCount,
      downloadsRemaining: usage.downloadsRemaining,
      editsRemaining: usage.editsRemaining,
      lastResetDate: usage.lastResetDate,
      isTrialActive: usage.isTrialActive,
    );
  }
}
