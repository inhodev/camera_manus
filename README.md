# 레트로 AI 카메라 앱

**레트로 필름 카메라 감성의 멀티 필터 모바일 앱**

한 번의 촬영으로 여러 필터와 비율 조합을 동시에 생성하여 Photo Booth 스타일로 보여주는 혁신적인 카메라 앱입니다.

---

## 주요 기능

### 📸 카메라 촬영
- 실시간 웹캠 뷰파인더
- 그리드 오버레이 (3x3, 황금비율)
- 전면/후면 카메라 전환
- 플래시 제어 (자동/켜짐/꺼짐)
- 타이머 기능 (3초/10초)

### 🎨 31개 레트로 필터
**필름 카메라:** 코닥 골드, 후지 프로비아, 후지 벨비아, 일포드 HP5, 코닥 트라이X

**빈티지 카메라:** 폴라로이드 SX-70, 인스탁스 미니, 홀가, 다이애나, LC-A

**시네마틱:** 블레이드 러너, 웨스 앤더슨, A24, 필름 느와르

**분위기:** 골든 아워, 블루 아워, 로모그래피, 크로스 프로세싱

**감정 기반:** 노스탤지어, 드림 팝, 사이버펑크, 미니멀리즘

### 🎬 9분할 Photo Booth 프리뷰
- 한 번의 촬영으로 9개의 필터/비율 조합 생성
- 신뢰도 점수 표시
- 멀티 선택 및 저장
- 전체화면 보기

### 🤖 AI 큐레이션
- 자동 장면 분석 (인물, 풍경, 음식, 건축 등)
- 조명 상태 인식 (밝음, 어두움, 역광 등)
- 구도 분석
- 최적 필터 추천
- 신뢰도 점수 기반 순위

### 🖼️ 갤러리
- 그리드/리스트 뷰 전환
- 필터별 정렬
- 비율별 정렬
- 날짜별 정렬
- 사진 상세 정보 표시
- 사진 삭제 기능

### ⚙️ 사용자 설정
- 촬영 모드 선택 (스마트 오토, 커스텀, 빠른 모드, 프로 모드)
- 그리드 타입 선택
- 플래시 모드 선택
- 알림 설정
- 자동 업로드 설정
- 이미지 품질 선택

### 💾 클라우드 저장
- S3 기반 이미지 저장
- 자동 백업
- 클라우드 동기화

---

## 기술 스택

### 프론트엔드 (Flutter)
- **언어:** Dart
- **프레임워크:** Flutter 3.24.0
- **상태 관리:** Provider
- **이미지 처리:** image 패키지
- **카메라:** camera 패키지
- **로컬 저장:** shared_preferences
- **HTTP:** http 패키지

### 백엔드 (Node.js)
- **런타임:** Node.js
- **프레임워크:** Express 4
- **API:** tRPC 11
- **데이터베이스:** MySQL/TiDB
- **ORM:** Drizzle
- **인증:** OAuth (Manus)
- **파일 저장:** AWS S3
- **AI:** LLM API (이미지 분석)

### 배포
- **iOS:** TestFlight → App Store
- **Android:** Google Play Console

---

## 설치 및 실행

### 사전 요구사항

```bash
# Flutter SDK 설치 (3.24.0 이상)
# Android SDK 설치 (API 21+)
# Xcode 설치 (iOS 개발)
# Node.js 설치 (백엔드)
```

### 프로젝트 설정

```bash
# 저장소 클론
git clone <repository-url>
cd retro_ai_camera_app

# Flutter 의존성 설치
flutter pub get

# iOS 의존성 설치
cd ios
pod install
cd ..
```

### 환경 변수 설정

**Flutter 앱:**
- `lib/services/api_service.dart`에서 백엔드 URL 설정

### 개발 모드 실행

```bash
# Flutter 앱 실행
flutter run
```

### 릴리스 빌드

**iOS:**
```bash
flutter build ios --release
```

**Android:**
```bash
flutter build appbundle --release
```

---

## 배포 가이드

### iOS 배포
자세한 내용은 [iOS 빌드 설정 가이드](ios_build_guide.md)를 참조하세요.

**주요 단계:**
1. Apple Developer Account 생성
2. Certificate 및 Provisioning Profile 생성
3. Xcode에서 앱 서명 설정
4. TestFlight에서 테스트
5. App Store에 제출

### Android 배포
자세한 내용은 [Android 빌드 설정 가이드](android_build_guide.md)를 참조하세요.

**주요 단계:**
1. Google Play Developer Account 생성
2. 서명 키 생성
3. App Bundle 빌드
4. Google Play Console에 업로드
5. 심사 신청

---

## 프로젝트 구조

```
retro_ai_camera_app/
├── lib/
│   ├── main.dart                    # 앱 진입점
│   ├── models/                      # 데이터 모델
│   ├── providers/                   # 상태 관리
│   ├── screens/                     # UI 화면
│   └── services/                    # 비즈니스 로직
├── android/                         # Android 네이티브 코드
├── ios/                             # iOS 네이티브 코드
├── pubspec.yaml                     # Flutter 의존성
├── ios_build_guide.md              # iOS 배포 가이드
├── android_build_guide.md          # Android 배포 가이드
└── DEPLOYMENT_CHECKLIST.md         # 배포 체크리스트
```

---

## 성능 최적화

### 이미지 캐싱
- 메모리 캐시 (최근 사진)
- 디스크 캐시 (100MB 제한)
- 자동 캐시 정리

### 메모리 관리
- 대용량 이미지 자동 압축
- 불필요한 이미지 메모리 해제
- 배경 작업 최적화

---

## 보안

- OAuth 기반 인증
- HTTPS 통신
- 민감한 데이터 암호화
- 권한 기반 접근 제어

---

## 문제 해결

### 카메라 권한 오류
- iOS: `Info.plist`에서 카메라 권한 확인
- Android: `AndroidManifest.xml`에서 권한 확인
- 앱 설정에서 카메라 권한 활성화

### 필터 처리 오류
- 이미지 크기 확인 (너무 크면 압축)
- 메모리 부족 확인
- 필터 강도 조정

### 업로드 오류
- 인터넷 연결 확인
- S3 자격증명 확인
- 파일 크기 확인 (최대 50MB)

---

## 라이선스

MIT License

---

## 변경 이력

### v1.0.0 (2026-01-23)
- 초기 릴리스
- 31개 필터 포함
- AI 큐레이션 기능
- Photo Booth 프리뷰
- 갤러리 및 설정

---

**마지막 업데이트:** 2026년 1월 23일
