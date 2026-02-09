import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  late final ApiService _apiService;
  
  bool _isAuthenticated = false;
  bool _isGuestMode = false;
  bool _isLoading = false;
  String? _token;
  Map<String, dynamic>? _user;
  String? _error;

  bool get isAuthenticated => _isAuthenticated;
  bool get isGuestMode => _isGuestMode;
  bool get isLoading => _isLoading;
  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  String? get error => _error;
  
  /// 게스트 모드 또는 로그인 상태
  bool get canUseApp => _isAuthenticated || _isGuestMode;

  AuthProvider() {
    _apiService = ApiService(baseUrl: 'http://localhost:3000');
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      
      // 저장된 토큰 확인
      _token = prefs.getString('auth_token');
      
      if (_token != null) {
        _apiService.setAuthToken(_token!);
        try {
          // 토큰 검증
          final user = await _apiService.getCurrentUser();
          if (user != null) {
            _user = user;
            _isAuthenticated = true;
            _isGuestMode = false;
          } else {
            // 토큰 무효 - 게스트 모드로 전환
            await logout();
            _isGuestMode = true;
          }
        } catch (e) {
          // API 호출 실패 - 게스트 모드로 전환
          _isGuestMode = true;
        }
      } else {
        // 저장된 토큰 없음 - 게스트 모드 활성화
        _isGuestMode = true;
      }
    } catch (e) {
      _error = e.toString();
      // 초기화 실패해도 게스트 모드로 진행
      _isGuestMode = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 게스트 모드로 앱 사용 시작
  void startGuestMode() {
    _isGuestMode = true;
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }

  Future<bool> login(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      _token = token;
      _apiService.setAuthToken(token);

      try {
        final user = await _apiService.getCurrentUser();
        if (user != null) {
          _user = user;
          _isAuthenticated = true;
          _isGuestMode = false;
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = '사용자 정보를 가져올 수 없습니다';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } catch (e) {
        // API 호출 실패해도 토큰 저장 후 로그인 상태로 설정
        _isAuthenticated = true;
        _isGuestMode = false;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_token != null) {
        try {
          await _apiService.logout();
        } catch (e) {
          // API 호출 실패해도 로컬 상태는 정리
        }
      }
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      _token = null;
      _user = null;
      _isAuthenticated = false;
      _isGuestMode = true; // 로그아웃 후 게스트 모드로 전환
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String getLoginUrl() {
    return 'https://api.manus.im/oauth/authorize?client_id=your-app-id&redirect_uri=http://localhost:3000/api/oauth/callback&response_type=code&scope=openid%20profile%20email';
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
