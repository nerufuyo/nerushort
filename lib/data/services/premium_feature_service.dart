import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../../core/errors/app_error.dart';

/// Service for managing premium features and access control
/// Following SRP - handles premium feature validation and gating
class PremiumFeatureService {
  final UserRepository _userRepository;

  PremiumFeatureService(this._userRepository);

  /// Check if user has access to HD quality downloads
  Future<bool> canAccessHDQuality() async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return false;
      
      // Premium users get unlimited HD access
      if (user.isPremium) return true;
      
      // Free users get limited HD downloads
      final usage = await _userRepository.getUserUsage();
      return usage.downloadsRemaining > 0;
    } catch (e) {
      return false;
    }
  }

  /// Check if user has access to watermark removal
  Future<bool> canRemoveWatermark() async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return false;
      
      // Premium users get unlimited watermark removal
      if (user.isPremium) return true;
      
      // Free users get limited watermark removal attempts
      final usage = await _userRepository.getUserUsage();
      return usage.editsRemaining > 0;
    } catch (e) {
      return false;
    }
  }

  /// Check if user has access to video trimming features
  Future<bool> canAccessVideoTrimming() async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return false;
      
      // Premium users get unlimited trimming
      if (user.isPremium) return true;
      
      // Free users get limited trimming attempts
      final usage = await _userRepository.getUserUsage();
      return usage.editsRemaining > 0;
    } catch (e) {
      return false;
    }
  }

  /// Check if user needs to watch ads for feature access
  Future<bool> requiresAdViewing({required PremiumFeature feature}) async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return true;
      
      // Premium users don't need to watch ads
      if (user.isPremium) return false;
      
      final usage = await _userRepository.getUserUsage();
      
      switch (feature) {
        case PremiumFeature.hdDownload:
          return usage.downloadsRemaining <= 0;
        case PremiumFeature.watermarkRemoval:
          return usage.editsRemaining <= 0;
        case PremiumFeature.videoTrimming:
          return usage.editsRemaining <= 0;
        case PremiumFeature.unlimitedDownloads:
          return !user.isPremium;
      }
    } catch (e) {
      return true;
    }
  }

  /// Validate feature access and throw appropriate errors
  Future<void> validateFeatureAccess({
    required PremiumFeature feature,
    bool throwError = true,
  }) async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) {
        if (throwError) {
          throw const AuthenticationError(
            message: 'Please login to access this feature',
            code: 'AUTH_REQUIRED',
          );
        }
        return;
      }

      // Premium users have access to everything
      if (user.isPremium) return;

      final usage = await _userRepository.getUserUsage();
      
      switch (feature) {
        case PremiumFeature.hdDownload:
          if (usage.downloadsRemaining <= 0) {
            if (throwError) {
              throw const QuotaExceededError(
                message: 'HD download quota exceeded. Watch an ad or upgrade to premium.',
                code: 'HD_QUOTA_EXCEEDED',
              );
            }
          }
          break;
          
        case PremiumFeature.watermarkRemoval:
          if (usage.editsRemaining <= 0) {
            if (throwError) {
              throw const QuotaExceededError(
                message: 'Watermark removal quota exceeded. Watch an ad or upgrade to premium.',
                code: 'WATERMARK_QUOTA_EXCEEDED',
              );
            }
          }
          break;
          
        case PremiumFeature.videoTrimming:
          if (usage.editsRemaining <= 0) {
            if (throwError) {
              throw const QuotaExceededError(
                message: 'Video editing quota exceeded. Watch an ad or upgrade to premium.',
                code: 'EDIT_QUOTA_EXCEEDED',
              );
            }
          }
          break;
          
        case PremiumFeature.unlimitedDownloads:
          if (throwError) {
            throw const QuotaExceededError(
              message: 'Unlimited downloads require premium subscription.',
              code: 'PREMIUM_REQUIRED',
            );
          }
          break;
      }
    } catch (e) {
      if (e is AppError) rethrow;
      if (throwError) {
        throw NetworkError(
          message: 'Failed to validate feature access: ${e.toString()}',
          code: 'FEATURE_VALIDATION_FAILED',
        );
      }
    }
  }

  /// Get remaining quota for a specific feature
  Future<int> getRemainingQuota(PremiumFeature feature) async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) return 0;
      
      // Premium users have unlimited quota
      if (user.isPremium) return -1; // -1 indicates unlimited
      
      final usage = await _userRepository.getUserUsage();
      
      switch (feature) {
        case PremiumFeature.hdDownload:
        case PremiumFeature.unlimitedDownloads:
          return usage.downloadsRemaining;
        case PremiumFeature.watermarkRemoval:
        case PremiumFeature.videoTrimming:
          return usage.editsRemaining;
      }
    } catch (e) {
      return 0;
    }
  }

  /// Consume quota for a feature (call after successful usage)
  Future<void> consumeQuota(PremiumFeature feature) async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null || user.isPremium) return;
      
      final usage = await _userRepository.getUserUsage();
      UserUsage updatedUsage;
      
      switch (feature) {
        case PremiumFeature.hdDownload:
        case PremiumFeature.unlimitedDownloads:
          updatedUsage = usage.copyWith(
            downloadsRemaining: usage.downloadsRemaining - 1,
          );
          break;
        case PremiumFeature.watermarkRemoval:
        case PremiumFeature.videoTrimming:
          updatedUsage = usage.copyWith(
            editsRemaining: usage.editsRemaining - 1,
          );
          break;
      }
      
      await _userRepository.updateUsage(updatedUsage);
    } catch (e) {
      // Log error but don't throw - quota consumption failure shouldn't block usage
    }
  }

  /// Restore quota after ad viewing
  Future<void> restoreQuotaAfterAd(PremiumFeature feature) async {
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null || user.isPremium) return;
      
      final usage = await _userRepository.getUserUsage();
      UserUsage updatedUsage;
      
      // Restore 1 unit of quota after watching ad
      switch (feature) {
        case PremiumFeature.hdDownload:
        case PremiumFeature.unlimitedDownloads:
          updatedUsage = usage.copyWith(
            downloadsRemaining: usage.downloadsRemaining + 1,
          );
          break;
        case PremiumFeature.watermarkRemoval:
        case PremiumFeature.videoTrimming:
          updatedUsage = usage.copyWith(
            editsRemaining: usage.editsRemaining + 1,
          );
          break;
      }
      
      await _userRepository.updateUsage(updatedUsage);
    } catch (e) {
      throw NetworkError(
        message: 'Failed to restore quota: ${e.toString()}',
        code: 'QUOTA_RESTORE_FAILED',
      );
    }
  }

  /// Get feature pricing information
  Map<PremiumFeature, PremiumFeatureInfo> getFeaturePricing() {
    return {
      PremiumFeature.hdDownload: const PremiumFeatureInfo(
        name: 'HD Quality Downloads',
        description: 'Download videos in highest available quality',
        freeLimit: 5,
        premiumUnlimited: true,
        adToRestore: true,
      ),
      PremiumFeature.watermarkRemoval: const PremiumFeatureInfo(
        name: 'Watermark Removal',
        description: 'Remove platform watermarks from downloaded videos',
        freeLimit: 3,
        premiumUnlimited: true,
        adToRestore: true,
      ),
      PremiumFeature.videoTrimming: const PremiumFeatureInfo(
        name: 'Video Trimming',
        description: 'Trim videos to your desired length',
        freeLimit: 3,
        premiumUnlimited: true,
        adToRestore: true,
      ),
      PremiumFeature.unlimitedDownloads: const PremiumFeatureInfo(
        name: 'Unlimited Downloads',
        description: 'Download as many videos as you want',
        freeLimit: 10,
        premiumUnlimited: true,
        adToRestore: false,
      ),
    };
  }
}

/// Enumeration of premium features
enum PremiumFeature {
  hdDownload,
  watermarkRemoval,
  videoTrimming,
  unlimitedDownloads,
}

/// Information about a premium feature
class PremiumFeatureInfo {
  final String name;
  final String description;
  final int freeLimit;
  final bool premiumUnlimited;
  final bool adToRestore;

  const PremiumFeatureInfo({
    required this.name,
    required this.description,
    required this.freeLimit,
    required this.premiumUnlimited,
    required this.adToRestore,
  });
}

/// Extension for PremiumFeature
extension PremiumFeatureExtension on PremiumFeature {
  String get displayName {
    switch (this) {
      case PremiumFeature.hdDownload:
        return 'HD Downloads';
      case PremiumFeature.watermarkRemoval:
        return 'Watermark Removal';
      case PremiumFeature.videoTrimming:
        return 'Video Trimming';
      case PremiumFeature.unlimitedDownloads:
        return 'Unlimited Downloads';
    }
  }

  String get description {
    switch (this) {
      case PremiumFeature.hdDownload:
        return 'Download videos in highest available quality';
      case PremiumFeature.watermarkRemoval:
        return 'Remove platform watermarks from videos';
      case PremiumFeature.videoTrimming:
        return 'Trim videos to your desired length';
      case PremiumFeature.unlimitedDownloads:
        return 'No limits on download quantity';
    }
  }
}
