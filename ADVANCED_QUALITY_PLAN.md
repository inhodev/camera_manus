# Flutter 모바일 앱 - 고급 코드 품질 개선 계획

**목표:** 코드 품질 점수 9.5/10 이상 달성  
**현재 상태:** 8.6/10  
**개선 목표:** +0.9점 이상

---

## 1️⃣ 코드 구조 및 아키텍처 개선

### 1.1 계층 분리 강화

**현재 상태:**
- UI 계층 (screens)
- 비즈니스 로직 계층 (providers, services)
- 데이터 계층 (models, api_service)

**개선 방안:**
- 프레젠테이션 로직과 비즈니스 로직 완전 분리
- ViewModel 패턴 도입 (복잡한 로직용)
- Repository 패턴 도입 (데이터 접근 추상화)
- 의존성 주입 강화 (GetIt 또는 Provider)

### 1.2 상수 및 설정 중앙화

**개선 사항:**
```dart
// lib/constants/app_constants.dart
class AppConstants {
  static const String appName = '레트로 AI 카메라';
  static const String appVersion = '1.0.0';
  static const int apiTimeout = 30000; // ms
  static const int cacheMaxSize = 100 * 1024 * 1024; // 100MB
}

// lib/constants/colors.dart
class AppColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFF0F172A);
  // ... 모든 색상 정의
}

// lib/constants/strings.dart
class AppStrings {
  static const String cameraTitle = '카메라';
  static const String galleryTitle = '갤러리';
  // ... 모든 문자열 정의
}
```

### 1.3 확장 메서드 정의

**개선 사항:**
```dart
// lib/extensions/context_extensions.dart
extension BuildContextExtensions on BuildContext {
  void showError(String message) => ErrorSnackBar.show(this, AppError(...));
  void showSuccess(String message) => ErrorSnackBar.showSuccess(this, message);
  ThemeData get theme => Theme.of(this);
}

// lib/extensions/string_extensions.dart
extension StringExtensions on String {
  bool get isValidEmail => SecurityService().isValidEmail(this);
  bool get isValidUrl => SecurityService().isValidUrl(this);
  String get sanitized => SecurityService().sanitizeHtmlInput(this);
}

// lib/extensions/list_extensions.dart
extension ListExtensions<T> on List<T> {
  List<T> filterByCondition(bool Function(T) test) => where(test).toList();
  T? firstOrNull() => isEmpty ? null : first;
}
```

---

## 2️⃣ 문서화 및 주석 완성

### 2.1 클래스 및 메서드 주석

**개선 사항:**
```dart
/// 카메라 촬영 및 필터 처리를 담당하는 프로바이더
/// 
/// [CameraProvider]는 다음 기능을 제공합니다:
/// - 카메라 초기화 및 촬영
/// - 필터 선택 및 적용
/// - 비율 설정
/// - 촬영된 사진 저장
/// 
/// 사용 예:
/// ```dart
/// final provider = context.read<CameraProvider>();
/// await provider.capturePhoto();
/// ```
class CameraProvider extends ChangeNotifier {
  /// 사진 촬영
  /// 
  /// [filterId]를 사용하여 필터를 적용하고,
  /// [ratio]에 따라 이미지를 크롭합니다.
  /// 
  /// 반환값: 촬영된 사진 정보
  /// 
  /// 예외:
  /// - [CameraException]: 카메라 오류
  /// - [ProcessingException]: 필터 처리 오류
  Future<PhotoModel> capturePhoto({
    required String filterId,
    required String ratio,
  }) async {
    // ...
  }
}
```

### 2.2 복잡한 로직 인라인 주석

**개선 사항:**
```dart
Future<void> processImage() async {
  // 1. 이미지 로드 및 검증
  final image = await _loadImage();
  if (image == null) throw ImageLoadException();
  
  // 2. 이미지 크롭 (비율에 따라)
  final croppedImage = _cropImage(image, ratio: _selectedRatio);
  
  // 3. 필터 적용 (선택된 필터 기반)
  final filteredImage = await _applyFilter(
    croppedImage,
    filterId: _selectedFilter?.id,
  );
  
  // 4. 이미지 압축 (파일 크기 최적화)
  final compressedImage = await _compressImage(filteredImage);
  
  // 5. S3에 업로드
  final uploadResult = await _uploadToS3(compressedImage);
  
  // 6. 메타데이터 저장
  await _saveMetadata(uploadResult);
}
```

---

## 3️⃣ 에러 처리 강화

### 3.1 커스텀 예외 클래스

**개선 사항:**
```dart
// lib/exceptions/app_exceptions.dart

/// 앱 전체 기본 예외
abstract class AppException implements Exception {
  final String code;
  final String message;
  final String? details;
  final StackTrace? stackTrace;

  AppException({
    required this.code,
    required this.message,
    this.details,
    this.stackTrace,
  });

  @override
  String toString() => 'AppException($code): $message';
}

/// 카메라 관련 예외
class CameraException extends AppException {
  CameraException({
    required String code,
    required String message,
    String? details,
    StackTrace? stackTrace,
  }) : super(
    code: code,
    message: message,
    details: details,
    stackTrace: stackTrace,
  );
}

/// 네트워크 관련 예외
class NetworkException extends AppException {
  NetworkException({
    required String code,
    required String message,
    String? details,
    StackTrace? stackTrace,
  }) : super(
    code: code,
    message: message,
    details: details,
    stackTrace: stackTrace,
  );
}

/// 필터 처리 예외
class FilterException extends AppException {
  FilterException({
    required String code,
    required String message,
    String? details,
    StackTrace? stackTrace,
  }) : super(
    code: code,
    message: message,
    details: details,
    stackTrace: stackTrace,
  );
}
```

### 3.2 에러 복구 로직

**개선 사항:**
```dart
Future<PhotoModel> capturePhotoWithRetry({
  required int maxRetries,
  required Duration retryDelay,
}) async {
  int retryCount = 0;
  
  while (retryCount < maxRetries) {
    try {
      return await capturePhoto();
    } catch (e) {
      retryCount++;
      
      if (retryCount >= maxRetries) {
        // 최대 재시도 횟수 초과
        ErrorHandler().logError(
          'CAPTURE_FAILED_MAX_RETRIES',
          '최대 재시도 횟수 초과',
          details: e.toString(),
        );
        rethrow;
      }
      
      // 재시도 대기
      await Future.delayed(retryDelay);
      debugPrint('Retry $retryCount/$maxRetries');
    }
  }
  
  throw StateError('Unexpected state');
}
```

---

## 4️⃣ 성능 최적화 심화

### 4.1 위젯 리빌드 최소화

**개선 사항:**
```dart
// ❌ 나쁜 예: 불필요한 리빌드
class BadExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CameraProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            // 전체 Column이 리빌드됨
            Text(provider.selectedFilter?.name ?? '필터 없음'),
            ExpensiveWidget(), // 불필요하게 리빌드됨
          ],
        );
      },
    );
  }
}

// ✅ 좋은 예: 필요한 부분만 리빌드
class GoodExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Consumer<CameraProvider>(
          builder: (context, provider, _) {
            return Text(provider.selectedFilter?.name ?? '필터 없음');
          },
        ),
        const ExpensiveWidget(), // const로 리빌드 방지
      ],
    );
  }
}
```

### 4.2 이미지 로딩 최적화

**개선 사항:**
```dart
class OptimizedImageWidget extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const OptimizedImageWidget({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      // 캐싱 설정
      cacheWidth: (width * MediaQuery.of(context).devicePixelRatio).toInt(),
      cacheHeight: (height * MediaQuery.of(context).devicePixelRatio).toInt(),
      // 로딩 중 표시
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      // 에러 처리
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: const Icon(Icons.error),
        );
      },
    );
  }
}
```

---

## 5️⃣ 테스트 커버리지 확대

### 5.1 서비스 단위 테스트

**개선 사항:**
```dart
// lib/services/camera_service.test.dart
void main() {
  group('CameraService', () {
    late CameraService cameraService;

    setUp(() {
      cameraService = CameraService();
    });

    test('카메라 초기화 성공', () async {
      await cameraService.initialize();
      expect(cameraService.isInitialized, true);
    });

    test('사진 촬영 성공', () async {
      await cameraService.initialize();
      final photo = await cameraService.capturePhoto();
      expect(photo, isNotNull);
      expect(photo.data, isNotEmpty);
    });

    test('필터 적용 성공', () async {
      final image = await cameraService.capturePhoto();
      final filtered = await cameraService.applyFilter(
        image,
        filterId: 'kodak-gold',
      );
      expect(filtered, isNotNull);
    });

    tearDown(() async {
      await cameraService.dispose();
    });
  });
}
```

### 5.2 프로바이더 테스트

**개선 사항:**
```dart
// lib/providers/camera_provider.test.dart
void main() {
  group('CameraProvider', () {
    late CameraProvider provider;

    setUp(() {
      provider = CameraProvider();
    });

    test('필터 선택 변경', () {
      expect(provider.selectedFilter, isNull);
      
      provider.selectFilter('kodak-gold');
      
      expect(provider.selectedFilter?.id, 'kodak-gold');
    });

    test('비율 변경', () {
      expect(provider.selectedRatio, '1:1');
      
      provider.setRatio('16:9');
      
      expect(provider.selectedRatio, '16:9');
    });

    test('사진 추가 및 제거', () {
      expect(provider.photos, isEmpty);
      
      final photo = PhotoModel(
        id: '1',
        originalUrl: 'https://example.com/photo.jpg',
        capturedAt: DateTime.now(),
        variations: [],
      );
      
      provider.addPhoto(photo);
      expect(provider.photos, hasLength(1));
      
      provider.removePhoto('1');
      expect(provider.photos, isEmpty);
    });
  });
}
```

---

## 6️⃣ 보안 강화

### 6.1 모든 입력 검증

**개선 사항:**
```dart
class InputValidator {
  /// 모든 입력 검증
  static ValidationResult validateUserInput(String input) {
    // 1. 빈 문자열 확인
    if (input.isEmpty) {
      return ValidationResult.error('입력이 비어있습니다');
    }

    // 2. 길이 확인
    if (input.length > 1000) {
      return ValidationResult.error('입력이 너무 깁니다');
    }

    // 3. 위험한 문자 확인
    if (_containsDangerousCharacters(input)) {
      return ValidationResult.error('허용되지 않는 문자가 포함되어 있습니다');
    }

    // 4. 인젝션 공격 확인
    if (_containsInjectionPatterns(input)) {
      return ValidationResult.error('유효하지 않은 입력입니다');
    }

    return ValidationResult.success();
  }

  static bool _containsDangerousCharacters(String input) {
    final dangerousChars = RegExp(r'[<>\"\'%;()&+]');
    return dangerousChars.hasMatch(input);
  }

  static bool _containsInjectionPatterns(String input) {
    final patterns = [
      RegExp(r'(union|select|insert|update|delete|drop|create)\s+(from|into|table)',
          caseSensitive: false),
      RegExp(r'(<script|javascript:|onerror=|onload=)', caseSensitive: false),
      RegExp(r'(\.\./|\.\.\\)', caseSensitive: false),
    ];
    return patterns.any((pattern) => pattern.hasMatch(input));
  }
}
```

### 6.2 민감한 정보 보호

**개선 사항:**
```dart
class SensitiveDataManager {
  static final _secureStorage = FlutterSecureStorage();

  /// API 키 안전하게 저장
  static Future<void> saveApiKey(String apiKey) async {
    await _secureStorage.write(
      key: 'api_key',
      value: apiKey,
    );
  }

  /// API 키 안전하게 읽기
  static Future<String?> getApiKey() async {
    return await _secureStorage.read(key: 'api_key');
  }

  /// 토큰 안전하게 저장
  static Future<void> saveToken(String token) async {
    await _secureStorage.write(
      key: 'auth_token',
      value: token,
    );
  }

  /// 토큰 안전하게 읽기
  static Future<String?> getToken() async {
    return await _secureStorage.read(key: 'auth_token');
  }

  /// 모든 민감한 정보 삭제
  static Future<void> clearAllSensitiveData() async {
    await _secureStorage.deleteAll();
  }
}
```

---

## 7️⃣ 디자인 시스템 구축

### 7.1 통일된 디자인 토큰

**개선 사항:**
```dart
// lib/theme/app_theme.dart
class AppTheme {
  // 색상
  static const Color primary = Color(0xFF2563EB);
  static const Color secondary = Color(0xFF7C3AED);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceVariant = Color(0xFF334155);
  static const Color onSurface = Color(0xFFE2E8F0);
  static const Color onSurfaceVariant = Color(0xFFCBD5E1);

  // 타이포그래피
  static const TextStyle headingLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.25,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    letterSpacing: 0.25,
  );

  // 간격
  static const double spacing2 = 2.0;
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;

  // 모서리 반경
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;

  // 그림자
  static const BoxShadow shadowSmall = BoxShadow(
    color: Colors.black12,
    blurRadius: 2,
    offset: Offset(0, 1),
  );

  static const BoxShadow shadowMedium = BoxShadow(
    color: Colors.black20,
    blurRadius: 8,
    offset: Offset(0, 4),
  );

  static const BoxShadow shadowLarge = BoxShadow(
    color: Colors.black30,
    blurRadius: 16,
    offset: Offset(0, 8),
  );
}
```

---

## 8️⃣ 접근성 개선

### 8.1 시맨틱 위젯 사용

**개선 사항:**
```dart
// ❌ 나쁜 예: 접근성 없음
class BadAccessibility extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        color: Colors.blue,
        child: const Text('버튼'),
      ),
    );
  }
}

// ✅ 좋은 예: 접근성 있음
class GoodAccessibility extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      label: '카메라 촬영 버튼',
      onTap: () {},
      child: ElevatedButton(
        onPressed: () {},
        child: const Text('촬영'),
      ),
    );
  }
}
```

### 8.2 색상 대비 및 텍스트 크기

**개선 사항:**
```dart
class AccessibleText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int minContrast; // WCAG 기준 (4.5 이상)

  const AccessibleText(
    this.text, {
    super.key,
    this.style,
    this.minContrast = 7, // AAA 기준
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: (style ?? const TextStyle()).copyWith(
        // 최소 14sp (모바일 접근성)
        fontSize: max(14, style?.fontSize ?? 14),
        // 최소 1.5 줄 높이
        height: max(1.5, style?.height ?? 1.5),
      ),
      semanticsLabel: text,
    );
  }
}
```

---

## 9️⃣ 국제화 준비

### 9.1 문자열 외부화

**개선 사항:**
```dart
// lib/l10n/app_localizations.dart
class AppLocalizations {
  static const Map<String, Map<String, String>> _localizedStrings = {
    'ko': {
      'app_title': '레트로 AI 카메라',
      'camera_button': '촬영',
      'gallery_button': '갤러리',
      'settings_button': '설정',
      'error_camera_permission': '카메라 권한이 필요합니다',
    },
    'en': {
      'app_title': 'Retro AI Camera',
      'camera_button': 'Capture',
      'gallery_button': 'Gallery',
      'settings_button': 'Settings',
      'error_camera_permission': 'Camera permission is required',
    },
  };

  static String getString(String key, {String locale = 'ko'}) {
    return _localizedStrings[locale]?[key] ?? key;
  }
}

// 사용 예
Text(AppLocalizations.getString('app_title'))
```

---

## 🔟 빌드 최적화

### 10.1 빌드 크기 최소화

**개선 사항:**
```yaml
# android/app/build.gradle
android {
  buildTypes {
    release {
      // 코드 난독화
      minifyEnabled true
      shrinkResources true
      proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
      
      // 불필요한 리소스 제거
      resConfigs "ko", "en"
      
      // 네이티브 라이브러리 아키텍처 선택
      ndk {
        abiFilters 'arm64-v8a', 'armeabi-v7a'
      }
    }
  }
}
```

### 10.2 불필요한 의존성 제거

**개선 사항:**
```bash
# 사용하지 않는 패키지 확인
flutter pub deps --no-dev

# 불필요한 패키지 제거
flutter pub remove <package_name>

# 의존성 최적화
flutter pub upgrade --major-versions
```

---

## 📈 개선 로드맵

| 단계 | 작업 | 예상 시간 | 목표 점수 |
|------|------|---------|---------|
| 1 | 코드 구조 개선 | 4시간 | 8.8/10 |
| 2 | 문서화 완성 | 3시간 | 9.0/10 |
| 3 | 에러 처리 강화 | 3시간 | 9.1/10 |
| 4 | 성능 최적화 | 4시간 | 9.2/10 |
| 5 | 테스트 확대 | 5시간 | 9.3/10 |
| 6 | 보안 강화 | 3시간 | 9.4/10 |
| 7 | 디자인 시스템 | 4시간 | 9.5/10 |
| 8 | 접근성 개선 | 2시간 | 9.6/10 |
| 9 | 국제화 준비 | 3시간 | 9.7/10 |
| 10 | 빌드 최적화 | 2시간 | 9.8/10 |

**총 예상 시간:** 33시간  
**최종 목표 점수:** 9.8/10

---

**계획 작성일:** 2026-01-23  
**예상 완료일:** 2026-01-25
