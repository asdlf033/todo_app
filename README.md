# 작업 관리(Todo) 앱

Flutter로 구현한 간단한 작업 관리 웹/앱입니다.

## 프로젝트 개요

사용자는 작업(Task)을 추가하고, 상태를 변경하고, 목록을 필터링해서 볼 수 있는 간단한 앱입니다.

## 사용한 기술 및 버전

- **Flutter**: 3.7.0 이상
- **Dart**: 3.7.0 이상
- **Provider**: 6.1.1 - 상태 관리
- **Firebase**: Authentication, Firestore Database
- **Material Design 3**: 최신 Material Design 컴포넌트 사용

## 프로젝트 실행 방법

### 사전 요구사항

- Flutter SDK가 설치되어 있어야 합니다.
- Android Studio 또는 VS Code가 설치되어 있어야 합니다.

### 실행 단계

1. 프로젝트 클론 또는 다운로드
   ```bash
   git clone <repository-url>
   cd todo_app
   ```

2. 의존성 설치
   ```bash
   flutter pub get
   ```

3. Firebase 설정 (필수)
   
   이 앱은 Firebase를 사용합니다. Firebase 설정이 필요합니다:
   
   **Android:**
   - Firebase Console에서 프로젝트 생성
   - Android 앱 등록 (패키지명: `com.todoapp.todo_app`)
   - `google-services.json` 파일을 `android/app/` 디렉토리에 배치
   
   **iOS (macOS에서만 가능):**
   - Firebase Console에서 iOS 앱 등록 (Bundle ID: `com.todoapp.todoApp`)
   - `GoogleService-Info.plist` 파일을 `ios/Runner/` 디렉토리에 배치
   - `cd ios && pod install` 실행 (CocoaPods 설치 필요)
   
   **공통:**
   - Firebase Console에서 Authentication → 이메일/비밀번호 인증 활성화
   - Firestore Database 생성 및 보안 규칙 설정

4. 앱 실행
   ```bash
   flutter run
   ```

   또는 특정 디바이스에서 실행:
   ```bash
   flutter run -d <device-id>
   ```

5. 웹에서 실행 (선택사항)
   ```bash
   flutter run -d chrome
   ```

## 과제 진행 시 집중한 부분

1. **상태 관리 구조화**
   - Provider를 활용하여 상태 관리를 체계적으로 구성
   - 비즈니스 로직과 UI 로직을 분리하여 유지보수성 향상
   - AuthProvider, TaskProvider, ThemeProvider로 역할 분리

2. **Firebase 통합**
   - Firebase Authentication을 통한 사용자 인증 구현
   - Firestore Database를 활용한 실시간 데이터 동기화
   - 사용자별 작업 데이터 분리 및 보안 규칙 적용

3. **사용자 경험 개선**
   - 직관적인 필터링 및 검색 기능
   - 로딩 상태와 에러 상태를 명확하게 표시
   - 다크 모드 지원

4. **에러 처리**
   - 사용자에게 친화적인 에러 메시지 표시
   - Firebase 초기화 실패 시 graceful fallback 처리

## 시간이 더 있었다면 개선하고 싶었던 부분

1. **작업 편집 기능**
   - 기존 작업의 제목을 수정할 수 있는 기능
   - 스와이프 제스처를 통한 작업 삭제

2. **정렬 기능**
   - 제목 오름차순/내림차순 정렬
   - 생성일 기준 정렬
   - 상태별 정렬

3. **마감일 기능**
   - 작업에 마감일(due date) 필드 추가
   - 마감일 기준 정렬 및 알림 기능

4. **애니메이션**
   - 작업 추가/삭제 시 부드러운 애니메이션 효과
   - 상태 변경 시 시각적 피드백 강화

5. **테스트 코드**
   - Unit 테스트 작성
   - Widget 테스트 작성
   - 통합 테스트 작성

## 예상 소요 시간

- **실제 소요 시간**: 약 2시간 20분
  - 프로젝트 설정 및 구조 설계: 20분
  - 모델 및 Provider 구현: 30분
  - UI 컴포넌트 구현: 40분
  - Firebase 통합 및 인증 구현: 30분
  - 다크 모드 및 UI 개선: 20분