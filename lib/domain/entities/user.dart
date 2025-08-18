/// User entity representing application user
/// Following Clean Architecture - domain layer is independent
class User {
  final String id;
  final String email;
  final String? displayName;
  final String? avatarUrl;
  final bool isPremium;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final UserPreferences preferences;
  final UserUsage usage;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.avatarUrl,
    required this.isPremium,
    required this.createdAt,
    this.lastLoginAt,
    required this.preferences,
    required this.usage,
  });

  /// Copy with method for immutability (OOP principle)
  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? avatarUrl,
    bool? isPremium,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    UserPreferences? preferences,
    UserUsage? usage,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isPremium: isPremium ?? this.isPremium,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      preferences: preferences ?? this.preferences,
      usage: usage ?? this.usage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'User(id: $id, email: $email, isPremium: $isPremium)';
}

/// User preferences for app settings
class UserPreferences {
  final String language;
  final String theme;
  final bool enableNotifications;
  final String downloadLocation;
  final bool autoCleanup;
  final String defaultQuality;
  final bool removeWatermarkByDefault;

  const UserPreferences({
    required this.language,
    required this.theme,
    required this.enableNotifications,
    required this.downloadLocation,
    required this.autoCleanup,
    required this.defaultQuality,
    required this.removeWatermarkByDefault,
  });

  /// Default preferences (KISS - simple defaults)
  factory UserPreferences.defaultPreferences() {
    return const UserPreferences(
      language: 'en',
      theme: 'system',
      enableNotifications: true,
      downloadLocation: '/storage/emulated/0/Download/NeruShort',
      autoCleanup: true,
      defaultQuality: '720p',
      removeWatermarkByDefault: false,
    );
  }

  UserPreferences copyWith({
    String? language,
    String? theme,
    bool? enableNotifications,
    String? downloadLocation,
    bool? autoCleanup,
    String? defaultQuality,
    bool? removeWatermarkByDefault,
  }) {
    return UserPreferences(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      downloadLocation: downloadLocation ?? this.downloadLocation,
      autoCleanup: autoCleanup ?? this.autoCleanup,
      defaultQuality: defaultQuality ?? this.defaultQuality,
      removeWatermarkByDefault:
          removeWatermarkByDefault ?? this.removeWatermarkByDefault,
    );
  }
}

/// User usage tracking for trial limits
class UserUsage {
  final int downloadsCount;
  final int editsCount;
  final int downloadsRemaining;
  final int editsRemaining;
  final DateTime lastResetDate;
  final bool isTrialActive;

  const UserUsage({
    required this.downloadsCount,
    required this.editsCount,
    required this.downloadsRemaining,
    required this.editsRemaining,
    required this.lastResetDate,
    required this.isTrialActive,
  });

  /// Create new trial usage
  factory UserUsage.newTrial() {
    return UserUsage(
      downloadsCount: 0,
      editsCount: 0,
      downloadsRemaining: 10, // AppConstants.maxTrialDownloads
      editsRemaining: 10, // AppConstants.maxTrialEdits
      lastResetDate: DateTime.now(),
      isTrialActive: true,
    );
  }

  /// Check if user can download
  bool get canDownload => downloadsRemaining > 0;

  /// Check if user can edit
  bool get canEdit => editsRemaining > 0;

  /// Check if trial has expired
  bool get isTrialExpired =>
      isTrialActive && downloadsRemaining <= 0 && editsRemaining <= 0;

  UserUsage copyWith({
    int? downloadsCount,
    int? editsCount,
    int? downloadsRemaining,
    int? editsRemaining,
    DateTime? lastResetDate,
    bool? isTrialActive,
  }) {
    return UserUsage(
      downloadsCount: downloadsCount ?? this.downloadsCount,
      editsCount: editsCount ?? this.editsCount,
      downloadsRemaining: downloadsRemaining ?? this.downloadsRemaining,
      editsRemaining: editsRemaining ?? this.editsRemaining,
      lastResetDate: lastResetDate ?? this.lastResetDate,
      isTrialActive: isTrialActive ?? this.isTrialActive,
    );
  }

  /// Consume download attempt
  UserUsage consumeDownload() {
    return copyWith(
      downloadsCount: downloadsCount + 1,
      downloadsRemaining: downloadsRemaining > 0 ? downloadsRemaining - 1 : 0,
    );
  }

  /// Consume edit attempt
  UserUsage consumeEdit() {
    return copyWith(
      editsCount: editsCount + 1,
      editsRemaining: editsRemaining > 0 ? editsRemaining - 1 : 0,
    );
  }
}
