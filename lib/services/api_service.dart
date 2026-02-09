import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/photo_model.dart';

class ApiService {
  final String baseUrl;
  String? _authToken;

  ApiService({required this.baseUrl});

  void setAuthToken(String token) {
    _authToken = token;
  }

  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  // 사용자 정보 조회
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/trpc/auth.me'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['result'];
      }
      return null;
    } catch (e) {
      debugPrint('Error getting current user: $e');
      return null;
    }
  }

  // 사진 저장
  Future<bool> savePhoto({
    required String originalUrl,
    required List<Map<String, dynamic>> variations,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/photo.saveCapture'),
        headers: _getHeaders(),
        body: jsonEncode({
          'originalUrl': originalUrl,
          'variations': variations,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error saving photo: $e');
      return false;
    }
  }

  // 사진 목록 조회
  Future<List<PhotoModel>> getPhotos({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/trpc/photo.getPhotos?limit=$limit&offset=$offset'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final photos = data['result'] as List;
        return photos
            .map((p) => PhotoModel.fromJson(p as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting photos: $e');
      return [];
    }
  }

  // 사진 삭제
  Future<bool> deletePhoto({required String photoId}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/photo.deleteCapture'),
        headers: _getHeaders(),
        body: jsonEncode({
          'id': photoId,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting photo: $e');
      return false;
    }
  }

  // AI 필터 추천
  Future<List<String>> getRecommendedFilters({
    required String imageUrl,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/ai.recommendFilters'),
        headers: _getHeaders(),
        body: jsonEncode({
          'imageUrl': imageUrl,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final recommendations = data['result'] as List;
        return recommendations
            .map((r) => r['filterId'] as String)
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting recommended filters: $e');
      return [];
    }
  }

  // 필터 커스터마이징 저장
  Future<bool> saveFilterCustomization({
    required String filterId,
    required Map<String, dynamic> customization,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/filter.saveCustomization'),
        headers: _getHeaders(),
        body: jsonEncode({
          'filterId': filterId,
          'customization': customization,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error saving filter customization: $e');
      return false;
    }
  }

  // 사용자 선호도 저장
  Future<bool> saveUserPreference({
    required String filterId,
    required String sceneType,
    required double rating,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/user.savePreference'),
        headers: _getHeaders(),
        body: jsonEncode({
          'filterId': filterId,
          'sceneType': sceneType,
          'rating': rating,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error saving user preference: $e');
      return false;
    }
  }

  // 촬영 설정 저장
  Future<bool> saveCaptureSettings({
    required String mode,
    required Map<String, dynamic> settings,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/user.saveCaptureSettings'),
        headers: _getHeaders(),
        body: jsonEncode({
          'mode': mode,
          'settings': settings,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error saving capture settings: $e');
      return false;
    }
  }

  // 로그아웃
  Future<bool> logout() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/auth.logout'),
        headers: _getHeaders(),
      );

      if (response.statusCode == 200) {
        _authToken = null;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error logging out: $e');
      return false;
    }
  }

  // 이미지 업로드 (S3)
  Future<String?> uploadImage({
    required String base64Data,
    required String fileName,
    String contentType = 'image/jpeg',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/trpc/photo.uploadImage'),
        headers: _getHeaders(),
        body: jsonEncode({
          'imageData': base64Data,
          'fileName': fileName,
          'contentType': contentType,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['result']['url'];
      }
      return null;
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }
}
