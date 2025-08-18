// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      id: json['id'] as String,
      email: json['email'] as String,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isPremium: json['is_premium'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastLoginAt: json['last_login_at'] == null
          ? null
          : DateTime.parse(json['last_login_at'] as String),
      preferences: UserPreferencesModel.fromJson(
          json['preferences'] as Map<String, dynamic>),
      usage: UserUsageModel.fromJson(json['usage'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'display_name': instance.displayName,
      'avatar_url': instance.avatarUrl,
      'is_premium': instance.isPremium,
      'created_at': instance.createdAt.toIso8601String(),
      'last_login_at': instance.lastLoginAt?.toIso8601String(),
      'preferences': instance.preferences,
      'usage': instance.usage,
    };

_$UserPreferencesModelImpl _$$UserPreferencesModelImplFromJson(
        Map<String, dynamic> json) =>
    _$UserPreferencesModelImpl(
      language: json['language'] as String,
      theme: json['theme'] as String,
      enableNotifications: json['enable_notifications'] as bool,
      downloadLocation: json['download_location'] as String,
      autoCleanup: json['auto_cleanup'] as bool,
      defaultQuality: json['default_quality'] as String,
      removeWatermarkByDefault: json['remove_watermark_by_default'] as bool,
    );

Map<String, dynamic> _$$UserPreferencesModelImplToJson(
        _$UserPreferencesModelImpl instance) =>
    <String, dynamic>{
      'language': instance.language,
      'theme': instance.theme,
      'enable_notifications': instance.enableNotifications,
      'download_location': instance.downloadLocation,
      'auto_cleanup': instance.autoCleanup,
      'default_quality': instance.defaultQuality,
      'remove_watermark_by_default': instance.removeWatermarkByDefault,
    };

_$UserUsageModelImpl _$$UserUsageModelImplFromJson(Map<String, dynamic> json) =>
    _$UserUsageModelImpl(
      downloadsCount: (json['downloads_count'] as num).toInt(),
      editsCount: (json['edits_count'] as num).toInt(),
      downloadsRemaining: (json['downloads_remaining'] as num).toInt(),
      editsRemaining: (json['edits_remaining'] as num).toInt(),
      lastResetDate: DateTime.parse(json['last_reset_date'] as String),
      isTrialActive: json['is_trial_active'] as bool,
    );

Map<String, dynamic> _$$UserUsageModelImplToJson(
        _$UserUsageModelImpl instance) =>
    <String, dynamic>{
      'downloads_count': instance.downloadsCount,
      'edits_count': instance.editsCount,
      'downloads_remaining': instance.downloadsRemaining,
      'edits_remaining': instance.editsRemaining,
      'last_reset_date': instance.lastResetDate.toIso8601String(),
      'is_trial_active': instance.isTrialActive,
    };
