import 'package:crypto/crypto.dart';
import 'dart:convert';

/// 보안 서비스
class SecurityService {
  static final SecurityService _instance = SecurityService._internal();

  factory SecurityService() {
    return _instance;
  }

  SecurityService._internal();

  /// 비밀번호 해싱 (SHA-256)
  String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// 비밀번호 검증
  bool verifyPassword(String password, String hash) {
    return hashPassword(password) == hash;
  }

  /// API 키 마스킹
  String maskApiKey(String apiKey) {
    if (apiKey.length <= 8) {
      return '****';
    }
    final visible = apiKey.substring(0, 4);
    final hidden = '*' * (apiKey.length - 8);
    final end = apiKey.substring(apiKey.length - 4);
    return '$visible$hidden$end';
  }

  /// 토큰 검증
  bool isValidToken(String token) {
    // 토큰 형식 검증 (기본적인 JWT 형식)
    final parts = token.split('.');
    return parts.length == 3;
  }

  /// 토큰 만료 확인
  bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      // JWT 페이로드 디코딩
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final json = jsonDecode(decoded) as Map<String, dynamic>;

      // exp 클레임 확인
      if (json.containsKey('exp')) {
        final exp = json['exp'] as int;
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        return exp < now;
      }

      return false;
    } catch (e) {
      return true;
    }
  }

  /// 입력 검증 - 이메일
  bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// 입력 검증 - URL
  bool isValidUrl(String url) {
    try {
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (e) {
      return false;
    }
  }

  /// 입력 검증 - 파일명
  bool isValidFileName(String fileName) {
    // 위험한 문자 제거
    final invalidChars = RegExp(r'[<>:"/\\|?*]');
    return !invalidChars.hasMatch(fileName) && fileName.isNotEmpty;
  }

  /// SQL 인젝션 방지 - 위험한 문자 제거
  String sanitizeSqlInput(String input) {
    return input
        .replaceAll("'", "''")
        .replaceAll('"', '""')
        .replaceAll(';', '')
        .replaceAll('--', '')
        .replaceAll('/*', '')
        .replaceAll('*/', '');
  }

  /// XSS 방지 - HTML 특수 문자 이스케이프
  String sanitizeHtmlInput(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  /// 파일 크기 검증
  bool isValidFileSize(int fileSize, {int maxSizeMB = 50}) {
    final maxBytes = maxSizeMB * 1024 * 1024;
    return fileSize <= maxBytes;
  }

  /// 파일 타입 검증
  bool isValidImageFile(String fileName) {
    final validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    final extension = fileName.split('.').last.toLowerCase();
    return validExtensions.contains(extension);
  }

  /// 민감한 정보 로깅 방지
  String sanitizeForLogging(String data) {
    // API 키, 토큰, 비밀번호 등 마스킹
    var result = data;
    result = result.replaceAll(RegExp(r'api.?key.+'), 'api_key=****');
    result = result.replaceAll(RegExp(r'token.+'), 'token=****');
    result = result.replaceAll(RegExp(r'password.+'), 'password=****');
    return result;
  }
}

/// 데이터 암호화/복호화 (간단한 Base64)
class DataEncryption {
  /// 데이터 암호화
  static String encrypt(String data) {
    return base64Encode(utf8.encode(data));
  }

  /// 데이터 복호화
  static String decrypt(String encrypted) {
    try {
      return utf8.decode(base64Decode(encrypted));
    } catch (e) {
      return '';
    }
  }
}

/// 권한 관리
class PermissionManager {
  static final PermissionManager _instance = PermissionManager._internal();

  factory PermissionManager() {
    return _instance;
  }

  PermissionManager._internal();

  final Map<String, bool> _permissions = {
    'camera': false,
    'photo_library': false,
    'storage': false,
    'internet': false,
  };

  /// 권한 설정
  void setPermission(String permission, bool granted) {
    _permissions[permission] = granted;
  }

  /// 권한 확인
  bool hasPermission(String permission) {
    return _permissions[permission] ?? false;
  }

  /// 모든 필수 권한 확인
  bool hasAllRequiredPermissions() {
    return _permissions['camera'] == true &&
        _permissions['photo_library'] == true &&
        _permissions['internet'] == true;
  }

  /// 권한 상태 조회
  Map<String, bool> getPermissions() => Map.unmodifiable(_permissions);
}
