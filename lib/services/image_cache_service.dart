import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class ImageCacheService {
  static final ImageCacheService _instance = ImageCacheService._internal();
  
  late Directory _cacheDir;
  final Map<String, File> _memoryCache = {};
  final int _maxCacheSize = 100 * 1024 * 1024; // 100MB
  int _currentCacheSize = 0;

  factory ImageCacheService() {
    return _instance;
  }

  ImageCacheService._internal();

  Future<void> initialize() async {
    try {
      _cacheDir = await getTemporaryDirectory();
      await _cleanupOldCache();
    } catch (e) {
      debugPrint('Error initializing cache: $e');
    }
  }

  /// 이미지를 캐시에 저장하고 파일 경로를 반환합니다
  Future<File?> cacheImage({
    required String url,
    required String fileName,
  }) async {
    try {
      // 메모리 캐시 확인
      if (_memoryCache.containsKey(url)) {
        return _memoryCache[url];
      }

      // 디스크 캐시 확인
      final cachedFile = File('${_cacheDir.path}/$fileName');
      if (await cachedFile.exists()) {
        _memoryCache[url] = cachedFile;
        return cachedFile;
      }

      // 네트워크에서 다운로드
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw Exception('Download timeout'),
      );

      if (response.statusCode == 200) {
        // 캐시 크기 확인
        if (_currentCacheSize + response.bodyBytes.length > _maxCacheSize) {
          await _cleanupOldCache();
        }

        // 파일 저장
        await cachedFile.writeAsBytes(response.bodyBytes);
        _currentCacheSize += response.bodyBytes.length;
        _memoryCache[url] = cachedFile;

        return cachedFile;
      }

      return null;
    } catch (e) {
      debugPrint('Error caching image: $e');
      return null;
    }
  }

  /// 캐시된 이미지 파일을 가져옵니다
  Future<File?> getCachedImage(String url) async {
    try {
      if (_memoryCache.containsKey(url)) {
        return _memoryCache[url];
      }

      final fileName = _generateFileName(url);
      final cachedFile = File('${_cacheDir.path}/$fileName');

      if (await cachedFile.exists()) {
        _memoryCache[url] = cachedFile;
        return cachedFile;
      }

      return null;
    } catch (e) {
      debugPrint('Error getting cached image: $e');
      return null;
    }
  }

  /// 특정 이미지 캐시를 삭제합니다
  Future<void> removeCachedImage(String url) async {
    try {
      final fileName = _generateFileName(url);
      final cachedFile = File('${_cacheDir.path}/$fileName');

      if (await cachedFile.exists()) {
        final fileSize = await cachedFile.length();
        await cachedFile.delete();
        _currentCacheSize -= fileSize;
        _memoryCache.remove(url);
      }
    } catch (e) {
      debugPrint('Error removing cached image: $e');
    }
  }

  /// 모든 캐시를 삭제합니다
  Future<void> clearAllCache() async {
    try {
      _memoryCache.clear();
      _currentCacheSize = 0;

      final files = _cacheDir.listSync();
      for (var file in files) {
        if (file is File) {
          await file.delete();
        }
      }
    } catch (e) {
      debugPrint('Error clearing cache: $e');
    }
  }

  /// 오래된 캠시를 정리합니다
  Future<void> _cleanupOldCache() async {
    try {
      final files = _cacheDir.listSync();
      if (files.isEmpty) return;

      // 가장 오래된 파일부터 삭제
      for (var file in files) {
        if (file is File && _currentCacheSize > _maxCacheSize * 0.8) {
          final fileSize = await file.length();
          await file.delete();
          _currentCacheSize -= fileSize;
        }
      }
    } catch (e) {
      debugPrint('Error cleaning up cache: $e');
    }
  }

  /// URL에서 파일명을 생성합니다
  String _generateFileName(String url) {
    return url.hashCode.toString();
  }

  /// 캠시 크기를 반환합니다
  Future<int> getCacheSize() async {
    return _currentCacheSize;
  }

  /// 캐시 크기를 포맷된 문자열로 반환합니다
  String getCacheSizeFormatted() {
    if (_currentCacheSize < 1024) {
      return '${_currentCacheSize}B';
    } else if (_currentCacheSize < 1024 * 1024) {
      return '${(_currentCacheSize / 1024).toStringAsFixed(2)}KB';
    } else {
      return '${(_currentCacheSize / (1024 * 1024)).toStringAsFixed(2)}MB';
    }
  }
}
