/// Domain entity representing the result of a purchase operation
/// Following Clean Architecture - domain layer entity
class PurchaseResult {
  final bool isSuccess;
  final String? productId;
  final String? transactionId;
  final DateTime? purchaseDate;
  final String? errorMessage;
  final PurchaseResultType type;

  const PurchaseResult._({
    required this.isSuccess,
    required this.type,
    this.productId,
    this.transactionId,
    this.purchaseDate,
    this.errorMessage,
  });

  /// Create successful purchase result
  factory PurchaseResult.success({
    required String productId,
    required String transactionId,
    required DateTime purchaseDate,
  }) {
    return PurchaseResult._(
      isSuccess: true,
      type: PurchaseResultType.success,
      productId: productId,
      transactionId: transactionId,
      purchaseDate: purchaseDate,
    );
  }

  /// Create error purchase result
  factory PurchaseResult.error(String errorMessage) {
    return PurchaseResult._(
      isSuccess: false,
      type: PurchaseResultType.error,
      errorMessage: errorMessage,
    );
  }

  /// Create cancelled purchase result
  factory PurchaseResult.cancelled() {
    return const PurchaseResult._(
      isSuccess: false,
      type: PurchaseResultType.cancelled,
      errorMessage: 'Purchase was cancelled by user',
    );
  }

  /// Create pending purchase result
  factory PurchaseResult.pending({
    required String productId,
    String? transactionId,
  }) {
    return PurchaseResult._(
      isSuccess: false,
      type: PurchaseResultType.pending,
      productId: productId,
      transactionId: transactionId,
      errorMessage: 'Purchase is pending verification',
    );
  }

  /// Create already owned result
  factory PurchaseResult.alreadyOwned(String productId) {
    return PurchaseResult._(
      isSuccess: false,
      type: PurchaseResultType.alreadyOwned,
      productId: productId,
      errorMessage: 'Product is already owned',
    );
  }

  /// Check if purchase was successful
  bool get wasSuccessful => isSuccess && type == PurchaseResultType.success;

  /// Check if purchase was cancelled
  bool get wasCancelled => type == PurchaseResultType.cancelled;

  /// Check if purchase is pending
  bool get isPending => type == PurchaseResultType.pending;

  /// Check if product is already owned
  bool get isAlreadyOwned => type == PurchaseResultType.alreadyOwned;

  /// Check if there was an error
  bool get hasError => type == PurchaseResultType.error;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'is_success': isSuccess,
      'type': type.value,
      'product_id': productId,
      'transaction_id': transactionId,
      'purchase_date': purchaseDate?.toIso8601String(),
      'error_message': errorMessage,
    };
  }

  /// Create from JSON
  factory PurchaseResult.fromJson(Map<String, dynamic> json) {
    return PurchaseResult._(
      isSuccess: json['is_success'] as bool,
      type: PurchaseResultTypeHelper.fromValue(json['type'] as String),
      productId: json['product_id'] as String?,
      transactionId: json['transaction_id'] as String?,
      purchaseDate: json['purchase_date'] != null 
          ? DateTime.parse(json['purchase_date'] as String)
          : null,
      errorMessage: json['error_message'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PurchaseResult &&
        other.isSuccess == isSuccess &&
        other.type == type &&
        other.productId == productId &&
        other.transactionId == transactionId &&
        other.purchaseDate == purchaseDate &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode {
    return isSuccess.hashCode ^
        type.hashCode ^
        productId.hashCode ^
        transactionId.hashCode ^
        purchaseDate.hashCode ^
        errorMessage.hashCode;
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'PurchaseResult.success(productId: $productId, transactionId: $transactionId)';
    } else {
      return 'PurchaseResult.${type.value}(errorMessage: $errorMessage)';
    }
  }
}

/// Purchase result types enumeration
enum PurchaseResultType {
  success,
  error,
  cancelled,
  pending,
  alreadyOwned,
}

/// Extension for PurchaseResultType
extension PurchaseResultTypeExtension on PurchaseResultType {
  String get value {
    switch (this) {
      case PurchaseResultType.success:
        return 'success';
      case PurchaseResultType.error:
        return 'error';
      case PurchaseResultType.cancelled:
        return 'cancelled';
      case PurchaseResultType.pending:
        return 'pending';
      case PurchaseResultType.alreadyOwned:
        return 'already_owned';
    }
  }

  String get displayName {
    switch (this) {
      case PurchaseResultType.success:
        return 'Success';
      case PurchaseResultType.error:
        return 'Error';
      case PurchaseResultType.cancelled:
        return 'Cancelled';
      case PurchaseResultType.pending:
        return 'Pending';
      case PurchaseResultType.alreadyOwned:
        return 'Already Owned';
    }
  }

  static PurchaseResultType fromValue(String value) {
    switch (value) {
      case 'success':
        return PurchaseResultType.success;
      case 'error':
        return PurchaseResultType.error;
      case 'cancelled':
        return PurchaseResultType.cancelled;
      case 'pending':
        return PurchaseResultType.pending;
      case 'already_owned':
        return PurchaseResultType.alreadyOwned;
      default:
        throw ArgumentError('Invalid purchase result type: $value');
    }
  }
}

/// Helper class for PurchaseResultType
class PurchaseResultTypeHelper {
  static PurchaseResultType fromValue(String value) {
    switch (value) {
      case 'success':
        return PurchaseResultType.success;
      case 'error':
        return PurchaseResultType.error;
      case 'cancelled':
        return PurchaseResultType.cancelled;
      case 'pending':
        return PurchaseResultType.pending;
      case 'already_owned':
        return PurchaseResultType.alreadyOwned;
      default:
        throw ArgumentError('Invalid purchase result type: $value');
    }
  }
}
