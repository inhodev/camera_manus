# Flutter 모바일 앱 - 프로젝트 TODO

## Phase 1: 기본 구조 및 설정
- [x] Flutter 프로젝트 초기화
- [x] 필요한 패키지 설치 (camera, image, http, provider 등)
- [x] 상태 관리 (AuthProvider, CameraProvider)
- [x] 모델 클래스 (FilterModel, PhotoModel)
- [x] API 서비스 구현
- [x] 기본 화면 구현 (Home, Camera, Gallery, Settings)
## Phase 2: 실제 카메라 기능
- [x] 카메라 권한 요청 (iOS/Android)
- [x] 카메라 스트리밋 표시 (CameraPreview)
- [x] 사진 초영 기능
- [x] 초영된 이미지를 메모리에 저장
- [x] 이미지 데이터를 Base64로 인코등

## Phase 3: 이미지 필터 처리
- [x] 필터 적용 로직 구현 (image 패키지 사용)
- [x] 코닥 골드, 후지 프로비아 등 필터 효과 구현
- [x] 비네팅, 그레인 효과 추가
- [x] 색온도 조정 기능
- [x] 필터 미리보기 기능

## Phase 4: 9분할 Photo Booth 프리뷰
- [x] 9개의 필터/비율 조합 생성
- [x] 그리드 레이아웃 UI
- [x] 각 셋 탐하여 전체화면 보기
- [x] 멘니 선택 기능
- [x] 애니메이션 효과

## Phase 5: S3 파일 업로드
- [x] AWS S3 설정 (백엔드 API 연결)
- [x] 이미지 업로드 로직
- [ ] 업로드 진행률 표시
- [x] 업로드 완료 후 URL 저장

## Phase 6: AI 큐레이션 통합
- [x] 백엔드 AI 추천 API 호출
- [x] 장면 분석 결과 표시
- [x] 추천 필터 강조 표시
- [x] 신뢰도 점수 표시

## Phase 7: 갤러리 고급 기능
- [x] 사진 목록 로드
- [x] 필터/비율별 정렬
- [x] 사진 삭제 기능
- [ ] 사진 공유 기능
- [ ] 사진 다운로드 기능

## Phase 8: 사용자 프로필 및 설정
- [x] 사용자 정보 표시
- [x] 선호 필터 저장
- [x] 초영 설정 저장
- [x] 쓰래시 관리 기능

## Phase 9: 성능 최적화
- [x] 이미지 캠싱
- [x] 메모리 관리
- [ ] 배터리 최적화
- [ ] 네트워크 최적화

## Phase 10: iOS/Android 빠드 및 배포
- [ ] iOS 빠드 설정 (단계별 진행 중)
- [ ] Android 빠드 설정 (단계별 진행 중)
- [ ] 앱 서명 설정
- [ ] TestFlight/Google Play 배포 준비
