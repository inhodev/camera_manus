import 'package:flutter/material.dart';

/// 앱 전체에서 사용할 에러 처리 클래스
class AppError {
  final String code;
  final String message;
  final String? details;
  final StackTrace? stackTrace;

  AppError({
    required this.code,
    required this.message,
    this.details,
    this.stackTrace,
  });

  @override
  String toString() => 'AppError($code): $message${details != null ? '\n$details' : ''}';
}

/// 에러 처리 및 로깅 서비스
class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();

  factory ErrorHandler() {
    return _instance;
  }

  ErrorHandler._internal();

  /// 에러 로그 저장소
  final List<AppError> _errorLog = [];

  /// 최대 로그 개수
  static const int _maxLogSize = 100;

  /// 에러 로깅
  void logError(
    String code,
    String message, {
    String? details,
    StackTrace? stackTrace,
  }) {
    final error = AppError(
      code: code,
      message: message,
      details: details,
      stackTrace: stackTrace,
    );

    _errorLog.add(error);

    // 로그 크기 제한
    if (_errorLog.length > _maxLogSize) {
      _errorLog.removeAt(0);
    }

    // 콘솔에 출력
    debugPrint('❌ $error');
  }

  /// 사용자 친화적 에러 메시지 반환
  String getUserMessage(String code) {
    switch (code) {
      case 'CAMERA_PERMISSION_DENIED':
        return '카메라 권한이 필요합니다.\n설정에서 카메라 권한을 활성화해주세요.';
      case 'CAMERA_INIT_FAILED':
        return '카메라 초기화에 실패했습니다.\n앱을 다시 시작해주세요.';
      case 'FILTER_PROCESSING_FAILED':
        return '필터 처리에 실패했습니다.\n다시 시도해주세요.';
      case 'UPLOAD_FAILED':
        return '파일 업로드에 실패했습니다.\n인터넷 연결을 확인해주세요.';
      case 'NETWORK_ERROR':
        return '네트워크 연결이 끊어졌습니다.\n인터넷 연결을 확인해주세요.';
      case 'TIMEOUT':
        return '요청 시간이 초과되었습니다.\n다시 시도해주세요.';
      case 'AUTH_FAILED':
        return '인증에 실패했습니다.\n다시 로그인해주세요.';
      case 'STORAGE_FULL':
        return '저장 공간이 부족합니다.\n불필요한 파일을 삭제해주세요.';
      case 'MEMORY_ERROR':
        return '메모리가 부족합니다.\n앱을 다시 시작해주세요.';
      default:
        return '오류가 발생했습니다.\n다시 시도해주세요.';
    }
  }

  /// 에러 로그 조회
  List<AppError> getErrorLog() => List.unmodifiable(_errorLog);

  /// 에러 로그 초기화
  void clearErrorLog() {
    _errorLog.clear();
  }

  /// 에러 로그 내보내기
  String exportErrorLog() {
    return _errorLog.map((e) => e.toString()).join('\n\n');
  }
}

/// 에러 처리 유틸리티
class ErrorUtil {
  static final _errorHandler = ErrorHandler();

  /// 카메라 권한 에러
  static AppError cameraPermissionDenied() {
    _errorHandler.logError(
      'CAMERA_PERMISSION_DENIED',
      '카메라 권한이 거부되었습니다',
    );
    return AppError(
      code: 'CAMERA_PERMISSION_DENIED',
      message: _errorHandler.getUserMessage('CAMERA_PERMISSION_DENIED'),
    );
  }

  /// 카메라 초기화 실패
  static AppError cameraInitFailed(String details) {
    _errorHandler.logError(
      'CAMERA_INIT_FAILED',
      '카메라 초기화 실패',
      details: details,
    );
    return AppError(
      code: 'CAMERA_INIT_FAILED',
      message: _errorHandler.getUserMessage('CAMERA_INIT_FAILED'),
      details: details,
    );
  }

  /// 필터 처리 실패
  static AppError filterProcessingFailed(String details) {
    _errorHandler.logError(
      'FILTER_PROCESSING_FAILED',
      '필터 처리 실패',
      details: details,
    );
    return AppError(
      code: 'FILTER_PROCESSING_FAILED',
      message: _errorHandler.getUserMessage('FILTER_PROCESSING_FAILED'),
      details: details,
    );
  }

  /// 업로드 실패
  static AppError uploadFailed(String details) {
    _errorHandler.logError(
      'UPLOAD_FAILED',
      '파일 업로드 실패',
      details: details,
    );
    return AppError(
      code: 'UPLOAD_FAILED',
      message: _errorHandler.getUserMessage('UPLOAD_FAILED'),
      details: details,
    );
  }

  /// 네트워크 에러
  static AppError networkError(String details) {
    _errorHandler.logError(
      'NETWORK_ERROR',
      '네트워크 에러',
      details: details,
    );
    return AppError(
      code: 'NETWORK_ERROR',
      message: _errorHandler.getUserMessage('NETWORK_ERROR'),
      details: details,
    );
  }

  /// 타임아웃
  static AppError timeout(String details) {
    _errorHandler.logError(
      'TIMEOUT',
      '요청 타임아웃',
      details: details,
    );
    return AppError(
      code: 'TIMEOUT',
      message: _errorHandler.getUserMessage('TIMEOUT'),
      details: details,
    );
  }

  /// 인증 실패
  static AppError authFailed(String details) {
    _errorHandler.logError(
      'AUTH_FAILED',
      '인증 실패',
      details: details,
    );
    return AppError(
      code: 'AUTH_FAILED',
      message: _errorHandler.getUserMessage('AUTH_FAILED'),
      details: details,
    );
  }

  /// 저장 공간 부족
  static AppError storageFull() {
    _errorHandler.logError(
      'STORAGE_FULL',
      '저장 공간 부족',
    );
    return AppError(
      code: 'STORAGE_FULL',
      message: _errorHandler.getUserMessage('STORAGE_FULL'),
    );
  }

  /// 메모리 부족
  static AppError memoryError(String details) {
    _errorHandler.logError(
      'MEMORY_ERROR',
      '메모리 부족',
      details: details,
    );
    return AppError(
      code: 'MEMORY_ERROR',
      message: _errorHandler.getUserMessage('MEMORY_ERROR'),
      details: details,
    );
  }

  /// 일반 에러
  static AppError general(String message, {String? details}) {
    _errorHandler.logError(
      'GENERAL_ERROR',
      message,
      details: details,
    );
    return AppError(
      code: 'GENERAL_ERROR',
      message: message,
      details: details,
    );
  }
}

/// 에러 표시 위젯
class ErrorSnackBar {
  static void show(BuildContext context, AppError error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              error.message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (error.details != null) ...[
              const SizedBox(height: 8),
              Text(
                error.details!,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: '닫기',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
