import 'package:flutter/foundation.dart';
import '../models/subscription_model.dart';

/// 구독 관리 프로바이더
class SubscriptionProvider extends ChangeNotifier {
  UserSubscription? _userSubscription;
  List<FilterPack> _filterPacks = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  UserSubscription? get userSubscription => _userSubscription;
  List<FilterPack> get filterPacks => _filterPacks;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// 현재 구독 플랜
  SubscriptionPlan get currentPlan =>
      _userSubscription?.currentPlan ?? SubscriptionPlan.free;

  /// 구독이 활성화되었는지 확인
  bool get isSubscriptionActive => _userSubscription?.isActive ?? false;

  /// 특정 기능 사용 가능 여부 확인
  bool canUseFeature(String featureId) {
    final plan = currentPlan;
    
    switch (featureId) {
      case 'premium_filters':
        return plan != SubscriptionPlan.free;
      case 'batch_processing':
        return plan == SubscriptionPlan.pro ||
            plan == SubscriptionPlan.proPlus ||
            plan == SubscriptionPlan.premium;
      case 'cloud_backup':
        return plan == SubscriptionPlan.proPlus ||
            plan == SubscriptionPlan.premium;
      case 'advanced_analytics':
        return plan == SubscriptionPlan.proPlus ||
            plan == SubscriptionPlan.premium;
      case 'marketplace':
        return plan == SubscriptionPlan.premium;
      default:
        return false;
    }
  }

  /// 구독 정보 로드
  Future<void> loadSubscription(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 백엔드에서 구독 정보 조회
      // TODO: API 호출 구현
      
      // 임시 데이터 (테스트용)
      _userSubscription = UserSubscription(
        userId: userId,
        currentPlan: SubscriptionPlan.free,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 필터 팩 로드
  Future<void> loadFilterPacks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 백엔드에서 필터 팩 조회
      // TODO: API 호출 구현
      
      // 임시 데이터 (테스트용)
      _filterPacks = [
        FilterPack(
          id: 'cinematic_pack',
          name: 'Cinematic Pack',
          description: '영화 같은 색감 표현',
          price: 4.99,
          filterIds: ['blade_runner', 'wes_anderson', 'a24'],
          downloadCount: 1500,
          rating: 4.8,
          isPremium: true,
        ),
        FilterPack(
          id: 'vintage_pack',
          name: 'Vintage Pack',
          description: '1970s-1990s 필터',
          price: 4.99,
          filterIds: ['1970s', '1980s', '1990s'],
          downloadCount: 2000,
          rating: 4.7,
          isPremium: true,
        ),
      ];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 구독 시작
  Future<bool> startSubscription(SubscriptionPlan plan) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 결제 처리 (Stripe/RevenueCat)
      // TODO: 결제 API 호출 구현
      
      // 구독 정보 업데이트
      _userSubscription = UserSubscription(
        userId: _userSubscription?.userId ?? '',
        currentPlan: plan,
        subscriptionStartDate: DateTime.now(),
        subscriptionEndDate: DateTime.now().add(const Duration(days: 30)),
        isAutoRenewing: true,
        isTrialActive: true,
        trialEndDate: DateTime.now().add(const Duration(days: 7)),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// 구독 취소
  Future<bool> cancelSubscription() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 구독 취소 API 호출
      // TODO: API 호출 구현
      
      _userSubscription = UserSubscription(
        userId: _userSubscription?.userId ?? '',
        currentPlan: SubscriptionPlan.free,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// 필터 팩 구매
  Future<bool> purchaseFilterPack(String packId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 필터 팩 구매 API 호출
      // TODO: API 호출 구현
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// 구독 플랜 업그레이드
  Future<bool> upgradeSubscription(SubscriptionPlan newPlan) async {
    if (currentPlan == newPlan) return false;

    return startSubscription(newPlan);
  }

  /// 에러 초기화
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
