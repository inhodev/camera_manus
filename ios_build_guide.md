# iOS 빌드 설정 가이드

## 사전 요구사항

1. **macOS 환경** (iOS 빌드는 macOS에서만 가능)
2. **Xcode** 설치
3. **Apple Developer Account**
4. **CocoaPods** 설치

## 빌드 단계

### 1. iOS 프로젝트 준비

```bash
cd retro_ai_camera_app
flutter pub get
cd ios
pod install
cd ..
```

### 2. Xcode 프로젝트 설정

```bash
open ios/Runner.xcworkspace
```

**Xcode에서 설정할 항목:**

1. **General 탭**
   - Bundle Identifier: `com.example.retro-ai-camera-app`
   - Team: Apple Developer Team 선택
   - Signing Certificate: Automatic 또는 Manual 선택

2. **Build Settings**
   - iOS Deployment Target: 12.0 이상
   - Supported Platforms: iOS
   - Code Signing Identity: iPhone Developer

3. **Capabilities**
   - Camera: 활성화
   - Photo Library: 활성화

### 3. Info.plist 설정

`ios/Runner/Info.plist`에 다음 권한을 추가:

```xml
<key>NSCameraUsageDescription</key>
<string>카메라로 사진을 촬영하기 위해 카메라 접근 권한이 필요합니다.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>촬영한 사진을 저장하기 위해 사진 라이브러리 접근 권한이 필요합니다.</string>
<key>NSPhotoLibraryAddOnlyUsageDescription</key>
<string>촬영한 사진을 저장하기 위해 사진 라이브러리 접근 권한이 필요합니다.</string>
```

### 4. 앱 아이콘 및 스플래시 설정

**앱 아이콘:**
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` 에 아이콘 이미지 추가
- 크기: 1024x1024px (최소)

**스플래시 화면:**
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/` 에 이미지 추가

### 5. 빌드 및 실행

**개발 빌드:**
```bash
flutter run -v
```

**릴리스 빌드:**
```bash
flutter build ios --release
```

**IPA 파일 생성:**
```bash
flutter build ios --release
cd build/ios/iphoneos
xcodebuild -exportArchive -archivePath Runner.xcarchive -exportOptionsPlist ExportOptions.plist -exportPath .
```

### 6. TestFlight 배포

1. **Archive 생성:**
   ```bash
   flutter build ios --release
   ```

2. **Xcode에서 Archive:**
   - Xcode 열기: `open ios/Runner.xcworkspace`
   - Product > Archive 선택
   - Distribute App 클릭

3. **TestFlight에 업로드:**
   - App Store Connect 접속
   - TestFlight 탭에서 빌드 추가
   - 테스터 초대

### 7. App Store 배포

1. **App Store Connect에서 앱 생성**
2. **빌드 업로드**
3. **앱 정보 작성**
4. **심사 신청**

## 주의사항

- iOS 12.0 이상 지원
- 카메라 권한 필수
- 사진 라이브러리 권한 필수
- 앱 서명 인증서 필요
- TestFlight 배포 시 심사 필요 (1-3일)

## 문제 해결

### Pod 관련 오류
```bash
cd ios
rm -rf Pods
rm Podfile.lock
pod install
```

### 서명 오류
- Xcode > Preferences > Accounts에서 Apple ID 확인
- Team 설정 확인
- Signing Certificate 갱신

### 빌드 오류
```bash
flutter clean
flutter pub get
flutter build ios --release -v
```
