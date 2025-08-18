// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserModel _$UserModelFromJson(Map<String, dynamic> json) {
  return _UserModel.fromJson(json);
}

/// @nodoc
mixin _$UserModel {
  String get id => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  @JsonKey(name: 'display_name')
  String? get displayName => throw _privateConstructorUsedError;
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_premium')
  bool get isPremium => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'last_login_at')
  DateTime? get lastLoginAt => throw _privateConstructorUsedError;
  UserPreferencesModel get preferences => throw _privateConstructorUsedError;
  UserUsageModel get usage => throw _privateConstructorUsedError;

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserModelCopyWith<UserModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserModelCopyWith<$Res> {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) then) =
      _$UserModelCopyWithImpl<$Res, UserModel>;
  @useResult
  $Res call(
      {String id,
      String email,
      @JsonKey(name: 'display_name') String? displayName,
      @JsonKey(name: 'avatar_url') String? avatarUrl,
      @JsonKey(name: 'is_premium') bool isPremium,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'last_login_at') DateTime? lastLoginAt,
      UserPreferencesModel preferences,
      UserUsageModel usage});

  $UserPreferencesModelCopyWith<$Res> get preferences;
  $UserUsageModelCopyWith<$Res> get usage;
}

/// @nodoc
class _$UserModelCopyWithImpl<$Res, $Val extends UserModel>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? displayName = freezed,
    Object? avatarUrl = freezed,
    Object? isPremium = null,
    Object? createdAt = null,
    Object? lastLoginAt = freezed,
    Object? preferences = null,
    Object? usage = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: freezed == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      avatarUrl: freezed == avatarUrl
          ? _value.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isPremium: null == isPremium
          ? _value.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastLoginAt: freezed == lastLoginAt
          ? _value.lastLoginAt
          : lastLoginAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      preferences: null == preferences
          ? _value.preferences
          : preferences // ignore: cast_nullable_to_non_nullable
              as UserPreferencesModel,
      usage: null == usage
          ? _value.usage
          : usage // ignore: cast_nullable_to_non_nullable
              as UserUsageModel,
    ) as $Val);
  }

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserPreferencesModelCopyWith<$Res> get preferences {
    return $UserPreferencesModelCopyWith<$Res>(_value.preferences, (value) {
      return _then(_value.copyWith(preferences: value) as $Val);
    });
  }

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserUsageModelCopyWith<$Res> get usage {
    return $UserUsageModelCopyWith<$Res>(_value.usage, (value) {
      return _then(_value.copyWith(usage: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$UserModelImplCopyWith<$Res>
    implements $UserModelCopyWith<$Res> {
  factory _$$UserModelImplCopyWith(
          _$UserModelImpl value, $Res Function(_$UserModelImpl) then) =
      __$$UserModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String email,
      @JsonKey(name: 'display_name') String? displayName,
      @JsonKey(name: 'avatar_url') String? avatarUrl,
      @JsonKey(name: 'is_premium') bool isPremium,
      @JsonKey(name: 'created_at') DateTime createdAt,
      @JsonKey(name: 'last_login_at') DateTime? lastLoginAt,
      UserPreferencesModel preferences,
      UserUsageModel usage});

  @override
  $UserPreferencesModelCopyWith<$Res> get preferences;
  @override
  $UserUsageModelCopyWith<$Res> get usage;
}

/// @nodoc
class __$$UserModelImplCopyWithImpl<$Res>
    extends _$UserModelCopyWithImpl<$Res, _$UserModelImpl>
    implements _$$UserModelImplCopyWith<$Res> {
  __$$UserModelImplCopyWithImpl(
      _$UserModelImpl _value, $Res Function(_$UserModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? displayName = freezed,
    Object? avatarUrl = freezed,
    Object? isPremium = null,
    Object? createdAt = null,
    Object? lastLoginAt = freezed,
    Object? preferences = null,
    Object? usage = null,
  }) {
    return _then(_$UserModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      displayName: freezed == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      avatarUrl: freezed == avatarUrl
          ? _value.avatarUrl
          : avatarUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isPremium: null == isPremium
          ? _value.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      lastLoginAt: freezed == lastLoginAt
          ? _value.lastLoginAt
          : lastLoginAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      preferences: null == preferences
          ? _value.preferences
          : preferences // ignore: cast_nullable_to_non_nullable
              as UserPreferencesModel,
      usage: null == usage
          ? _value.usage
          : usage // ignore: cast_nullable_to_non_nullable
              as UserUsageModel,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserModelImpl extends _UserModel {
  const _$UserModelImpl(
      {required this.id,
      required this.email,
      @JsonKey(name: 'display_name') this.displayName,
      @JsonKey(name: 'avatar_url') this.avatarUrl,
      @JsonKey(name: 'is_premium') required this.isPremium,
      @JsonKey(name: 'created_at') required this.createdAt,
      @JsonKey(name: 'last_login_at') this.lastLoginAt,
      required this.preferences,
      required this.usage})
      : super._();

  factory _$UserModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserModelImplFromJson(json);

  @override
  final String id;
  @override
  final String email;
  @override
  @JsonKey(name: 'display_name')
  final String? displayName;
  @override
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @override
  @JsonKey(name: 'is_premium')
  final bool isPremium;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @override
  @JsonKey(name: 'last_login_at')
  final DateTime? lastLoginAt;
  @override
  final UserPreferencesModel preferences;
  @override
  final UserUsageModel usage;

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, displayName: $displayName, avatarUrl: $avatarUrl, isPremium: $isPremium, createdAt: $createdAt, lastLoginAt: $lastLoginAt, preferences: $preferences, usage: $usage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.isPremium, isPremium) ||
                other.isPremium == isPremium) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastLoginAt, lastLoginAt) ||
                other.lastLoginAt == lastLoginAt) &&
            (identical(other.preferences, preferences) ||
                other.preferences == preferences) &&
            (identical(other.usage, usage) || other.usage == usage));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, email, displayName,
      avatarUrl, isPremium, createdAt, lastLoginAt, preferences, usage);

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      __$$UserModelImplCopyWithImpl<_$UserModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserModelImplToJson(
      this,
    );
  }
}

abstract class _UserModel extends UserModel {
  const factory _UserModel(
      {required final String id,
      required final String email,
      @JsonKey(name: 'display_name') final String? displayName,
      @JsonKey(name: 'avatar_url') final String? avatarUrl,
      @JsonKey(name: 'is_premium') required final bool isPremium,
      @JsonKey(name: 'created_at') required final DateTime createdAt,
      @JsonKey(name: 'last_login_at') final DateTime? lastLoginAt,
      required final UserPreferencesModel preferences,
      required final UserUsageModel usage}) = _$UserModelImpl;
  const _UserModel._() : super._();

  factory _UserModel.fromJson(Map<String, dynamic> json) =
      _$UserModelImpl.fromJson;

  @override
  String get id;
  @override
  String get email;
  @override
  @JsonKey(name: 'display_name')
  String? get displayName;
  @override
  @JsonKey(name: 'avatar_url')
  String? get avatarUrl;
  @override
  @JsonKey(name: 'is_premium')
  bool get isPremium;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;
  @override
  @JsonKey(name: 'last_login_at')
  DateTime? get lastLoginAt;
  @override
  UserPreferencesModel get preferences;
  @override
  UserUsageModel get usage;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UserPreferencesModel _$UserPreferencesModelFromJson(Map<String, dynamic> json) {
  return _UserPreferencesModel.fromJson(json);
}

/// @nodoc
mixin _$UserPreferencesModel {
  String get language => throw _privateConstructorUsedError;
  String get theme => throw _privateConstructorUsedError;
  @JsonKey(name: 'enable_notifications')
  bool get enableNotifications => throw _privateConstructorUsedError;
  @JsonKey(name: 'download_location')
  String get downloadLocation => throw _privateConstructorUsedError;
  @JsonKey(name: 'auto_cleanup')
  bool get autoCleanup => throw _privateConstructorUsedError;
  @JsonKey(name: 'default_quality')
  String get defaultQuality => throw _privateConstructorUsedError;
  @JsonKey(name: 'remove_watermark_by_default')
  bool get removeWatermarkByDefault => throw _privateConstructorUsedError;

  /// Serializes this UserPreferencesModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserPreferencesModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserPreferencesModelCopyWith<UserPreferencesModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserPreferencesModelCopyWith<$Res> {
  factory $UserPreferencesModelCopyWith(UserPreferencesModel value,
          $Res Function(UserPreferencesModel) then) =
      _$UserPreferencesModelCopyWithImpl<$Res, UserPreferencesModel>;
  @useResult
  $Res call(
      {String language,
      String theme,
      @JsonKey(name: 'enable_notifications') bool enableNotifications,
      @JsonKey(name: 'download_location') String downloadLocation,
      @JsonKey(name: 'auto_cleanup') bool autoCleanup,
      @JsonKey(name: 'default_quality') String defaultQuality,
      @JsonKey(name: 'remove_watermark_by_default')
      bool removeWatermarkByDefault});
}

/// @nodoc
class _$UserPreferencesModelCopyWithImpl<$Res,
        $Val extends UserPreferencesModel>
    implements $UserPreferencesModelCopyWith<$Res> {
  _$UserPreferencesModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserPreferencesModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? theme = null,
    Object? enableNotifications = null,
    Object? downloadLocation = null,
    Object? autoCleanup = null,
    Object? defaultQuality = null,
    Object? removeWatermarkByDefault = null,
  }) {
    return _then(_value.copyWith(
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      theme: null == theme
          ? _value.theme
          : theme // ignore: cast_nullable_to_non_nullable
              as String,
      enableNotifications: null == enableNotifications
          ? _value.enableNotifications
          : enableNotifications // ignore: cast_nullable_to_non_nullable
              as bool,
      downloadLocation: null == downloadLocation
          ? _value.downloadLocation
          : downloadLocation // ignore: cast_nullable_to_non_nullable
              as String,
      autoCleanup: null == autoCleanup
          ? _value.autoCleanup
          : autoCleanup // ignore: cast_nullable_to_non_nullable
              as bool,
      defaultQuality: null == defaultQuality
          ? _value.defaultQuality
          : defaultQuality // ignore: cast_nullable_to_non_nullable
              as String,
      removeWatermarkByDefault: null == removeWatermarkByDefault
          ? _value.removeWatermarkByDefault
          : removeWatermarkByDefault // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserPreferencesModelImplCopyWith<$Res>
    implements $UserPreferencesModelCopyWith<$Res> {
  factory _$$UserPreferencesModelImplCopyWith(_$UserPreferencesModelImpl value,
          $Res Function(_$UserPreferencesModelImpl) then) =
      __$$UserPreferencesModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String language,
      String theme,
      @JsonKey(name: 'enable_notifications') bool enableNotifications,
      @JsonKey(name: 'download_location') String downloadLocation,
      @JsonKey(name: 'auto_cleanup') bool autoCleanup,
      @JsonKey(name: 'default_quality') String defaultQuality,
      @JsonKey(name: 'remove_watermark_by_default')
      bool removeWatermarkByDefault});
}

/// @nodoc
class __$$UserPreferencesModelImplCopyWithImpl<$Res>
    extends _$UserPreferencesModelCopyWithImpl<$Res, _$UserPreferencesModelImpl>
    implements _$$UserPreferencesModelImplCopyWith<$Res> {
  __$$UserPreferencesModelImplCopyWithImpl(_$UserPreferencesModelImpl _value,
      $Res Function(_$UserPreferencesModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserPreferencesModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? theme = null,
    Object? enableNotifications = null,
    Object? downloadLocation = null,
    Object? autoCleanup = null,
    Object? defaultQuality = null,
    Object? removeWatermarkByDefault = null,
  }) {
    return _then(_$UserPreferencesModelImpl(
      language: null == language
          ? _value.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      theme: null == theme
          ? _value.theme
          : theme // ignore: cast_nullable_to_non_nullable
              as String,
      enableNotifications: null == enableNotifications
          ? _value.enableNotifications
          : enableNotifications // ignore: cast_nullable_to_non_nullable
              as bool,
      downloadLocation: null == downloadLocation
          ? _value.downloadLocation
          : downloadLocation // ignore: cast_nullable_to_non_nullable
              as String,
      autoCleanup: null == autoCleanup
          ? _value.autoCleanup
          : autoCleanup // ignore: cast_nullable_to_non_nullable
              as bool,
      defaultQuality: null == defaultQuality
          ? _value.defaultQuality
          : defaultQuality // ignore: cast_nullable_to_non_nullable
              as String,
      removeWatermarkByDefault: null == removeWatermarkByDefault
          ? _value.removeWatermarkByDefault
          : removeWatermarkByDefault // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserPreferencesModelImpl extends _UserPreferencesModel {
  const _$UserPreferencesModelImpl(
      {required this.language,
      required this.theme,
      @JsonKey(name: 'enable_notifications') required this.enableNotifications,
      @JsonKey(name: 'download_location') required this.downloadLocation,
      @JsonKey(name: 'auto_cleanup') required this.autoCleanup,
      @JsonKey(name: 'default_quality') required this.defaultQuality,
      @JsonKey(name: 'remove_watermark_by_default')
      required this.removeWatermarkByDefault})
      : super._();

  factory _$UserPreferencesModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserPreferencesModelImplFromJson(json);

  @override
  final String language;
  @override
  final String theme;
  @override
  @JsonKey(name: 'enable_notifications')
  final bool enableNotifications;
  @override
  @JsonKey(name: 'download_location')
  final String downloadLocation;
  @override
  @JsonKey(name: 'auto_cleanup')
  final bool autoCleanup;
  @override
  @JsonKey(name: 'default_quality')
  final String defaultQuality;
  @override
  @JsonKey(name: 'remove_watermark_by_default')
  final bool removeWatermarkByDefault;

  @override
  String toString() {
    return 'UserPreferencesModel(language: $language, theme: $theme, enableNotifications: $enableNotifications, downloadLocation: $downloadLocation, autoCleanup: $autoCleanup, defaultQuality: $defaultQuality, removeWatermarkByDefault: $removeWatermarkByDefault)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserPreferencesModelImpl &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.theme, theme) || other.theme == theme) &&
            (identical(other.enableNotifications, enableNotifications) ||
                other.enableNotifications == enableNotifications) &&
            (identical(other.downloadLocation, downloadLocation) ||
                other.downloadLocation == downloadLocation) &&
            (identical(other.autoCleanup, autoCleanup) ||
                other.autoCleanup == autoCleanup) &&
            (identical(other.defaultQuality, defaultQuality) ||
                other.defaultQuality == defaultQuality) &&
            (identical(
                    other.removeWatermarkByDefault, removeWatermarkByDefault) ||
                other.removeWatermarkByDefault == removeWatermarkByDefault));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      language,
      theme,
      enableNotifications,
      downloadLocation,
      autoCleanup,
      defaultQuality,
      removeWatermarkByDefault);

  /// Create a copy of UserPreferencesModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserPreferencesModelImplCopyWith<_$UserPreferencesModelImpl>
      get copyWith =>
          __$$UserPreferencesModelImplCopyWithImpl<_$UserPreferencesModelImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserPreferencesModelImplToJson(
      this,
    );
  }
}

abstract class _UserPreferencesModel extends UserPreferencesModel {
  const factory _UserPreferencesModel(
      {required final String language,
      required final String theme,
      @JsonKey(name: 'enable_notifications')
      required final bool enableNotifications,
      @JsonKey(name: 'download_location')
      required final String downloadLocation,
      @JsonKey(name: 'auto_cleanup') required final bool autoCleanup,
      @JsonKey(name: 'default_quality') required final String defaultQuality,
      @JsonKey(name: 'remove_watermark_by_default')
      required final bool
          removeWatermarkByDefault}) = _$UserPreferencesModelImpl;
  const _UserPreferencesModel._() : super._();

  factory _UserPreferencesModel.fromJson(Map<String, dynamic> json) =
      _$UserPreferencesModelImpl.fromJson;

  @override
  String get language;
  @override
  String get theme;
  @override
  @JsonKey(name: 'enable_notifications')
  bool get enableNotifications;
  @override
  @JsonKey(name: 'download_location')
  String get downloadLocation;
  @override
  @JsonKey(name: 'auto_cleanup')
  bool get autoCleanup;
  @override
  @JsonKey(name: 'default_quality')
  String get defaultQuality;
  @override
  @JsonKey(name: 'remove_watermark_by_default')
  bool get removeWatermarkByDefault;

  /// Create a copy of UserPreferencesModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserPreferencesModelImplCopyWith<_$UserPreferencesModelImpl>
      get copyWith => throw _privateConstructorUsedError;
}

UserUsageModel _$UserUsageModelFromJson(Map<String, dynamic> json) {
  return _UserUsageModel.fromJson(json);
}

/// @nodoc
mixin _$UserUsageModel {
  @JsonKey(name: 'downloads_count')
  int get downloadsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'edits_count')
  int get editsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'downloads_remaining')
  int get downloadsRemaining => throw _privateConstructorUsedError;
  @JsonKey(name: 'edits_remaining')
  int get editsRemaining => throw _privateConstructorUsedError;
  @JsonKey(name: 'last_reset_date')
  DateTime get lastResetDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_trial_active')
  bool get isTrialActive => throw _privateConstructorUsedError;

  /// Serializes this UserUsageModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserUsageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserUsageModelCopyWith<UserUsageModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserUsageModelCopyWith<$Res> {
  factory $UserUsageModelCopyWith(
          UserUsageModel value, $Res Function(UserUsageModel) then) =
      _$UserUsageModelCopyWithImpl<$Res, UserUsageModel>;
  @useResult
  $Res call(
      {@JsonKey(name: 'downloads_count') int downloadsCount,
      @JsonKey(name: 'edits_count') int editsCount,
      @JsonKey(name: 'downloads_remaining') int downloadsRemaining,
      @JsonKey(name: 'edits_remaining') int editsRemaining,
      @JsonKey(name: 'last_reset_date') DateTime lastResetDate,
      @JsonKey(name: 'is_trial_active') bool isTrialActive});
}

/// @nodoc
class _$UserUsageModelCopyWithImpl<$Res, $Val extends UserUsageModel>
    implements $UserUsageModelCopyWith<$Res> {
  _$UserUsageModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserUsageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? downloadsCount = null,
    Object? editsCount = null,
    Object? downloadsRemaining = null,
    Object? editsRemaining = null,
    Object? lastResetDate = null,
    Object? isTrialActive = null,
  }) {
    return _then(_value.copyWith(
      downloadsCount: null == downloadsCount
          ? _value.downloadsCount
          : downloadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      editsCount: null == editsCount
          ? _value.editsCount
          : editsCount // ignore: cast_nullable_to_non_nullable
              as int,
      downloadsRemaining: null == downloadsRemaining
          ? _value.downloadsRemaining
          : downloadsRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      editsRemaining: null == editsRemaining
          ? _value.editsRemaining
          : editsRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      lastResetDate: null == lastResetDate
          ? _value.lastResetDate
          : lastResetDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isTrialActive: null == isTrialActive
          ? _value.isTrialActive
          : isTrialActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserUsageModelImplCopyWith<$Res>
    implements $UserUsageModelCopyWith<$Res> {
  factory _$$UserUsageModelImplCopyWith(_$UserUsageModelImpl value,
          $Res Function(_$UserUsageModelImpl) then) =
      __$$UserUsageModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'downloads_count') int downloadsCount,
      @JsonKey(name: 'edits_count') int editsCount,
      @JsonKey(name: 'downloads_remaining') int downloadsRemaining,
      @JsonKey(name: 'edits_remaining') int editsRemaining,
      @JsonKey(name: 'last_reset_date') DateTime lastResetDate,
      @JsonKey(name: 'is_trial_active') bool isTrialActive});
}

/// @nodoc
class __$$UserUsageModelImplCopyWithImpl<$Res>
    extends _$UserUsageModelCopyWithImpl<$Res, _$UserUsageModelImpl>
    implements _$$UserUsageModelImplCopyWith<$Res> {
  __$$UserUsageModelImplCopyWithImpl(
      _$UserUsageModelImpl _value, $Res Function(_$UserUsageModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserUsageModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? downloadsCount = null,
    Object? editsCount = null,
    Object? downloadsRemaining = null,
    Object? editsRemaining = null,
    Object? lastResetDate = null,
    Object? isTrialActive = null,
  }) {
    return _then(_$UserUsageModelImpl(
      downloadsCount: null == downloadsCount
          ? _value.downloadsCount
          : downloadsCount // ignore: cast_nullable_to_non_nullable
              as int,
      editsCount: null == editsCount
          ? _value.editsCount
          : editsCount // ignore: cast_nullable_to_non_nullable
              as int,
      downloadsRemaining: null == downloadsRemaining
          ? _value.downloadsRemaining
          : downloadsRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      editsRemaining: null == editsRemaining
          ? _value.editsRemaining
          : editsRemaining // ignore: cast_nullable_to_non_nullable
              as int,
      lastResetDate: null == lastResetDate
          ? _value.lastResetDate
          : lastResetDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isTrialActive: null == isTrialActive
          ? _value.isTrialActive
          : isTrialActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserUsageModelImpl extends _UserUsageModel {
  const _$UserUsageModelImpl(
      {@JsonKey(name: 'downloads_count') required this.downloadsCount,
      @JsonKey(name: 'edits_count') required this.editsCount,
      @JsonKey(name: 'downloads_remaining') required this.downloadsRemaining,
      @JsonKey(name: 'edits_remaining') required this.editsRemaining,
      @JsonKey(name: 'last_reset_date') required this.lastResetDate,
      @JsonKey(name: 'is_trial_active') required this.isTrialActive})
      : super._();

  factory _$UserUsageModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserUsageModelImplFromJson(json);

  @override
  @JsonKey(name: 'downloads_count')
  final int downloadsCount;
  @override
  @JsonKey(name: 'edits_count')
  final int editsCount;
  @override
  @JsonKey(name: 'downloads_remaining')
  final int downloadsRemaining;
  @override
  @JsonKey(name: 'edits_remaining')
  final int editsRemaining;
  @override
  @JsonKey(name: 'last_reset_date')
  final DateTime lastResetDate;
  @override
  @JsonKey(name: 'is_trial_active')
  final bool isTrialActive;

  @override
  String toString() {
    return 'UserUsageModel(downloadsCount: $downloadsCount, editsCount: $editsCount, downloadsRemaining: $downloadsRemaining, editsRemaining: $editsRemaining, lastResetDate: $lastResetDate, isTrialActive: $isTrialActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserUsageModelImpl &&
            (identical(other.downloadsCount, downloadsCount) ||
                other.downloadsCount == downloadsCount) &&
            (identical(other.editsCount, editsCount) ||
                other.editsCount == editsCount) &&
            (identical(other.downloadsRemaining, downloadsRemaining) ||
                other.downloadsRemaining == downloadsRemaining) &&
            (identical(other.editsRemaining, editsRemaining) ||
                other.editsRemaining == editsRemaining) &&
            (identical(other.lastResetDate, lastResetDate) ||
                other.lastResetDate == lastResetDate) &&
            (identical(other.isTrialActive, isTrialActive) ||
                other.isTrialActive == isTrialActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, downloadsCount, editsCount,
      downloadsRemaining, editsRemaining, lastResetDate, isTrialActive);

  /// Create a copy of UserUsageModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserUsageModelImplCopyWith<_$UserUsageModelImpl> get copyWith =>
      __$$UserUsageModelImplCopyWithImpl<_$UserUsageModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserUsageModelImplToJson(
      this,
    );
  }
}

abstract class _UserUsageModel extends UserUsageModel {
  const factory _UserUsageModel(
      {@JsonKey(name: 'downloads_count') required final int downloadsCount,
      @JsonKey(name: 'edits_count') required final int editsCount,
      @JsonKey(name: 'downloads_remaining')
      required final int downloadsRemaining,
      @JsonKey(name: 'edits_remaining') required final int editsRemaining,
      @JsonKey(name: 'last_reset_date') required final DateTime lastResetDate,
      @JsonKey(name: 'is_trial_active')
      required final bool isTrialActive}) = _$UserUsageModelImpl;
  const _UserUsageModel._() : super._();

  factory _UserUsageModel.fromJson(Map<String, dynamic> json) =
      _$UserUsageModelImpl.fromJson;

  @override
  @JsonKey(name: 'downloads_count')
  int get downloadsCount;
  @override
  @JsonKey(name: 'edits_count')
  int get editsCount;
  @override
  @JsonKey(name: 'downloads_remaining')
  int get downloadsRemaining;
  @override
  @JsonKey(name: 'edits_remaining')
  int get editsRemaining;
  @override
  @JsonKey(name: 'last_reset_date')
  DateTime get lastResetDate;
  @override
  @JsonKey(name: 'is_trial_active')
  bool get isTrialActive;

  /// Create a copy of UserUsageModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserUsageModelImplCopyWith<_$UserUsageModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
