# 기말 검증 캡처

최신 Flutter Web 빌드와 격리된 json-server 테스트 DB에서 수집했다. Android 30초 MP4는 한 줄 추천 추가 전의 ARM64 Profile APK를 Android API 30 에뮬레이터에 설치해 녹화했다. Mac 저장 공간이 부족해 iOS 플랫폼 설치를 마치지 못해 이 대체 방법을 사용했다. 식재료 추가(POST 201), 메모 수정(PATCH 200), 추천 요청(GET 200), 상세 열기를 실제 조작했다. 서버 GET에서 수정된 메모를 확인했다. 마지막 상세 화면의 표시 시간을 늘려 전체 30초를 맞췄다.

| 파일 | 재현 조건 및 확인 |
| --- | --- |
| [01-loading.png](01-loading.png) | GET 응답을 3.3초 지연해 로딩 안내를 확인했다. |
| [02-error.png](02-error.png) | HTTP 503으로 오류 안내와 다시 시도 버튼을 확인했다. |
| [03-empty.png](03-empty.png) | HTTP 200, 빈 배열로 빈 목록 안내를 확인했다. |
| [04-data.png](04-data.png) | HTTP 200, 기본 재료 데이터로 목록을 확인했다. |
| [05-post.png](05-post.png) | HTTP 201 이후 당근이 목록에 나타났다. |
| [06-patch.png](06-patch.png) | HTTP 200 이후 상세를 다시 열어 수정한 메모를 확인했다. |
| [07-dark-pattern.png](07-dark-pattern.png) | 앱 메뉴에서 두 기본값을 비교했다. 위젯 테스트에서 직접 변경할 수 있고 화면을 다시 열면 기본값으로 돌아감을 확인했다. |

쓰기 응답과 GET 재조회 결과는 [http-evidence.json](http-evidence.json)에 있다. Reduce Motion은 `test/final_requirements_test.dart`에서 설정별로 열기·닫기 소요 시간을 검사한다.

가상 스토어와 알리기 계획은 [08-virtual-store.png](08-virtual-store.png)에 있다. 발표 슬라이드 8에서 내보낸 이미지다.

최신 Android Profile APK에서 추천 화면의 ‘오늘의 한 줄 추천’을 열었다. [준비 안내](09-daily-tip-loading.png) 뒤 [AI 사전 생성 표시와 문장](10-daily-tip-result.png)을 확인했고, 닫으면 추천 목록으로 돌아왔다. Flutter 위젯 테스트는 로딩, 결과, 오류, 다시 시도, 빈 상태를 확인한다.

가상 스토어와 앱 캡처에 표시된 레시피 사진은 학생이 ChatGPT로 생성한 이미지다.
