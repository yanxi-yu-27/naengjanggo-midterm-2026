# 냉장고 털기 v2

## 1. 앱 소개

냉장고 털기는 저녁 준비를 시작한 자취생이 남은 재료를 기록하고 요리를 고르는 Flutter 앱입니다. 휴대폰에서 재료 이름과 메모를 등록하고, 보유한 재료를 선택하면 예시 레시피를 일치율 순으로 볼 수 있습니다. 목록은 보유 재료와 부족한 재료를 나누어 보여 주고, 상세에는 사진과 조리 순서가 있습니다. 중간 과제의 GET 중심 프로토타입에 실제 추가·수정·삭제와 화면 상태 공유를 연결했습니다.

![기말 앱의 기본 데이터 화면](docs/evidence/04-data.png)

## 2. 문제와 목적

**문제** — 혼자 저녁을 준비하는 대학생이 냉장고 앞에서 남은 재료로 어떤 요리를 만들지 결정하기 어렵다.

중간 과제의 [가상 사용자 여정 원본](<docs/naengjanggo_existing_planning_assets/파스텔 핑크 UX 사용자 여정 지도 (1).png>)에서 재료 확인과 하나씩 입력하는 단계가 낮게 평가됐다. 휴대폰 앱으로 만든 이유는 자취생이 냉장고를 여는 순간 손에 있는 기기로 남은 재료를 기록하고, 그 자리에서 오늘 만들 수 있는 메뉴를 확인할 수 있기 때문이다. 성공 기준은 재료를 추가·수정한 뒤 다시 열어도 같은 값이 보이고, 두세 가지 재료를 선택했을 때 보유·부족 재료를 보고 메뉴를 결정할 수 있는 것이다. 가상 여정은 문제 정의 근거이며 기말 사용성 평가 결과와 구분한다.

## 3. 사용 기술

| 기술 | 사용 위치와 역할 |
| --- | --- |
| Future, async/await | `lib/api.dart`의 HTTP 요청과 `IngredientForm`의 저장 대기 |
| StatelessWidget, StatefulWidget | `RecipeCard`는 전달받은 값으로 그린다. `IngredientForm`은 입력과 진행 상태를 보유한다. |
| Form, TextFormField, validator | `ingredient_screens.dart`에서 공백 이름을 차단하고 요청 중 버튼을 잠근다. |
| FutureBuilder | `a_list_screen.dart`, `b_detail_screen.dart`에서 로딩·오류/재시도·빈 목록·데이터를 표시한다. |
| Provider, ChangeNotifier | 목록과 재료 상세가 같은 `FridgeStore`의 서버 성공 결과를 반영한다. |
| HTTP, json-server 0.17.4 | `api.dart`에서 GET/POST/PATCH/DELETE, `mock_server/db.json`에 저장한다. |

## 4. 설계와 구현

```mermaid
flowchart LR
  A["냉장고 목록 / 식재료 상세 / 입력 폼"]
  B["FridgeStore · ChangeNotifier"]
  C["api.dart · HTTP"]
  D["json-server · db.json"]
  A -->|"목록 읽기"| C
  A -->|"검증 후 추가·수정·삭제"| B
  B -->|"POST·PATCH·DELETE"| C
  C <-->|"요청과 JSON 응답"| D
  B -->|"서버 확인 후 공유 상태 갱신"| A
```

서버에서 받은 JSON을 `Item` 또는 `Recipe`로 정리하고 화면에 표시한다. 선택한 재료를 기준으로 레시피 일치율을 계산한다. 수정은 폼 검증 후 API에 보내고, 성공한 결과만 공유 상태에 반영한다. 새 항목은 POST, 기존 항목은 PATCH를 사용한다.

```mermaid
sequenceDiagram
  participant Form as 재료 입력 폼
  participant Store as FridgeStore
  participant API as api.dart
  participant DB as json-server
  Form->>Form: 이름 검증 및 저장 중 버튼 잠금
  Form->>Store: 저장 요청
  Store->>API: 새 재료 또는 편집
  API->>DB: POST /items 또는 PATCH /items/{id}
  DB-->>API: 201 또는 200과 저장된 JSON
  API-->>Store: Item으로 변환
  Store-->>Form: 성공, 목록과 상세에 공유 상태 알림
```

| 화면 | 할 수 있는 일 |
| --- | --- |
| 내 냉장고 | 식재료 선택, 추가·상세·추천 진입 |
| 재료 상세 | 이름·메모 확인, 편집·삭제 |
| 추가·수정 폼 | 입력 검증, 서버 저장 |
| 추천 목록 | 일치한 식재료 비율로 정렬, 보유·부족 확인, 오늘의 한 줄 추천 |
| 레시피 상세 | 조리 예시와 부족 재료 확인 |

레시피 상세가 선택한 목록 위로 올라오는 동작은 어떤 카드가 상세로 이어졌는지 맥락을 잇기 위한 것이다. 일반 설정에서는 300ms로 열리고 220ms로 닫힌다. 기기의 **동작 줄이기**가 켜지면 양방향 전환이 0ms다.

## 5. 검증과 고찰

- Android ARM64 Profile APK로 다섯 화면, 추가(201), 수정(200), 추천을 검증했다. Mac 저장 공간으로 iOS 플랫폼 지원을 설치할 수 없어 [사유와 녹화 정보](docs/evidence/README.md)를 함께 기록했다. 30초 영상은 한 줄 추천을 추가하기 전 Android 빌드에서 추가, 수정, 추천, 레시피 상세 전환을 연속 촬영한 것이다.
- 현재 빌드에서 [로딩](docs/evidence/01-loading.png), [오류/재시도](docs/evidence/02-error.png), [빈 상태](docs/evidence/03-empty.png), [데이터](docs/evidence/04-data.png)를 확인했다. [POST 후 목록](docs/evidence/05-post.png), [PATCH 후 상세](docs/evidence/06-patch.png), [서버 응답과 재조회](docs/evidence/http-evidence.json)를 함께 제공한다.
- 메뉴에서만 열리는 [다크패턴 예시 비교](docs/evidence/07-dark-pattern.png)는 사전 체크와 비어 있는 기본값을 비교하고, 체크 상태를 화면 안에서 직접 바꿔 볼 수 있다. 화면을 나가면 실습값을 저장하지 않는다. 실제 알림 설정, 개인정보 수집 또는 결제에는 연결되지 않는다.
- Reduce Motion의 일반/감소 모드 전환 시간과 기본 흐름에서 비교 화면이 표시되지 않는 동작은 위젯 테스트로 검증했다.
- 익명 사용자 두 명이 앱을 사용했다. 사용자 A는 사용이 순조로웠고 추가 개선 요청이 없어 기존 흐름을 유지했다. 사용자 B는 초기 버전에서 삭제 버튼을 찾지 못했다. 식재료 상세에 버튼을 추가한 뒤 B가 다시 사용했고 문제가 없다고 답했다. [익명 사용자 리뷰 및 반영 기록](docs/user-review.md)
- 조리 순서는 미리 작성한 예시이며 레시피 정렬은 식재료 일치율 계산이다. 추천 화면의 ‘오늘의 한 줄 추천’은 기기 날짜로 고른 사전 생성 AI 문구다. 약 5초 준비 화면을 거쳐 번들 문구를 표시하며 사용자 데이터 전송과 AI 서버 호출 없이 동작한다.

## 6. 실행 방법

Flutter 3.44 이상 및 Node.js 18 이상. 실제 조합은 Flutter 3.47.5 및 json-server 0.17.4로 확인했다.

```sh
cd mock_server
npm ci
npm start
```

다른 터미널에서 프로젝트 루트로 이동한다.

```sh
flutter pub get
flutter run -d chrome
flutter analyze
flutter test
flutter build web
```

| 실행 위치 | API 주소 |
| --- | --- |
| Chrome / macOS / iOS 시뮬레이터 | `http://localhost:3000` |
| Android 에뮬레이터 | `http://10.0.2.2:3000` |
| 동일 Wi‑Fi 실기기 | `flutter run --dart-define=API_BASE=http://<Mac의 LAN 주소>:3000` |

로딩/오류/빈 UI를 재현하려면 실행 명령에 `--dart-define=DEMO_STATE=loading`, `error`, `empty` 중 하나를 지정한다. 제출 스크린샷은 이 판정 스위치 대신 독립 json-server의 응답을 사용했다.

## 7. 참고 자료와 AI 사용 기록

- [교수자 기말 가이드 v2.3](https://github.com/hongsw/gai3008-final-starter/blob/main/docs/learn/lectures/W15-final-guide-v2.3.pdf), [제출 체크리스트](https://github.com/hongsw/gai3008-final-starter/blob/main/docs/guide/submission-checklist.md), [16주 출시·홍보 자료](https://github.com/hongsw/gai3008-final-starter/blob/main/docs/learn/lectures/W16-launch-aso-deeplink.md)
- [Flutter](https://docs.flutter.dev/), [Provider](https://pub.dev/packages/provider), [json-server 0.17.4](https://github.com/typicode/json-server/tree/v0.17.4)
- Codex 사용 범위와 판단 근거는 [AI 협업 기록](docs/ai-collaboration.md)에 있다. 학생이 직접 확인한 판단과 추가 확인 사항을 구분한다.
- 김치볶음밥, 계란볶음밥, 두부계란국 이미지는 학생이 ChatGPT로 생성했다. 앱의 레시피 상세에 생성 출처를 표시했다. [OpenAI 이용약관](https://openai.com/policies/terms-of-use/) 참조. 중간 버전의 설명은 Git의 기준 커밋 `5876a37`에서 확인할 수 있다.
- [기말 요구사항과 증거](docs/final-compliance.md) · [11–15주 포트폴리오 기록지](docs/portfolio-11-15.md)
