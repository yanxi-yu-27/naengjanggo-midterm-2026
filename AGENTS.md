# GAI3008 기말 앱 작업 규칙

- [교수자 기말 규칙](https://github.com/hongsw/gai3008-final-starter/blob/main/AGENTS.md)과 [v2.3 가이드](https://github.com/hongsw/gai3008-final-starter/blob/main/docs/learn/lectures/W15-final-guide-v2.3.pdf)를 따른다.
- 작게 수정하고 `flutter analyze`, `flutter test`, `flutter build web` 또는 목표 플랫폼 빌드를 확인한 뒤 커밋한다. 진행 사항을 `docs/progress.md`에 한 줄 남긴다.
- 커밋은 본인 이름을 사용하고 마지막 줄에 `AI: 도구 / 받아들임 / 고침 / 버림` 또는 `AI: 사용 안 함`을 적는다. 검토하지 않은 판단이나 시험 결과를 기록하지 않는다. 기존 Git 기록을 고쳐 쓰지 않는다.
- 현재 코드의 Repository 역할은 `lib/api.dart`, ViewModel 역할은 `lib/fridge_store.dart`가 맡는다. 화면에서 HTTP를 직접 호출하지 않는다. json-server와 Provider를 사용한다.
- 네 가지 응답 상태를 유지한다. 새 움직임은 이유를 적고 기기의 동작 줄이기를 존중한다. 다크패턴 예시는 기본 흐름과 분리된 설명 화면 하나만 둔다.
- 코드, 데이터, 커밋 및 캡처에서 비밀값과 개인정보를 제외한다. 사용자 리뷰는 사용자 A/B/C로 적는다. AI가 만든 이미지·문구·답변은 해당 결과물에 표시하고 외부 자료의 출처를 확인한다.
