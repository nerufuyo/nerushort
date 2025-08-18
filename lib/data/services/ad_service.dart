import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/config/environment_config.dart';
import '../../domain/entities/ad_reward.dart';

/// Advertisement service for NeruShort app
/// Manages Google AdMob integration with banner, interstitial, and rewarded ads
/// Following Clean Architecture - service layer for ad operations
class AdService {
  static AdService? _instance;
  static AdService get instance => _instance ??= AdService._();
  AdService._();

  // Ad instances
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  // Ad loading states
  bool _isBannerAdLoaded = false;
  bool _isInterstitialAdLoaded = false;
  bool _isRewardedAdLoaded = false;

  // Ad show cooldowns to prevent spam
  DateTime? _lastInterstitialShown;
  DateTime? _lastRewardedShown;
  static const Duration adCooldown = Duration(minutes: 1);

  // Stream controllers for ad events
  final StreamController<bool> _bannerAdStateController =
      StreamController<bool>.broadcast();
  final StreamController<bool> _interstitialAdStateController =
      StreamController<bool>.broadcast();
  final StreamController<bool> _rewardedAdStateController =
      StreamController<bool>.broadcast();
  final StreamController<AdReward> _adRewardController =
      StreamController<AdReward>.broadcast();

  // Getters for ad states
  bool get isBannerAdLoaded => _isBannerAdLoaded;
  bool get isInterstitialAdLoaded => _isInterstitialAdLoaded;
  bool get isRewardedAdLoaded => _isRewardedAdLoaded;

  // Stream getters
  Stream<bool> get bannerAdState => _bannerAdStateController.stream;
  Stream<bool> get interstitialAdState => _interstitialAdStateController.stream;
  Stream<bool> get rewardedAdState => _rewardedAdStateController.stream;
  Stream<AdReward> get adRewards => _adRewardController.stream;

  /// Initialize AdMob SDK
  Future<void> initialize() async {
    try {
      if (!EnvironmentConfig.isAdsEnabled) {
        throw Exception('AdMob not configured - missing ad unit IDs');
      }

      await MobileAds.instance.initialize();

      // Set request configuration for better ad targeting
      final RequestConfiguration requestConfiguration = RequestConfiguration(
        testDeviceIds: EnvironmentConfig.isDevelopment
            ? ['YOUR_TEST_DEVICE_ID']
            : null,
        tagForChildDirectedTreatment: TagForChildDirectedTreatment.no,
        tagForUnderAgeOfConsent: TagForUnderAgeOfConsent.no,
      );

      await MobileAds.instance.updateRequestConfiguration(requestConfiguration);

      // Pre-load ads
      await Future.wait([
        _loadBannerAd(),
        _loadInterstitialAd(),
        _loadRewardedAd(),
      ]);
    } catch (e) {
      throw Exception('Failed to initialize AdMob: ${e.toString()}');
    }
  }

  /// Load banner ad
  Future<void> _loadBannerAd() async {
    try {
      _bannerAd = BannerAd(
        adUnitId: EnvironmentConfig.getBannerAdUnitId(),
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            _isBannerAdLoaded = true;
            _bannerAdStateController.add(true);
          },
          onAdFailedToLoad: (ad, error) {
            _isBannerAdLoaded = false;
            _bannerAdStateController.add(false);
            ad.dispose();
            _bannerAd = null;

            // Retry loading after delay
            Future.delayed(const Duration(seconds: 30), () {
              if (!_isBannerAdLoaded) {
                _loadBannerAd();
              }
            });
          },
          onAdOpened: (ad) {
            // Ad opened - can track analytics here
          },
          onAdClosed: (ad) {
            // Ad closed - reload banner ad
            _loadBannerAd();
          },
        ),
      );

      await _bannerAd!.load();
    } catch (e) {
      _isBannerAdLoaded = false;
      _bannerAdStateController.add(false);
      throw Exception('Failed to load banner ad: ${e.toString()}');
    }
  }

  /// Load interstitial ad
  Future<void> _loadInterstitialAd() async {
    try {
      await InterstitialAd.load(
        adUnitId: EnvironmentConfig.getInterstitialAdUnitId(),
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _isInterstitialAdLoaded = true;
            _interstitialAdStateController.add(true);

            // Set full screen callback
            _interstitialAd!.setImmersiveMode(true);
            _interstitialAd!.fullScreenContentCallback =
                FullScreenContentCallback(
                  onAdShowedFullScreenContent: (ad) {
                    // Ad showed
                  },
                  onAdDismissedFullScreenContent: (ad) {
                    ad.dispose();
                    _interstitialAd = null;
                    _isInterstitialAdLoaded = false;
                    _interstitialAdStateController.add(false);

                    // Pre-load next interstitial ad
                    _loadInterstitialAd();
                  },
                  onAdFailedToShowFullScreenContent: (ad, error) {
                    ad.dispose();
                    _interstitialAd = null;
                    _isInterstitialAdLoaded = false;
                    _interstitialAdStateController.add(false);

                    // Retry loading
                    _loadInterstitialAd();
                  },
                );
          },
          onAdFailedToLoad: (error) {
            _isInterstitialAdLoaded = false;
            _interstitialAdStateController.add(false);

            // Retry loading after delay
            Future.delayed(const Duration(seconds: 30), () {
              if (!_isInterstitialAdLoaded) {
                _loadInterstitialAd();
              }
            });
          },
        ),
      );
    } catch (e) {
      _isInterstitialAdLoaded = false;
      _interstitialAdStateController.add(false);
      throw Exception('Failed to load interstitial ad: ${e.toString()}');
    }
  }

  /// Load rewarded ad
  Future<void> _loadRewardedAd() async {
    try {
      await RewardedAd.load(
        adUnitId: EnvironmentConfig.getRewardedAdUnitId(),
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewardedAd = ad;
            _isRewardedAdLoaded = true;
            _rewardedAdStateController.add(true);

            // Set full screen callback
            _rewardedAd!.setImmersiveMode(true);
            _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdShowedFullScreenContent: (ad) {
                // Ad showed
              },
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _rewardedAd = null;
                _isRewardedAdLoaded = false;
                _rewardedAdStateController.add(false);

                // Pre-load next rewarded ad
                _loadRewardedAd();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                _rewardedAd = null;
                _isRewardedAdLoaded = false;
                _rewardedAdStateController.add(false);

                // Retry loading
                _loadRewardedAd();
              },
            );
          },
          onAdFailedToLoad: (error) {
            _isRewardedAdLoaded = false;
            _rewardedAdStateController.add(false);

            // Retry loading after delay
            Future.delayed(const Duration(seconds: 30), () {
              if (!_isRewardedAdLoaded) {
                _loadRewardedAd();
              }
            });
          },
        ),
      );
    } catch (e) {
      _isRewardedAdLoaded = false;
      _rewardedAdStateController.add(false);
      throw Exception('Failed to load rewarded ad: ${e.toString()}');
    }
  }

  /// Show interstitial ad
  Future<bool> showInterstitialAd() async {
    try {
      // Check cooldown
      if (_lastInterstitialShown != null &&
          DateTime.now().difference(_lastInterstitialShown!) < adCooldown) {
        return false;
      }

      if (_interstitialAd == null || !_isInterstitialAdLoaded) {
        await _loadInterstitialAd();
        return false;
      }

      await _interstitialAd!.show();
      _lastInterstitialShown = DateTime.now();
      return true;
    } catch (e) {
      throw Exception('Failed to show interstitial ad: ${e.toString()}');
    }
  }

  /// Show rewarded ad
  Future<bool> showRewardedAd() async {
    try {
      // Check cooldown
      if (_lastRewardedShown != null &&
          DateTime.now().difference(_lastRewardedShown!) < adCooldown) {
        return false;
      }

      if (_rewardedAd == null || !_isRewardedAdLoaded) {
        await _loadRewardedAd();
        return false;
      }

      final Completer<bool> completer = Completer<bool>();

      _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          // User earned reward
          final adReward = AdReward(
            type: reward.type,
            amount: reward.amount.toInt(),
            timestamp: DateTime.now(),
          );
          _adRewardController.add(adReward);
          completer.complete(true);
        },
      );

      _lastRewardedShown = DateTime.now();
      return await completer.future;
    } catch (e) {
      throw Exception('Failed to show rewarded ad: ${e.toString()}');
    }
  }

  /// Get banner ad widget
  Widget? getBannerAdWidget() {
    if (_bannerAd != null && _isBannerAdLoaded) {
      return SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    }
    return null;
  }

  /// Check if ads are available
  bool get areAdsAvailable => EnvironmentConfig.isAdsEnabled;

  /// Check if user can watch rewarded ad (respecting cooldown)
  bool canWatchRewardedAd() {
    if (!_isRewardedAdLoaded) return false;

    if (_lastRewardedShown == null) return true;

    return DateTime.now().difference(_lastRewardedShown!) >= adCooldown;
  }

  /// Check if interstitial ad can be shown (respecting cooldown)
  bool canShowInterstitialAd() {
    if (!_isInterstitialAdLoaded) return false;

    if (_lastInterstitialShown == null) return true;

    return DateTime.now().difference(_lastInterstitialShown!) >= adCooldown;
  }

  /// Dispose all ads and clean up
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();

    _bannerAdStateController.close();
    _interstitialAdStateController.close();
    _rewardedAdStateController.close();
    _adRewardController.close();

    _bannerAd = null;
    _interstitialAd = null;
    _rewardedAd = null;

    _isBannerAdLoaded = false;
    _isInterstitialAdLoaded = false;
    _isRewardedAdLoaded = false;
  }

  /// Reload all ads (useful after network reconnection)
  Future<void> reloadAds() async {
    await Future.wait([
      _loadBannerAd(),
      _loadInterstitialAd(),
      _loadRewardedAd(),
    ]);
  }
}
