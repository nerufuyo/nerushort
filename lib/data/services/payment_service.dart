import 'dart:async';
import '../../core/config/environment_config.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/purchase_result.dart';

/// Payment service for handling in-app purchases and subscriptions
/// Following Clean Architecture - service layer for payment operations
class PaymentService {
  static PaymentService? _instance;
  static PaymentService get instance => _instance ??= PaymentService._();
  PaymentService._();

  // Subscription plans
  static const String monthlyPremiumId = 'nerushort_premium_monthly';
  static const String yearlyPremiumId = 'nerushort_premium_yearly';
  static const String lifetimePremiumId = 'nerushort_premium_lifetime';

  // Consumable products (coins, extra downloads, etc.)
  static const String extraDownloadsSmallId = 'extra_downloads_10';
  static const String extraDownloadsMediumId = 'extra_downloads_25';
  static const String extraDownloadsLargeId = 'extra_downloads_50';
  static const String coinsSmallId = 'coins_100';
  static const String coinsMediumId = 'coins_250';
  static const String coinsLargeId = 'coins_500';

  // Stream controllers for purchase events
  final StreamController<PurchaseResult> _purchaseController =
      StreamController<PurchaseResult>.broadcast();
  final StreamController<List<Subscription>> _subscriptionsController =
      StreamController<List<Subscription>>.broadcast();

  // Current subscription state
  Subscription? _currentSubscription;
  List<String> _ownedProducts = [];

  // Getters
  Subscription? get currentSubscription => _currentSubscription;
  List<String> get ownedProducts => List.unmodifiable(_ownedProducts);
  bool get isPremiumActive => _currentSubscription?.isActive ?? false;
  bool get hasLifetimePremium => _ownedProducts.contains(lifetimePremiumId);

  // Stream getters
  Stream<PurchaseResult> get purchaseResults => _purchaseController.stream;
  Stream<List<Subscription>> get subscriptions =>
      _subscriptionsController.stream;

  /// Initialize payment service
  Future<void> initialize() async {
    try {
      if (!EnvironmentConfig.isPaymentsEnabled) {
        throw Exception('Payment system not configured - missing Stripe keys');
      }

      // In a real implementation, this would initialize the payment SDK
      // For now, we'll simulate the initialization
      await _loadUserPurchases();
      await _loadAvailableProducts();
    } catch (e) {
      throw Exception('Failed to initialize payment service: ${e.toString()}');
    }
  }

  /// Load user's existing purchases and subscriptions
  Future<void> _loadUserPurchases() async {
    try {
      // Simulate loading user purchases from backend
      // In real implementation, this would query the backend for user's purchases

      // Mock data for development
      if (EnvironmentConfig.isDevelopment) {
        _ownedProducts = [];
        _currentSubscription = null;
      }
    } catch (e) {
      throw Exception('Failed to load user purchases: ${e.toString()}');
    }
  }

  /// Load available products from the store
  Future<void> _loadAvailableProducts() async {
    try {
      // In real implementation, this would load products from App Store/Play Store
      // For now, we'll use predefined products
    } catch (e) {
      throw Exception('Failed to load available products: ${e.toString()}');
    }
  }

  /// Purchase premium subscription
  Future<PurchaseResult> purchasePremiumSubscription(String productId) async {
    try {
      // Validate product ID
      if (!_isValidSubscriptionId(productId)) {
        return PurchaseResult.error('Invalid subscription product ID');
      }

      // In real implementation, this would trigger the platform purchase flow
      // For now, we'll simulate the purchase
      if (EnvironmentConfig.isDevelopment) {
        // Simulate successful purchase in development
        final subscription = _createMockSubscription(productId);
        _currentSubscription = subscription;

        final result = PurchaseResult.success(
          productId: productId,
          transactionId:
              'mock_transaction_${DateTime.now().millisecondsSinceEpoch}',
          purchaseDate: DateTime.now(),
        );

        _purchaseController.add(result);
        _subscriptionsController.add([subscription]);

        return result;
      }

      // Real implementation would handle actual purchase here
      return PurchaseResult.error('Payment processing not implemented');
    } catch (e) {
      final result = PurchaseResult.error('Purchase failed: ${e.toString()}');
      _purchaseController.add(result);
      return result;
    }
  }

  /// Purchase consumable product (coins, extra downloads)
  Future<PurchaseResult> purchaseConsumableProduct(String productId) async {
    try {
      // Validate product ID
      if (!_isValidConsumableId(productId)) {
        return PurchaseResult.error('Invalid consumable product ID');
      }

      // In real implementation, this would trigger the platform purchase flow
      if (EnvironmentConfig.isDevelopment) {
        // Simulate successful purchase in development
        _ownedProducts.add(productId);

        final result = PurchaseResult.success(
          productId: productId,
          transactionId:
              'mock_transaction_${DateTime.now().millisecondsSinceEpoch}',
          purchaseDate: DateTime.now(),
        );

        _purchaseController.add(result);
        return result;
      }

      // Real implementation would handle actual purchase here
      return PurchaseResult.error('Payment processing not implemented');
    } catch (e) {
      final result = PurchaseResult.error('Purchase failed: ${e.toString()}');
      _purchaseController.add(result);
      return result;
    }
  }

  /// Restore purchases
  Future<void> restorePurchases() async {
    try {
      // In real implementation, this would restore purchases from the platform
      await _loadUserPurchases();

      if (_currentSubscription != null) {
        _subscriptionsController.add([_currentSubscription!]);
      }
    } catch (e) {
      throw Exception('Failed to restore purchases: ${e.toString()}');
    }
  }

  /// Cancel subscription
  Future<bool> cancelSubscription() async {
    try {
      if (_currentSubscription == null) {
        return false;
      }

      // In real implementation, this would cancel the subscription
      // For now, we'll simulate cancellation
      _currentSubscription = _currentSubscription!.copyWith(
        status: SubscriptionStatus.cancelled,
        cancelledAt: DateTime.now(),
      );

      _subscriptionsController.add([_currentSubscription!]);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get subscription pricing information
  Map<String, double> getSubscriptionPricing() {
    // In real implementation, this would get actual pricing from the store
    return {
      monthlyPremiumId: 4.99,
      yearlyPremiumId: 39.99,
      lifetimePremiumId: 99.99,
    };
  }

  /// Get consumable product pricing
  Map<String, double> getConsumablePricing() {
    return {
      extraDownloadsSmallId: 0.99,
      extraDownloadsMediumId: 1.99,
      extraDownloadsLargeId: 3.99,
      coinsSmallId: 0.99,
      coinsMediumId: 2.49,
      coinsLargeId: 4.99,
    };
  }

  /// Check if user has access to premium features
  bool hasPremiumAccess() {
    return hasLifetimePremium || isPremiumActive;
  }

  /// Get remaining days of current subscription
  int getRemainingSubscriptionDays() {
    if (_currentSubscription == null || !_currentSubscription!.isActive) {
      return 0;
    }

    final now = DateTime.now();
    final expiryDate = _currentSubscription!.expiryDate;
    final difference = expiryDate.difference(now);

    return difference.inDays > 0 ? difference.inDays : 0;
  }

  /// Helper methods
  bool _isValidSubscriptionId(String productId) {
    return [
      monthlyPremiumId,
      yearlyPremiumId,
      lifetimePremiumId,
    ].contains(productId);
  }

  bool _isValidConsumableId(String productId) {
    return [
      extraDownloadsSmallId,
      extraDownloadsMediumId,
      extraDownloadsLargeId,
      coinsSmallId,
      coinsMediumId,
      coinsLargeId,
    ].contains(productId);
  }

  Subscription _createMockSubscription(String productId) {
    final now = DateTime.now();
    DateTime expiryDate;

    switch (productId) {
      case monthlyPremiumId:
        expiryDate = now.add(const Duration(days: 30));
        break;
      case yearlyPremiumId:
        expiryDate = now.add(const Duration(days: 365));
        break;
      case lifetimePremiumId:
        expiryDate = now.add(const Duration(days: 365 * 50)); // 50 years
        break;
      default:
        expiryDate = now.add(const Duration(days: 30));
    }

    return Subscription(
      id: 'mock_sub_${DateTime.now().millisecondsSinceEpoch}',
      productId: productId,
      status: SubscriptionStatus.active,
      startDate: now,
      expiryDate: expiryDate,
      autoRenewing: productId != lifetimePremiumId,
      purchaseDate: now,
    );
  }

  /// Dispose and clean up
  void dispose() {
    _purchaseController.close();
    _subscriptionsController.close();
    _currentSubscription = null;
    _ownedProducts.clear();
  }
}
