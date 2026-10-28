# 냉장고 털기 — GAI3008 응용모바일프로그래밍 중간 프로젝트

자취생을 위한 AI 냉장고 재료 활용 레시피 추천 앱의 **고충실도 수평 UI 프로토타입**입니다.

**실제 AI 추천 알고리즘은 없습니다.** 로컬 json-server의 GET으로 미리 준비한 재료와 고정된 세 가지 예시 레시피를 읽습니다. 선택한 재료는 표시와 보유/부족 재료 구분에만 사용하며 추천 결과를 생성·정렬·평가하지 않습니다.

## 앱 소개

### 앱 이름

냉장고 털기

### 부제

자취생을 위한 AI 냉장고 재료 활용 레시피 추천 앱 — 고정 예시 데이터로 보여 주는 UI 프로토타입

### 카테고리

음식 및 음료 · 생활 편의

### 대상 사용자 / 사용 상황

- 대상 사용자: 집에 있는 재료로 간단한 한 끼를 준비하려는 자취 대학생과 요리 초보자.
- 기존 가상 Persona: 김하은, 20세, 대학교 2학년 미디어학과, 자취 2년차. 실제 개인정보가 아닌 기획용 인물입니다.
- 사용 상황: 식사 전 냉장고를 확인하고 재료를 선택한 뒤, 레시피를 비교하고 조리 예시를 확인합니다.
- [기존 Persona 및 5단계 User Journey 원본](<docs/naengjanggo_existing_planning_assets/파스텔 핑크 UX 사용자 여정 지도 (1).png>)

### 스크린샷

아래는 프로젝트 내부에 실제 보관된 Flutter 실행 화면입니다. 첫 번째는 본 프로젝트 B의 초기 구현이며, SuperCook의 현행 화면을 뜻하지 않습니다.

| B 초기 구현 | B 재료 구분·사진 적용 후 | C 상세 Bottom Sheet |
|---|---|---|
| ![B 초기 구현](docs/naengjanggo_self_debate_evidence/01_B_before_original_2026-10-25.png) | ![B 수정 후](docs/naengjanggo_self_debate_evidence/02_B_after_original_2026-10-27.png) | ![C 구현 후](docs/naengjanggo_self_debate_evidence/04_C_after_original_2026-10-27.png) |

[원본 스크린샷 설명](docs/naengjanggo_self_debate_evidence/README_截图说明.md)에서 수정 전후의 의미를 구분합니다. B 사진 접목은 별도 시각 개선이며 모든 차이를 재료 구분 논증의 효과로 해석하지 않습니다. A의 별도 실행 스크린샷은 현재 docs에서 확인되지 않았습니다. C 사진은 내부 스크롤 위치에 따라 요리 이름이 화면 밖에 있을 수 있습니다.

### 설명

1. A에서 계란·밥·김치·두부·감자·양파 중 가지고 있는 재료를 다중 선택합니다.
2. B에서 김치볶음밥·계란볶음밥·두부계란국 세 예시를 비교합니다. 있는 재료와 부족한 재료를 글자로 구분하고 부족한 재료는 최대 두 이름과 ‘외 N개’로 요약합니다.
3. C에서 선택한 요리의 큰 사진, 시간, 전체 재료, 보유 여부, 세 단계 정적 조리 예시와 추천 이유를 확인합니다.

설계 목표는 입력과 비교 부담을 줄이는 것입니다. 실제 사용자 실험으로 효율 향상을 입증했다는 의미는 아닙니다.

### 새로운 기능

기획·초기 구현에서 조정한 UI이며 실제 상용 기능 출시 이력은 아닙니다.

| P번호 | 적용 요소 | 구현 내용·근거 |
|---|---|---|
| P06 · P08 · P04 | B-4 레시피 비교 카드 | 있는/부족 재료 구분, 부족 재료 최대 2종＋나머지 개수. 셀프 논증 02에 따른 정보량 조정 |
| P03 · P08 · P10 | C-1~C-7 레시피 상세 | 내부 스크롤, 고정 X/닫기, 드래그·배경 탭 닫기 방지, 정적 예시 고지. 셀프 논증 01에 따른 수정 |
| P01 · P09 | A-4~A-6, B-5~B-7 | Loading / Error / Retry / Empty로 요청 상태와 복구 방법 표시 |

### 평가 및 리뷰

연구 대상은 SuperCook이며 본 UI 프로토타입의 실제 사용자 평가가 아닙니다.

| 자료 | 실제 보관 위치·주의 |
|---|---|
| SuperCook 역사적 App Store 화면·평가 | [원본 8장 및 R01~R06 요약](docs/supercook_review_originals/README_原图与使用说明.md) |
| 기능·평점 화면 | [cover_rating.png](docs/supercook_review_originals/cover_rating.png), [rating_all.png](docs/supercook_review_originals/rating_all.png) |
| 긍정·부정 리뷰 | [reviews_positive_negative.png](docs/supercook_review_originals/reviews_positive_negative.png), [reviews_efficiency_repeat.png](docs/supercook_review_originals/reviews_efficiency_repeat.png) |
| 해석 범위 | 날짜·별점·원문은 역사적 스크린샷 기준으로 확인합니다. R번호 설명은 요약이며 사용자 원문 인용이나 현재도 지속되는 결함의 증거로 바꾸지 않습니다. |

## 작성자 · 제출 정보

| 항목 | 내용 |
|---|---|
| 과목 / 형태 | GAI3008 응용모바일프로그래밍 / 1인 중간 프로젝트 |
| 작성자 | 제출자 이름·이니셜은 최종 제출 시 본인 확인 필요 |
| 비교 연구 대상 | SuperCook — 위 원본 자료 참조 |
| 핵심 가치 | 냉장고 재료를 고르고, 세 예시 요리를 비교하고, 상세를 빠르게 확인하는 흐름 |
| 최종 Demo | [docs/영상/naengjanggo_demo_.mp4](docs/영상/naengjanggo_demo_.mp4) — 압축 MP4, 약 4.20 MiB (4,406,677 bytes) |
| AI 사용 기록 | [AGENTS.md](AGENTS.md), [prompt-log](docs/prompt-log.md), [셀프 논증](docs/셀프논증.md) |
| GitHub / 배포 | 이번 정리에서 저장소 생성·커밋·push·배포하지 않았습니다. |

MP4가 브라우저에서 바로 재생되지 않으면 파일을 내려받아 재생합니다. 원본 dishes_demo_.mov는 로컬에 보존하며 Git 추적에서 제외합니다. 영상 길이·내용 전체의 수동 검토는 이번 README 정리 범위에서 수행하지 않았습니다.

## 실행 방법

Flutter가 설치되어 있고 포함된 Dart SDK가 `^3.10.0`을 만족해야 합니다. Node.js 18 이상을 기준으로 안내합니다. 추가 런타임 패키지는 `cupertino_icons`, `http`이며 서버는 json-server `0.17.4`로 고정되어 있습니다.

### 터미널 1 — 로컬 mock 서버

프로젝트 루트에서:

```bash
cd mock_server
npm ci
npm start
```

기존 start 스크립트는 `db.json`을 감시하며 `0.0.0.0:3000`에서 실행합니다. 앱은 GET만 보내지만 기본 서버 자체는 쓰기 요청도 허용하므로, 처음 실행할 때 서버까지 읽기 전용으로 제한하려면 `npm start -- --read-only`를 사용할 수 있습니다. 이미 동작 중인 서버를 중복 실행할 필요는 없습니다.

```bash
curl http://localhost:3000/items
curl http://localhost:3000/recipes
```

현재 정상 데이터는 `items` 6개, `recipes` 3개입니다. `notes`와 `fetchNotes()`는 이전 템플릿 호환용으로 남아 있으며 현재 B에는 메모 탭이 없습니다.

### 터미널 2 — Flutter

별도 터미널에서 프로젝트 루트로 이동한 뒤:

```bash
flutter pub get
flutter run -d chrome
```

다른 실행 대상으로는 `flutter run`을 사용할 수 있습니다.

| 실행 대상 | 기본 API 주소 | 설정 |
|---|---|---|
| Chrome · 데스크톱 · iOS 시뮬레이터 | `http://localhost:3000` | 기본값 |
| Android 에뮬레이터 | `http://10.0.2.2:3000` | api.dart에서 자동 선택 |
| 같은 Wi-Fi의 실기기 | PC의 LAN 주소 | 아래 API_BASE 지정 |

```bash
flutter run --dart-define=API_BASE=http://192.168.0.10:3000
```

예시 IP는 실제 PC 주소로 바꿉니다. 네트워크 요청은 `lib/api.dart`에 모여 있으며 5초 타임아웃과 오류 처리가 있습니다.

## 화면과 데이터 흐름

```text
A 내 냉장고 ──Navigator.push──▶ B AI 추천 레시피
                                  └─카드 클릭 / showModalBottomSheet──▶ C 레시피 상세
                                  ◀──────────── X / 닫기 ─────────────┘
```

| 화면 | 파일 / 클래스 | 데이터·동작 |
|---|---|---|
| A · 내 냉장고 | lib/screens/a_list_screen.dart / ListScreen | GET /items, ChoiceChip 다중 선택, 선택 개수, 0개면 추천 버튼 비활성화 |
| B · AI 추천 레시피 | lib/screens/b_detail_screen.dart / RecipeRecommendationScreen | GET /recipes, 선택 재료 전달, 고정 예시 3개, 부족 재료 요약, 실제 AI가 아님을 고지 |
| C · 레시피 상세 | lib/screens/c_result_sheet.dart / RecipeDetailSheet | B의 Recipe 재사용, 별도 GET 없음, 로컬 사진·전체 재료·요리별 정적 세 단계, 고정 닫기 버튼 |

- C를 닫아도 B 목록을 교체하지 않으며 B→A로 돌아가도 A의 선택은 유지됩니다. 앱을 종료·재시작한 뒤의 영구 보존 기능은 없습니다.
- C의 드래그·배경 탭 닫기는 비활성화되어 있고 X, 하단 닫기 및 시스템 뒤로가기로 나갈 수 있습니다.
- LayoutBuilder와 너비 제한으로 A 최대 720dp, B 최대 760dp, C 최대 720dp에 맞춥니다. 긴 내용은 스크롤합니다.
- 사진은 `assets/images/`의 세 JPG를 RecipeImage로 표시하며 실패 시 대체 안내를 보여 줍니다.
- 실제 로그인·결제·즐겨찾기 저장·외부 AI 호출·추천 점수 계산·POST/PUT/PATCH/DELETE·복잡한 상태관리 패키지는 구현하지 않았습니다. 화면 내 선택과 재시도는 setState를 사용합니다.

## Loading / Error / Retry / Empty

A와 B는 `FutureBuilder`와 `lib/widgets.dart`의 공용 상태 컴포넌트를 사용합니다.

| 상태 | 실제 동작 | 기존 수동 확인 증거 |
|---|---|---|
| GET 성공 | B에 고정 레시피 표시 | [GET 200](docs/naengjanggo_verified_state_tests/01_GET_200_original_2026-10-27.png) |
| Loading | 로딩 표시와 안내 | [느린 네트워크](docs/naengjanggo_verified_state_tests/02_Loading_3G_original_2026-10-27.png) |
| Error | 연결 실패 등 오류 문구와 버튼 | [Offline 오류](docs/naengjanggo_verified_state_tests/03_Error_offline_original_2026-10-27.png) |
| Retry | 다시 시도 시 GET 재요청 | [복구 후 목록](docs/naengjanggo_verified_state_tests/04_Retry_recovered_original_2026-10-27.png) |
| Empty | 정상 응답이 빈 배열일 때 빈 상태 문구 | [Empty + HTTP 200](docs/naengjanggo_verified_state_tests/05_Empty_200_original_2026-10-27.png) |

[증거 설명](docs/naengjanggo_verified_state_tests/README_真实测试对应说明.md)은 실제 화면 확인과 정량 사용자 실험을 구분합니다. 현재 db.json은 Empty 촬영용 빈 배열이 아니라 원래 세 요리로 복구된 상태입니다.

발표용 상태 스위치:

```bash
flutter run -d chrome --dart-define=DEMO_STATE=loading
flutter run -d chrome --dart-define=DEMO_STATE=error
flutter run -d chrome --dart-define=DEMO_STATE=empty
```

- loading/slow: 3초 기다린 뒤 실제 GET을 합니다. 서버가 필요합니다.
- error: 항상 실패를 반환합니다. 이 모드에서 재시도해도 계속 실패하며, 성공 복구를 보이려면 정상 모드의 실제 네트워크 테스트를 사용합니다.
- empty: 요청하는 모든 목록에 빈 배열을 반환하므로 A도 빈 상태입니다. B만의 빈 상태 증거는 기존 `recipes=[]` 수동 테스트 스크린샷을 참조합니다.
- 화면에 이미 받은 데이터는 db.json 변경만으로 자동 갱신되지 않습니다. B 재진입 또는 오류 화면의 재시도가 필요합니다. 이 안내를 위해 정상 데이터를 다시 비우지는 않았습니다.

## 기획·논증·증거 자료

실제 프로젝트 안에 있는 파일만 연결합니다.

| 자료 | 파일·상태 |
|---|---|
| Persona / 5단계 Journey | [원본 이미지](<docs/naengjanggo_existing_planning_assets/파스텔 핑크 UX 사용자 여정 지도 (1).png>), [버전 설명](docs/naengjanggo_existing_planning_assets/README_版本说明.md). Persona와 Journey가 한 이미지에 포함됨 |
| Journey 단계 | 냉장고 확인 → 재료 선택 → AI 추천 요청 → 추천 결과 확인 → 레시피 확인. 기획 이미지의 실제 AI 표현은 설계 시나리오이며 구현은 고정 예시 |
| Wireframe | [ABC](docs/naengjanggo_existing_planning_assets/naengjanggo_wireframe_ABC_V2.png), [A](docs/naengjanggo_existing_planning_assets/naengjanggo_wireframe_A_V2.png), [B](docs/naengjanggo_existing_planning_assets/naengjanggo_wireframe_B_V2.png), [C](docs/naengjanggo_existing_planning_assets/naengjanggo_wireframe_C_V2.png). 역사적 기획안으로 최종 실행 화면과 차이가 있음 |
| 디자인 가이드 | [디자인가이드.md](docs/디자인가이드.md). 실제 요소 번호 A-1~A-6 / B-1~B-7 / C-1~C-7, 배색·전환·상태 설명 |
| SuperCook 연구 | [원본 및 리뷰 요약](docs/supercook_review_originals/README_原图与使用说明.md) |
| 논증 01 / 02 | [셀프논증.md](docs/셀프논증.md). C Bottom Sheet / B 재료 구분의 수정 판단 |
| 학생 원문 / 번역 / AI 요약 | [prompt-log.md](docs/prompt-log.md). 학생이 제공한 중국어 원문과 한국어 번역, 기존 AI 반론 요약을 구분함 |
| Before / After | [스크린샷 및 설명](docs/naengjanggo_self_debate_evidence/README_截图说明.md). B 전후, C 미연결 안내와 구현 후, 다른 요리 상세 포함 |
| GET 및 상태 확인 | [실제 테스트 스크린샷 설명](docs/naengjanggo_verified_state_tests/README_真实测试对应说明.md) |
| 원칙 카드 / 자가평가 | [원칙카드.md](docs/원칙카드.md), [자가평가.md](docs/자가평가.md). 파일은 있으나 템플릿·예시·미기입 부분이 남아 있음 |

정확한 원대화 날짜와 원래 AI逐字 답변은 prompt-log에 ‘추후 원본 대조 필요’로 남아 있습니다. 프로젝트 내 Fishbone/5 Whys 완성본은 확인되지 않았습니다. 별도 채팅에서 만들었는지와 저장소에 귀속됐는지는 구분합니다. 실제 사용자 실험으로 비교 속도나 만족도 향상을 입증하지 않았습니다.

## 코드 구조

```text
lib/
  main.dart                  앱 시작 / MaterialApp
  api.dart                   로컬 GET, API_BASE, DEMO_STATE
  models.dart                Item / Note / Recipe, 로컬 사진 매핑
  widgets.dart               LoadingView / ErrorView / EmptyView / RecipeImage
  screens/
    a_list_screen.dart       A 재료 선택
    b_detail_screen.dart     B 예시 레시피 비교
    c_result_sheet.dart      C 상세 Bottom Sheet, 정적 조리 단계
mock_server/
  db.json                    items 6개, recipes 3개, 호환용 notes
  package.json               json-server 0.17.4
assets/images/               세 요리 JPG
test/                        위젯·이미지·상태·내비게이션 테스트
```

## 자동 검사 결과

2026-10-29 실제 실행 결과:

```text
flutter analyze  → No issues found!
flutter test     → 14 tests passed
```

검증 범위: A/B의 상태·재시도, 다중 선택, A→B→C→B→A 선택 유지, B 식재료 분류·요약, 이미지 디코딩·실패 대체, 세 요리별 상세, X/하단 닫기, B 스크롤 유지, 320dp/1024dp와 큰 글자 레이아웃. 자동 테스트는 주입한 mock loader와 로컬 JSON을 사용하며 실행 중인 json-server에 대한 통합 테스트나 사용자 연구를 대신하지 않습니다. 이번에 새 clone을 만들어 실행하는 검증은 하지 않았습니다.

## GitHub 업로드 전 확인

로컬 main의 최초 커밋을 준비했으며, 업로드 용량을 줄이기 위해 원본 MOV 대신 압축 MP4를 포함하도록 수정합니다. 아래 목록은 제출 파일 구성 설명이며 업로드 완료를 뜻하지 않습니다.

- 최종 Demo는 `docs/영상/naengjanggo_demo_.mp4`입니다. 원본 `docs/영상/dishes_demo_.mov`는 디스크에 보존하고 해당 파일만 .gitignore로 제외합니다. 새 MP4와 docs 자료는 제외하지 않습니다.
- `mock_server/db.before-empty-test.json`과 `midterm_ppt_source_bundle.zip`은 앞선 준비 단계에서 프로젝트 외부에 보관했고 .gitignore에 제외 규칙을 추가했습니다.
- `.dart_tool/`, `build/`, `mock_server/node_modules/`, `.DS_Store`는 현재 ignore 규칙에 포함됩니다. Git이 이미 추적 중인 파일은 ignore만으로 제외되지 않으므로 원본 MOV는 git rm --cached로 추적에서만 제거합니다.
- 소스 제출에는 README, AGENTS/CLAUDE, pubspec.yaml/lock, analysis_options.yaml, lib, assets, test, docs(최종 Demo 포함), mock_server의 JSON·package.json/lock·설정을 포함합니다. 실행 대상 플랫폼의 소스·설정도 보존하되 플랫폼 내부 빌드 캐시를 함께 올리지 않습니다.
- main.dart의 앱 메타 제목·전환 주석과 mock_server/README.md에는 초기 템플릿 표현이 남아 있습니다. 현재 화면 흐름은 위 A→B→C 설명이며 이번에는 코드나 다른 문서를 수정하지 않았습니다.
- 원칙 카드·자가평가의 미기입 항목, 대화 원문 증거, Fishbone/5 Whys 자료 귀속 여부와 제출자 표기는 최종 확인이 필요합니다.
