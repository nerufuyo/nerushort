/// Domain entity representing an advertisement reward
/// Following Clean Architecture - domain layer entity
class AdReward {
  final String type;
  final int amount;
  final DateTime timestamp;
  final String description;

  const AdReward({
    required this.type,
    required this.amount,
    required this.timestamp,
    this.description = '',
  });

  factory AdReward.fromJson(Map<String, dynamic> json) {
    return AdReward(
      type: json['type'] as String,
      amount: json['amount'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'description': description,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdReward &&
        other.type == type &&
        other.amount == amount &&
        other.timestamp == timestamp &&
        other.description == description;
  }

  @override
  int get hashCode {
    return type.hashCode ^
        amount.hashCode ^
        timestamp.hashCode ^
        description.hashCode;
  }

  @override
  String toString() {
    return 'AdReward(type: $type, amount: $amount, timestamp: $timestamp, description: $description)';
  }
}

/// Ad reward types enumeration
enum AdRewardType {
  downloadQuota,
  editQuota,
  premiumFeature,
  coins,
}

/// Extension to convert AdRewardType to string
extension AdRewardTypeExtension on AdRewardType {
  String get value {
    switch (this) {
      case AdRewardType.downloadQuota:
        return 'download_quota';
      case AdRewardType.editQuota:
        return 'edit_quota';
      case AdRewardType.premiumFeature:
        return 'premium_feature';
      case AdRewardType.coins:
        return 'coins';
    }
  }

  String get displayName {
    switch (this) {
      case AdRewardType.downloadQuota:
        return 'Download Quota';
      case AdRewardType.editQuota:
        return 'Edit Quota';
      case AdRewardType.premiumFeature:
        return 'Premium Feature';
      case AdRewardType.coins:
        return 'Coins';
    }
  }
}

/// Helper methods for creating common ad rewards
class AdRewardFactory {
  AdRewardFactory._();

  /// Create download quota reward
  static AdReward downloadQuota(int amount) {
    return AdReward(
      type: AdRewardType.downloadQuota.value,
      amount: amount,
      timestamp: DateTime.now(),
      description: 'Earned $amount additional downloads',
    );
  }

  /// Create edit quota reward
  static AdReward editQuota(int amount) {
    return AdReward(
      type: AdRewardType.editQuota.value,
      amount: amount,
      timestamp: DateTime.now(),
      description: 'Earned $amount additional edits',
    );
  }

  /// Create premium feature unlock reward
  static AdReward premiumFeature(String featureName) {
    return AdReward(
      type: AdRewardType.premiumFeature.value,
      amount: 1,
      timestamp: DateTime.now(),
      description: 'Unlocked $featureName for limited time',
    );
  }

  /// Create coins reward
  static AdReward coins(int amount) {
    return AdReward(
      type: AdRewardType.coins.value,
      amount: amount,
      timestamp: DateTime.now(),
      description: 'Earned $amount coins',
    );
  }
}
