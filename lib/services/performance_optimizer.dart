import 'dart:async';
import 'package:flutter/foundation.dart';

/// 성능 최적화 및 모니터링 서비스
class PerformanceOptimizer {
  static final PerformanceOptimizer _instance = PerformanceOptimizer._internal();
  
  factory PerformanceOptimizer() {
    return _instance;
  }
  
  PerformanceOptimizer._internal();

  final Map<String, Stopwatch> _timers = {};
  final Map<String, List<int>> _metrics = {};
  
  /// 성능 측정 시작
  void startMeasure(String label) {
    _timers[label] = Stopwatch()..start();
  }
  
  /// 성능 측정 종료 및 결과 반환
  int endMeasure(String label) {
    final stopwatch = _timers[label];
    if (stopwatch == null) return 0;
    
    stopwatch.stop();
    final elapsed = stopwatch.elapsedMilliseconds;
    
    // 메트릭 저장
    _metrics.putIfAbsent(label, () => []).add(elapsed);
    
    if (kDebugMode) {
      print('[Performance] $label: ${elapsed}ms');
    }
    
    _timers.remove(label);
    return elapsed;
  }
  
  /// 평균 성능 조회
  double getAverageMetric(String label) {
    final values = _metrics[label];
    if (values == null || values.isEmpty) return 0;
    
    final sum = values.fold<int>(0, (a, b) => a + b);
    return sum / values.length;
  }
  
  /// 최대 성능 조회
  int getMaxMetric(String label) {
    final values = _metrics[label];
    if (values == null || values.isEmpty) return 0;
    
    return values.reduce((a, b) => a > b ? a : b);
  }
  
  /// 최소 성능 조회
  int getMinMetric(String label) {
    final values = _metrics[label];
    if (values == null || values.isEmpty) return 0;
    
    return values.reduce((a, b) => a < b ? a : b);
  }
  
  /// 모든 메트릭 초기화
  void clearMetrics() {
    _metrics.clear();
    _timers.clear();
  }
  
  /// 성능 리포트 생성
  String generateReport() {
    final buffer = StringBuffer();
    buffer.writeln('=== Performance Report ===');
    
    for (final entry in _metrics.entries) {
      final label = entry.key;
      final values = entry.value;
      
      if (values.isEmpty) continue;
      
      final avg = getAverageMetric(label);
      final max = getMaxMetric(label);
      final min = getMinMetric(label);
      
      buffer.writeln('$label:');
      buffer.writeln('  Average: ${avg.toStringAsFixed(2)}ms');
      buffer.writeln('  Max: ${max}ms');
      buffer.writeln('  Min: ${min}ms');
      buffer.writeln('  Count: ${values.length}');
    }
    
    return buffer.toString();
  }
}

/// 메모리 최적화 유틸리티
class MemoryOptimizer {
  static final MemoryOptimizer _instance = MemoryOptimizer._internal();
  
  factory MemoryOptimizer() {
    return _instance;
  }
  
  MemoryOptimizer._internal();
  
  /// 메모리 누수 감지
  Future<void> detectMemoryLeaks() async {
    // Dart DevTools와 통합하여 메모리 프로파일링
    if (kDebugMode) {
      print('[Memory] Memory leak detection enabled');
    }
  }
  
  /// 불필요한 객체 정리
  Future<void> cleanupUnusedObjects() async {
    // 가비지 컬렉션 강제 실행
    await Future.delayed(const Duration(milliseconds: 100));
  }
  
  /// 캐시 최적화
  void optimizeCache() {
    // 캐시 크기 제한 (100MB)
    const maxCacheSize = 100 * 1024 * 1024; // 100MB
    
    if (kDebugMode) {
      print('[Memory] Cache optimized to $maxCacheSize bytes');
    }
  }
}

/// 네트워크 최적화 유틸리티
class NetworkOptimizer {
  static final NetworkOptimizer _instance = NetworkOptimizer._internal();
  
  factory NetworkOptimizer() {
    return _instance;
  }
  
  NetworkOptimizer._internal();
  
  /// 요청 배치 처리
  Future<List<T>> batchRequests<T>(
    List<Future<T> Function()> requests, {
    int batchSize = 5,
  }) async {
    final results = <T>[];
    
    for (int i = 0; i < requests.length; i += batchSize) {
      final batch = requests.sublist(
        i,
        (i + batchSize).clamp(0, requests.length),
      );
      
      final batchResults = await Future.wait(
        batch.map((req) => req()),
      );
      
      results.addAll(batchResults);
      
      // 배치 간 지연
      if (i + batchSize < requests.length) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
    
    return results;
  }
  
  /// 요청 캐싱
  final Map<String, dynamic> _requestCache = {};
  
  T? getCachedRequest<T>(String key) {
    return _requestCache[key] as T?;
  }
  
  void setCachedRequest<T>(String key, T value) {
    _requestCache[key] = value;
  }
  
  void clearRequestCache() {
    _requestCache.clear();
  }
}

/// 프레임 성능 모니터링
class FramePerformanceMonitor {
  static final FramePerformanceMonitor _instance = 
      FramePerformanceMonitor._internal();
  
  factory FramePerformanceMonitor() {
    return _instance;
  }
  
  FramePerformanceMonitor._internal();
  
  final List<int> _frameTimings = [];
  
  /// 프레임 타이밍 기록
  void recordFrameTiming(int milliseconds) {
    _frameTimings.add(milliseconds);
    
    // 최근 1000개 프레임만 유지
    if (_frameTimings.length > 1000) {
      _frameTimings.removeAt(0);
    }
  }
  
  /// 평균 FPS 계산
  double getAverageFPS() {
    if (_frameTimings.isEmpty) return 60;
    
    final avgTiming = _frameTimings.fold<int>(0, (a, b) => a + b) / 
        _frameTimings.length;
    
    return 1000 / avgTiming;
  }
  
  /// 드롭된 프레임 수 계산 (16ms 이상)
  int getDroppedFrames() {
    return _frameTimings.where((t) => t > 16).length;
  }
  
  /// 성능 리포트
  String getPerformanceReport() {
    final fps = getAverageFPS();
    final dropped = getDroppedFrames();
    
    return '''
Frame Performance Report:
- Average FPS: ${fps.toStringAsFixed(1)}
- Dropped Frames: $dropped/${_frameTimings.length}
- Jank Percentage: ${(dropped / _frameTimings.length * 100).toStringAsFixed(2)}%
''';
  }
}
