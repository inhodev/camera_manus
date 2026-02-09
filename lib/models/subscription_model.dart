/// 구독 플랜 정의
enum SubscriptionPlan {
  free,
  pro,
  proPlus,
  premium,
}

/// 구독 플랜 정보
class SubscriptionPlanInfo {
  final SubscriptionPlan plan;
  final String name;
  final String description;
  final double monthlyPrice;
  final double yearlyPrice;
  final List<String> features;
  final bool hasFreeTrial;
  final int freeTrialDays;

  const SubscriptionPlanInfo({
    required this.plan,
    required this.name,
    required this.description,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.features,
    this.hasFreeTrial = false,
    this.freeTrialDays = 0,
  });

  /// 모든 구독 플랜 정보
  static final Map<SubscriptionPlan, SubscriptionPlanInfo> plans = {
    SubscriptionPlan.free: SubscriptionPlanInfo(
      plan: SubscriptionPlan.free,
      name: 'Free',
      description: '기본 필터로 시작하기',
      monthlyPrice: 0,
      yearlyPrice: 0,
      features: [
        '기본 필터 10개',
        '월 50장 저장',
        '기본 AI 추천',
        '커뮤니티 피드 보기',
      ],
    ),
    SubscriptionPlan.pro: SubscriptionPlanInfo(
      plan: SubscriptionPlan.pro,
      name: 'Pro',
      description: '프리미엄 필터 전체 이용',
      monthlyPrice: 4.99,
      yearlyPrice: 49.99,
      features: [
        '프리미엄 필터 40개',
        '무제한 저장',
        '고급 AI 추천',
        '배치 처리 (월 10회)',
        '필터 블렌딩',
        '커뮤니티 피드 작성',
      ],
      hasFreeTrial: true,
      freeTrialDays: 7,
    ),
    SubscriptionPlan.proPlus: SubscriptionPlanInfo(
      plan: SubscriptionPlan.proPlus,
      name: 'Pro+',
      description: 'Pro + AI 분석 및 클라우드 백업',
      monthlyPrice: 9.99,
      yearlyPrice: 99.99,
      features: [
        'Pro의 모든 기능',
        'AI 장면 분석 (무제한)',
        '클라우드 백업 (100GB)',
        '고급 편집 도구',
        '배치 처리 (무제한)',
        '분석 대시보드',
      ],
      hasFreeTrial: true,
      freeTrialDays: 7,
    ),
    SubscriptionPlan.premium: SubscriptionPlanInfo(
      plan: SubscriptionPlan.premium,
      name: 'Premium',
      description: '모든 기능 + 마켓플레이스',
      monthlyPrice: 14.99,
      yearlyPrice: 149.99,
      features: [
        'Pro+의 모든 기능',
        '마켓플레이스 접근',
        '필터 판매 기능',
        '우선 고객 지원',
        '월 1회 커스텀 필터',
        '베타 기능 접근',
      ],
      hasFreeTrial: true,
      freeTrialDays: 14,
    ),
  };

  /// 플랜 정보 조회
  static SubscriptionPlanInfo? getPlanInfo(SubscriptionPlan plan) {
    return plans[plan];
  }
}

/// 사용자 구독 정보
class UserSubscription {
  final String userId;
  final SubscriptionPlan currentPlan;
  final DateTime? subscriptionStartDate;
  final DateTime? subscriptionEndDate;
  final bool isAutoRenewing;
  final String? transactionId;
  final bool isTrialActive;
  final DateTime? trialEndDate;

  const UserSubscription({
    required this.userId,
    required this.currentPlan,
    this.subscriptionStartDate,
    this.subscriptionEndDate,
    this.isAutoRenewing = false,
    this.transactionId,
    this.isTrialActive = false,
    this.trialEndDate,
  });

  /// 구독이 활성화되었는지 확인
  bool get isActive {
    if (currentPlan == SubscriptionPlan.free) return true;
    
    final now = DateTime.now();
    if (isTrialActive && trialEndDate != null) {
      return now.isBefore(trialEndDate!);
    }
    
    if (subscriptionEndDate != null) {
      return now.isBefore(subscriptionEndDate!);
    }
    
    return false;
  }

  /// 남은 구독 일수
  int? get daysRemaining {
    final endDate = subscriptionEndDate ?? trialEndDate;
    if (endDate == null) return null;
    
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    
    return endDate.difference(now).inDays;
  }

  /// JSON 직렬화
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'currentPlan': currentPlan.toString(),
      'subscriptionStartDate': subscriptionStartDate?.toIso8601String(),
      'subscriptionEndDate': subscriptionEndDate?.toIso8601String(),
      'isAutoRenewing': isAutoRenewing,
      'transactionId': transactionId,
      'isTrialActive': isTrialActive,
      'trialEndDate': trialEndDate?.toIso8601String(),
    };
  }

  /// JSON 역직렬화
  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    return UserSubscription(
      userId: json['userId'] as String,
      currentPlan: SubscriptionPlan.values.firstWhere(
        (e) => e.toString() == json['currentPlan'],
        orElse: () => SubscriptionPlan.free,
      ),
      subscriptionStartDate: json['subscriptionStartDate'] != null
          ? DateTime.parse(json['subscriptionStartDate'] as String)
          : null,
      subscriptionEndDate: json['subscriptionEndDate'] != null
          ? DateTime.parse(json['subscriptionEndDate'] as String)
          : null,
      isAutoRenewing: json['isAutoRenewing'] as bool? ?? false,
      transactionId: json['transactionId'] as String?,
      isTrialActive: json['isTrialActive'] as bool? ?? false,
      trialEndDate: json['trialEndDate'] != null
          ? DateTime.parse(json['trialEndDate'] as String)
          : null,
    );
  }
}

/// 필터 팩 정의
class FilterPack {
  final String id;
  final String name;
  final String description;
  final double price;
  final List<String> filterIds;
  final String? imageUrl;
  final int downloadCount;
  final double rating;
  final bool isPremium;

  const FilterPack({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.filterIds,
    this.imageUrl,
    this.downloadCount = 0,
    this.rating = 0,
    this.isPremium = false,
  });

  /// JSON 직렬화
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'filterIds': filterIds,
      'imageUrl': imageUrl,
      'downloadCount': downloadCount,
      'rating': rating,
      'isPremium': isPremium,
    };
  }

  /// JSON 역직렬화
  factory FilterPack.fromJson(Map<String, dynamic> json) {
    return FilterPack(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      filterIds: List<String>.from(json['filterIds'] as List),
      imageUrl: json['imageUrl'] as String?,
      downloadCount: json['downloadCount'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      isPremium: json['isPremium'] as bool? ?? false,
    );
  }
}
