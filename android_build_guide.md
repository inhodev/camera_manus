# Android 빌드 설정 가이드

## 사전 요구사항

1. **Android SDK** 설치 (API Level 21 이상)
2. **Android Studio** 설치
3. **Google Play Developer Account**
4. **Java Development Kit (JDK)** 11 이상

## 빌드 단계

### 1. Android 프로젝트 준비

```bash
cd retro_ai_camera_app
flutter pub get
flutter doctor -v  # 환경 확인
```

### 2. build.gradle 설정

`android/app/build.gradle` 수정:

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.example.retro_ai_camera_app"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 3. 앱 서명 설정

**서명 키 생성:**

```bash
keytool -genkey -v -keystore ~/retro_ai_camera_app.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias retro-ai-camera-app
```

**build.gradle에 서명 설정 추가:**

```gradle
signingConfigs {
    release {
        keyAlias 'retro-ai-camera-app'
        keyPassword 'your_key_password'
        storeFile file('/path/to/retro_ai_camera_app.jks')
        storePassword 'your_store_password'
    }
}
```

### 4. AndroidManifest.xml 설정

`android/app/src/main/AndroidManifest.xml` 확인:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.INTERNET" />
```

### 5. 앱 아이콘 설정

**아이콘 생성:**
```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

또는 수동으로:
- `android/app/src/main/res/mipmap-*/ic_launcher.png` 에 아이콘 추가
- 크기: 192x192px (mdpi), 288x288px (hdpi), 432x432px (xhdpi) 등

### 6. 빌드 및 테스트

**개발 빌드:**
```bash
flutter run -v
```

**릴리스 APK 생성:**
```bash
flutter build apk --release
```

**릴리스 App Bundle 생성 (Google Play 권장):**
```bash
flutter build appbundle --release
```

### 7. Google Play Console 배포

#### 7.1 앱 생성

1. Google Play Console 접속
2. 새 앱 만들기
3. 앱 이름: "레트로 AI 카메라"
4. 기본 저장소 언어: 한국어

#### 7.2 앱 정보 작성

1. **앱 정보**
   - 앱 설명
   - 스크린샷 (최소 2개)
   - 앱 아이콘
   - 기능 그래픽

2. **콘텐츠 등급**
   - 설문지 작성

3. **대상 고객**
   - 최소 API 레벨: 21
   - 최대 API 레벨: 34

#### 7.3 빌드 업로드

1. **내 앱** > **출시** > **프로덕션**
2. **새 출시 만들기**
3. App Bundle 업로드
4. 출시 정보 작성
5. **검토 및 출시**

### 8. 심사 및 배포

- 심사 기간: 1-3시간 (보통)
- 심사 거부 시 피드백 확인 후 수정
- 승인 후 자동 배포

## 주의사항

- minSdkVersion 21 이상 권장
- 카메라 권한 필수
- 저장소 권한 필수
- 인터넷 권한 필수
- 서명 키 안전하게 보관
- 버전 코드는 매번 증가시켜야 함

## 문제 해결

### 빌드 오류
```bash
flutter clean
flutter pub get
flutter build apk --release -v
```

### 서명 오류
```bash
keytool -list -v -keystore ~/retro_ai_camera_app.jks
```

### 권한 오류
- AndroidManifest.xml 확인
- targetSdkVersion 확인
- Runtime 권한 요청 코드 확인

### 심사 거부
- 개인정보 보호정책 추가
- 이용약관 추가
- 앱 설명 명확하게 작성
- 스크린샷 정확하게 표시

## 배포 후 관리

### 업데이트 배포
1. 버전 코드 증가
2. 버전 이름 변경
3. App Bundle 생성
4. Google Play Console에 업로드

### 모니터링
- Google Play Console의 통계 확인
- 사용자 리뷰 확인
- 크래시 리포트 확인

## 참고 자료

- [Flutter 공식 문서 - Android 배포](https://flutter.dev/docs/deployment/android)
- [Google Play Console 도움말](https://support.google.com/googleplay/android-developer)
- [Android 개발자 가이드](https://developer.android.com/docs)
