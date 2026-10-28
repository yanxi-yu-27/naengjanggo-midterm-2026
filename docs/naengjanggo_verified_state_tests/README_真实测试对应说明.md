# 냉장고 털기 — 실제 상태 검증 증거 / 真实状态测试截图

These are copies of screenshots already provided in the ChatGPT project conversation. No screenshot has been re-rendered, relabeled internally, or reconstructed. File basenames are organization labels, and original date/time is retained in this manifest. Crop only duplicate copies when designing PPT slides; always retain the originals.

| 정리 파일 / 归档文件 | 原始截图文件名 | 实际可见证据 / 확인 내용 |
|---|---|---|
| `01_GET_200_original_2026-10-27.png` | `截屏2026-10-27 05.43.42.png` | GET /recipes: HTTP 200 / Network fetch request (single test screenshot) |
| `02_Loading_3G_original_2026-10-27.png` | `截屏2026-10-27 05.53.17.png` | Loading spinner on recipe page under simulated slow-network conditions |
| `03_Error_offline_original_2026-10-27.png` | `截屏2026-10-27 05.49.53.png` | Offline failure: error message and retry button |
| `04_Retry_recovered_original_2026-10-27.png` | `截屏2026-10-27 05.51.15.png` | After connectivity restoration / reattempt: recipe cards and GET 200 |
| `05_Empty_200_original_2026-10-27.png` | `截屏2026-10-27 06.05.53.png` | Empty state when temporarily setting recipes=[]: empty message, GET 200 |

## 재현·보고 주의 / 说明注意事项
- `GET`: Network panel confirms `GET /recipes` with HTTP 200. This is a local json-server endpoint, not an external AI API.
- `Loading`: visually confirms loading status. The precise duration and throttling parameters are not measured by this screenshot alone.
- `Error`: visually confirms network failure and a retry UI under Offline mode. This is not an application crash.
- `Retry`: shows restored recipe list with successful HTTP 200; used alongside the prior error screenshot to describe the user-observed recovery test.
- `Empty`: visually confirms empty-state copy and HTTP 200 after `recipes` was temporarily set to an empty list. The user later restored the original three recipes; the screenshot is not the final production state.
- The record is an actual manual inspection of a UI prototype. It is **not** a controlled user study, and no quantified improvement has been established.

## PPT 제안 / PPT放置建议
- 본문 UI 구현/상태 관리: combine GET, Loading, Error, Empty in a small grid; mention Retry in text.
- 부록 B1: include original full screenshots, preferably one per page or a legible grid with original filename.
- No need to repeat the tests solely to make screenshots more decorative. Preserve evidence authenticity.
