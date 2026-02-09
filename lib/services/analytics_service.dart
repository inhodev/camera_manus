import 'package:flutter/material.dart';

/// 분석 이벤트 타입
enum AnalyticsEventType {
  appLaunch,
  appClose,
  screenView,
  cameraCapture,
  filterApplied,
  photoUpload,
  photoDelete,
  galleryView,
  settingsChanged,
  userLogin,
  userLogout,
  error,
}

/// 분석 이벤트
class AnalyticsEvent {
  final AnalyticsEventType type;
  final String name;
  final Map<String, dynamic>? properties;
  final DateTime timestamp;

  AnalyticsEvent({
    required this.type,
    required this.name,
    this.properties,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() => 'AnalyticsEvent($name) at $timestamp';
}

/// 분석 서비스
class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();

  factory AnalyticsService() {
    return _instance;
  }

  AnalyticsService._internal();

  final List<AnalyticsEvent> _events = [];
  static const int _maxEventsSize = 500;

  /// 이벤트 기록
  void logEvent(
    AnalyticsEventType type,
    String name, {
    Map<String, dynamic>? properties,
  }) {
    final event = AnalyticsEvent(
      type: type,
      name: name,
      properties: properties,
    );

    _events.add(event);

    // 이벤트 크기 제한
    if (_events.length > _maxEventsSize) {
      _events.removeAt(0);
    }

    debugPrint('📊 Analytics: $event');
  }

  /// 화면 조회
  void logScreenView(String screenName) {
    logEvent(
      AnalyticsEventType.screenView,
      'screen_view',
      properties: {'screen_name': screenName},
    );
  }

  /// 카메라 촬영
  void logCameraCapture({
    String? filterId,
    String? filterName,
    String? ratio,
  }) {
    logEvent(
      AnalyticsEventType.cameraCapture,
      'camera_capture',
      properties: {
        'filter_id': filterId,
        'filter_name': filterName,
        'ratio': ratio,
      },
    );
  }

  /// 필터 적용
  void logFilterApplied(String filterId, String filterName) {
    logEvent(
      AnalyticsEventType.filterApplied,
      'filter_applied',
      properties: {
        'filter_id': filterId,
        'filter_name': filterName,
      },
    );
  }

  /// 사진 업로드
  void logPhotoUpload({
    String? photoId,
    int? fileSize,
    int? durationMs,
  }) {
    logEvent(
      AnalyticsEventType.photoUpload,
      'photo_upload',
      properties: {
        'photo_id': photoId,
        'file_size': fileSize,
        'duration_ms': durationMs,
      },
    );
  }

  /// 사진 삭제
  void logPhotoDelete(String photoId) {
    logEvent(
      AnalyticsEventType.photoDelete,
      'photo_delete',
      properties: {'photo_id': photoId},
    );
  }

  /// 갤러리 조회
  void logGalleryView({
    int? photoCount,
    String? sortBy,
    String? filterBy,
  }) {
    logEvent(
      AnalyticsEventType.galleryView,
      'gallery_view',
      properties: {
        'photo_count': photoCount,
        'sort_by': sortBy,
        'filter_by': filterBy,
      },
    );
  }

  /// 설정 변경
  void logSettingsChanged(String settingName, dynamic value) {
    logEvent(
      AnalyticsEventType.settingsChanged,
      'settings_changed',
      properties: {
        'setting_name': settingName,
        'value': value,
      },
    );
  }

  /// 사용자 로그인
  void logUserLogin() {
    logEvent(
      AnalyticsEventType.userLogin,
      'user_login',
    );
  }

  /// 사용자 로그아웃
  void logUserLogout() {
    logEvent(
      AnalyticsEventType.userLogout,
      'user_logout',
    );
  }

  /// 에러 기록
  void logError(String errorCode, String errorMessage) {
    logEvent(
      AnalyticsEventType.error,
      'error',
      properties: {
        'error_code': errorCode,
        'error_message': errorMessage,
      },
    );
  }

  /// 이벤트 조회
  List<AnalyticsEvent> getEvents() => List.unmodifiable(_events);

  /// 특정 타입의 이벤트 조회
  List<AnalyticsEvent> getEventsByType(AnalyticsEventType type) {
    return _events.where((e) => e.type == type).toList();
  }

  /// 이벤트 통계
  Map<String, int> getEventStats() {
    final stats = <String, int>{};
    for (final event in _events) {
      stats[event.name] = (stats[event.name] ?? 0) + 1;
    }
    return stats;
  }

  /// 이벤트 초기화
  void clearEvents() {
    _events.clear();
  }

  /// 이벤트 내보내기
  String exportEvents() {
    return _events.map((e) => e.toString()).join('\n');
  }
}

/// 분석 서비스 프로바이더
class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _analyticsService = AnalyticsService();

  AnalyticsService get service => _analyticsService;

  void logEvent(
    AnalyticsEventType type,
    String name, {
    Map<String, dynamic>? properties,
  }) {
    _analyticsService.logEvent(type, name, properties: properties);
    notifyListeners();
  }
}
