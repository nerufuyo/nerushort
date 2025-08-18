import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/ad_service.dart';
import '../../domain/entities/ad_reward.dart';

/// Provider for advertisement service
final adServiceProvider = Provider<AdService>((ref) {
  return AdService.instance;
});

/// Provider for banner ad loading state
final bannerAdStateProvider = StreamProvider<bool>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.bannerAdState;
});

/// Provider for interstitial ad loading state
final interstitialAdStateProvider = StreamProvider<bool>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.interstitialAdState;
});

/// Provider for rewarded ad loading state
final rewardedAdStateProvider = StreamProvider<bool>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.rewardedAdState;
});

/// Provider for ad rewards stream
final adRewardStreamProvider = StreamProvider<AdReward>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.adRewards;
});

/// Provider for advertisement initialization state
final adInitializationProvider = FutureProvider<void>((ref) async {
  final adService = ref.watch(adServiceProvider);
  await adService.initialize();
});

/// State notifier for managing ad rewards
class AdRewardNotifier extends StateNotifier<List<AdReward>> {
  AdRewardNotifier() : super([]);

  /// Add a new reward to the list
  void addReward(AdReward reward) {
    state = [...state, reward];
  }

  /// Clear all rewards
  void clearRewards() {
    state = [];
  }

  /// Get total rewards by type
  int getTotalRewardsByType(String type) {
    return state
        .where((reward) => reward.type == type)
        .fold(0, (total, reward) => total + reward.amount);
  }

  /// Get recent rewards (last 24 hours)
  List<AdReward> getRecentRewards() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(hours: 24));
    
    return state
        .where((reward) => reward.timestamp.isAfter(yesterday))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  /// Check if user has earned specific reward today
  bool hasEarnedRewardToday(String type) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    return state.any((reward) => 
        reward.type == type && 
        reward.timestamp.isAfter(today));
  }
}

/// Provider for ad rewards state management
final adRewardNotifierProvider = StateNotifierProvider<AdRewardNotifier, List<AdReward>>((ref) {
  return AdRewardNotifier();
});

/// Provider for total download quota from ads
final adDownloadQuotaProvider = Provider<int>((ref) {
  final rewards = ref.watch(adRewardNotifierProvider);
  return rewards
      .where((reward) => reward.type == AdRewardType.downloadQuota.value)
      .fold(0, (total, reward) => total + reward.amount);
});

/// Provider for total edit quota from ads
final adEditQuotaProvider = Provider<int>((ref) {
  final rewards = ref.watch(adRewardNotifierProvider);
  return rewards
      .where((reward) => reward.type == AdRewardType.editQuota.value)
      .fold(0, (total, reward) => total + reward.amount);
});

/// Provider for total coins from ads
final adCoinsProvider = Provider<int>((ref) {
  final rewards = ref.watch(adRewardNotifierProvider);
  return rewards
      .where((reward) => reward.type == AdRewardType.coins.value)
      .fold(0, (total, reward) => total + reward.amount);
});

/// Provider for checking if user can watch rewarded ad
final canWatchRewardedAdProvider = Provider<bool>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.canWatchRewardedAd();
});

/// Provider for checking if interstitial ad can be shown
final canShowInterstitialAdProvider = Provider<bool>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.canShowInterstitialAd();
});

/// Provider for banner ad widget
final bannerAdWidgetProvider = Provider((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.getBannerAdWidget();
});

/// Provider for checking if ads are available
final areAdsAvailableProvider = Provider<bool>((ref) {
  final adService = ref.watch(adServiceProvider);
  return adService.areAdsAvailable;
});

/// Ad interaction use case provider
final adInteractionProvider = Provider<AdInteractionUseCase>((ref) {
  final adService = ref.watch(adServiceProvider);
  return AdInteractionUseCase(adService, ref);
});

/// Use case for ad interactions
class AdInteractionUseCase {
  final AdService _adService;
  final Ref _ref;

  AdInteractionUseCase(this._adService, this._ref);

  /// Show interstitial ad
  Future<bool> showInterstitialAd() async {
    try {
      return await _adService.showInterstitialAd();
    } catch (e) {
      return false;
    }
  }

  /// Show rewarded ad and handle reward
  Future<bool> showRewardedAdForDownloads({int rewardAmount = 5}) async {
    try {
      final success = await _adService.showRewardedAd();
      if (success) {
        final reward = AdRewardFactory.downloadQuota(rewardAmount);
        _ref.read(adRewardNotifierProvider.notifier).addReward(reward);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Show rewarded ad for edit quota
  Future<bool> showRewardedAdForEdits({int rewardAmount = 3}) async {
    try {
      final success = await _adService.showRewardedAd();
      if (success) {
        final reward = AdRewardFactory.editQuota(rewardAmount);
        _ref.read(adRewardNotifierProvider.notifier).addReward(reward);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Show rewarded ad for premium feature unlock
  Future<bool> showRewardedAdForPremiumFeature(String featureName) async {
    try {
      final success = await _adService.showRewardedAd();
      if (success) {
        final reward = AdRewardFactory.premiumFeature(featureName);
        _ref.read(adRewardNotifierProvider.notifier).addReward(reward);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Show rewarded ad for coins
  Future<bool> showRewardedAdForCoins({int rewardAmount = 10}) async {
    try {
      final success = await _adService.showRewardedAd();
      if (success) {
        final reward = AdRewardFactory.coins(rewardAmount);
        _ref.read(adRewardNotifierProvider.notifier).addReward(reward);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Check daily ad limits (prevent abuse)
  bool canWatchAdForReward(String rewardType) {
    final maxAdsPerDay = {
      AdRewardType.downloadQuota.value: 10,
      AdRewardType.editQuota.value: 5,
      AdRewardType.premiumFeature.value: 3,
      AdRewardType.coins.value: 15,
    };

    final limit = maxAdsPerDay[rewardType] ?? 5;
    final todayCount = _getTodayRewardCount(rewardType);
    
    return todayCount < limit && _adService.canWatchRewardedAd();
  }

  int _getTodayRewardCount(String rewardType) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final rewards = _ref.read(adRewardNotifierProvider);
    
    return rewards
        .where((reward) => 
            reward.type == rewardType && 
            reward.timestamp.isAfter(today))
        .length;
  }
}
