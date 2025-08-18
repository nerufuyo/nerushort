/// Domain entity representing a subscription
/// Following Clean Architecture - domain layer entity
class Subscription {
  final String id;
  final String productId;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime expiryDate;
  final bool autoRenewing;
  final DateTime purchaseDate;
  final DateTime? cancelledAt;
  final String? cancellationReason;

  const Subscription({
    required this.id,
    required this.productId,
    required this.status,
    required this.startDate,
    required this.expiryDate,
    required this.autoRenewing,
    required this.purchaseDate,
    this.cancelledAt,
    this.cancellationReason,
  });

  /// Check if subscription is currently active
  bool get isActive {
    final now = DateTime.now();
    return status == SubscriptionStatus.active && 
           now.isBefore(expiryDate) && 
           now.isAfter(startDate);
  }

  /// Check if subscription is expired
  bool get isExpired {
    return DateTime.now().isAfter(expiryDate);
  }

  /// Get remaining days
  int get remainingDays {
    if (!isActive) return 0;
    final now = DateTime.now();
    final difference = expiryDate.difference(now);
    return difference.inDays > 0 ? difference.inDays : 0;
  }

  /// Check if subscription is in trial period
  bool get isInTrialPeriod {
    final trialEnd = startDate.add(const Duration(days: 7)); // 7-day trial
    return DateTime.now().isBefore(trialEnd) && isActive;
  }

  /// Copy with method for immutable updates
  Subscription copyWith({
    String? id,
    String? productId,
    SubscriptionStatus? status,
    DateTime? startDate,
    DateTime? expiryDate,
    bool? autoRenewing,
    DateTime? purchaseDate,
    DateTime? cancelledAt,
    String? cancellationReason,
  }) {
    return Subscription(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      autoRenewing: autoRenewing ?? this.autoRenewing,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'status': status.value,
      'start_date': startDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'auto_renewing': autoRenewing,
      'purchase_date': purchaseDate.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'cancellation_reason': cancellationReason,
    };
  }

  /// Create from JSON
  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      status: SubscriptionStatusHelper.fromValue(json['status'] as String),
      startDate: DateTime.parse(json['start_date'] as String),
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      autoRenewing: json['auto_renewing'] as bool,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      cancelledAt: json['cancelled_at'] != null 
          ? DateTime.parse(json['cancelled_at'] as String) 
          : null,
      cancellationReason: json['cancellation_reason'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Subscription &&
        other.id == id &&
        other.productId == productId &&
        other.status == status &&
        other.startDate == startDate &&
        other.expiryDate == expiryDate &&
        other.autoRenewing == autoRenewing &&
        other.purchaseDate == purchaseDate &&
        other.cancelledAt == cancelledAt &&
        other.cancellationReason == cancellationReason;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        productId.hashCode ^
        status.hashCode ^
        startDate.hashCode ^
        expiryDate.hashCode ^
        autoRenewing.hashCode ^
        purchaseDate.hashCode ^
        cancelledAt.hashCode ^
        cancellationReason.hashCode;
  }

  @override
  String toString() {
    return 'Subscription(id: $id, productId: $productId, status: $status, '
        'startDate: $startDate, expiryDate: $expiryDate, '
        'autoRenewing: $autoRenewing, isActive: $isActive)';
  }
}

/// Subscription status enumeration
enum SubscriptionStatus {
  active,
  cancelled,
  expired,
  pending,
  failed,
}

/// Extension for SubscriptionStatus
extension SubscriptionStatusExtension on SubscriptionStatus {
  String get value {
    switch (this) {
      case SubscriptionStatus.active:
        return 'active';
      case SubscriptionStatus.cancelled:
        return 'cancelled';
      case SubscriptionStatus.expired:
        return 'expired';
      case SubscriptionStatus.pending:
        return 'pending';
      case SubscriptionStatus.failed:
        return 'failed';
    }
  }

  String get displayName {
    switch (this) {
      case SubscriptionStatus.active:
        return 'Active';
      case SubscriptionStatus.cancelled:
        return 'Cancelled';
      case SubscriptionStatus.expired:
        return 'Expired';
      case SubscriptionStatus.pending:
        return 'Pending';
      case SubscriptionStatus.failed:
        return 'Failed';
    }
  }
}

/// Helper class for SubscriptionStatus
class SubscriptionStatusHelper {
  static SubscriptionStatus fromValue(String value) {
    switch (value) {
      case 'active':
        return SubscriptionStatus.active;
      case 'cancelled':
        return SubscriptionStatus.cancelled;
      case 'expired':
        return SubscriptionStatus.expired;
      case 'pending':
        return SubscriptionStatus.pending;
      case 'failed':
        return SubscriptionStatus.failed;
      default:
        throw ArgumentError('Invalid subscription status: $value');
    }
  }
}

/// Subscription plan types
enum SubscriptionPlan {
  monthly,
  yearly,
  lifetime,
}

/// Extension for SubscriptionPlan
extension SubscriptionPlanExtension on SubscriptionPlan {
  String get value {
    switch (this) {
      case SubscriptionPlan.monthly:
        return 'monthly';
      case SubscriptionPlan.yearly:
        return 'yearly';
      case SubscriptionPlan.lifetime:
        return 'lifetime';
    }
  }

  String get displayName {
    switch (this) {
      case SubscriptionPlan.monthly:
        return 'Monthly';
      case SubscriptionPlan.yearly:
        return 'Yearly';
      case SubscriptionPlan.lifetime:
        return 'Lifetime';
    }
  }

  Duration get duration {
    switch (this) {
      case SubscriptionPlan.monthly:
        return const Duration(days: 30);
      case SubscriptionPlan.yearly:
        return const Duration(days: 365);
      case SubscriptionPlan.lifetime:
        return const Duration(days: 365 * 50); // 50 years
    }
  }
}
