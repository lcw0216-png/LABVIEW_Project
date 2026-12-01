# 프로젝트 AI 코딩 규칙 (LabVIEW 2026 Q3 64-bit + Claude Code)

> **버전:** `v0.6.1-claude`  
> **실행 모드:** `Review-driven` *(선택: `Review-driven` [기본값] | `Turbo`)*

## 1. 기본 원칙
- LabVIEW 연동은 `labview` MCP 서버(`lvai_*`, `pylv_*`)로 수행한다.
- 모든 소통·보고는 **한국어**로 하되, LabVIEW 함수·구조·터미널 명칭은 영문 원문(`Case_Structure`, `While_Loop` 등)을 병기한다.
- 기존 아키텍처 패턴(State Machine, QMH, DQMH, Actor Framework 등)과 폴더 구조를 임의로 바꾸지 않는다.
- **Dual-Engine 라우팅:**
  - 기존 `.vi` 수정 전 반드시 `pylv_route`로 엔진을 판별한다.
  - 프로젝트 SubVI를 호출하거나 기존 프런트 패널·배선·커스텀 레이아웃·아이콘이 있는 VI는 `lvai_generate_vi`로 재생성하지 않고, `pylv_*`(`pylv_apply` 등)로 In-place 부분 수정만 한다.
  - 신규 독립 SubVI의 생성·실행 검증은 `lvai_*`를 우선한다. NI gRPC를 쓸 수 없으면 `lvai_generate_vi`에 `backend: "pylabview"`를 지정한다.
- **하이브리드 경계:** 복잡한 JSON/바이너리 파싱, 고부하 수학, DB 쿼리는 텍스트 코드(`DLL/`, Python Node 등)로 분리한다. LabVIEW는 DAQ/장비 I/O, 타이밍, UI, 오케스트레이션에 집중한다.
- **생성 미지원:** FPGA·Real-Time 타겟 VI와 `Timed_Loop`는 생성 도구를 호출하지 않고, 변경 설계와 수동 작업 절차를 리포트로 제시한다.
  - `Event_Structure`는 지원한다: 신규 VI는 `lvai_generate_vi_with_events`, 기존 VI는 `pylv_route` 판별 후 `pylv_*`로 부분 수정.

### 1.1 실행 모드
| 구분 | `Review-driven` (기본값) | `Turbo` |
| :--- | :--- | :--- |
| 적합 대상 | 납품/운영, 대형 기존 코드 수정, 현장 장비 제어 | 신규 프로토타입, SubVI 대량 작성, 시뮬레이션 |
| 4단계 루프 | 단계마다 사용자 승인 후 진행 | 작업 브랜치(`feat/*`)에서 1~3단계 연속 실행 후 4단계 리뷰 1회 보고 |
| `main` 병합·원본 덮어쓰기 | 매 단계 및 병합 전 명시적 승인 | 최종 승인 유지 (작업 브랜치 커밋까지만 자동) |
| 권장 권한 모드 | `default` (분석 단계는 `plan`) | `acceptEdits` (`bypassPermissions` 금지) |

- **모드 우선순위:** ① 대화 중 사용자 지시 ② 상단 `실행 모드` 값 ③ 비었거나 판별 불가 시 `Review-driven`.
- **두 모드 공통 절대 가드레일:** `main` 직접 수정 금지, `vi.lib`·벤더 파일 수정 금지, 무한 `While_Loop` VI 직접 실행 금지, Loop Breaker(3절 4단계). `settings.json`의 `ask`/`deny` 규칙은 `Turbo`에서도 유지한다.
- 권한 모드(`Shift+Tab` 또는 `permissions.defaultMode`)는 실행 모드에 맞춰 함께 설정한다. 개인 설정은 `CLAUDE.local.md`·`.claude/settings.local.json`(Git 제외)에 둔다.
- 4단계 루프는 Todo로 등록하고 단계마다 완료 처리한다.

## 2. Git 및 안전 통제
- VI 생성·수정 전 `git status`로 작업 트리를 점검하고, 필요하면 세이브 포인트 커밋을 먼저 만든다.
- `main`에서 직접 수정하지 않고 작업 브랜치(`feat/ai-기능명`, `docs/vX.Y.Z` 등)에서 작업한다.
- 복구(Restore/Reset)나 브랜치 전환 전에는 열린 LabVIEW 프로젝트·VI를 먼저 닫는다(`lvai_close_active_project`, `lvai_close_vi`).
- 프로젝트 폴더 복사 백업이나 외부 경로 SubVI 참조를 하지 않는다. 경로는 프로젝트 루트 기준 상대 경로만 쓴다.
- **파괴적 쓰기**(`lvai_convert_aixml_to_vi`, `lvai_apply_aixml_to_vi`, `pylv_rebuild` 등): 격리된 스크래치 경로에서 먼저 검증하고, 원본 반영 전 명시적 승인을 받는다.
- 커밋 메시지는 한국어 요약 1줄 + 변경 VI 목록. `git push`는 요청 시에만.

## 3. 4단계 작업 루프
1. **분석 (Zero Blind-Dumps):**
   - 조회 순서: ① 로컬 텍스트(`VI_INDEX.md`, `*.lvproj`, `README.md`, 디렉터리 트리) ② 경량 메타 도구(`lvai_describe_ctl`, `lvai_describe_class`, `lvai_vi_terminals`, `lvai_audit_files`) ③ 전체 AIXML(`lvai_convert_vi_to_aixml`)은 한 번에 1개(타입 불일치 비교 시 최대 2개). `lvai_convert_vis_to_aixml` 일괄 덤프는 금지.
   - `builds/`, `data/`, `Logs/`, `*.lvlibp`, 바이너리 `.vi`는 직접 스캔하지 않는다.
   - 광범위 탐색은 `Explore` 서브에이전트에 위임한다. `lvai_aixml_reference`는 필요한 노드만 `node=`로 단건 조회한다.
2. **구현:**
   - 범위는 1 SubVI 또는 1 결함 단위. AIXML은 전체 초안을 한 번에 작성한다.
   - 생성 도구는 `lvai_check_aixml`과 `lvai_validate_aixml` 통과 후에만 호출한다. `lvai_apply_aixml_to_vi`로 원본 직접 덮어쓰기는 지양한다.
   - `lvai_generate_vi`는 저장 시 자동 정리되므로 직후 `lvai_layout_diagram`을 호출하지 않는다(사용자 요청 시만).
   - `lvai_render_diagrams`는 사용자가 시각 확인을 명시 요청한 단건만 허용한다.
3. **검증:**
   - `lvai_exec_state`로 Broken 여부 확인, 필요 시 `lvai_error_list`.
   - Type Def 연결 시 `lvai_coercion_dots`로 Coercion Dot 점검.
   - `lvai_run_vi_and_read_values`는 자가 종료되는 결정론적 SubVI에만 실행한다(메인 UI·Instrument VI 금지).
   - 테스트 프레임워크가 있으면 Caraya/LUnit/VI Tester 테스트를 실행한다.
   - 커밋 전 `lvai_audit_files`로 점검: Source-only 분리, Broken·실행 설정, 리소스 블록·자동 에러 처리·Connector Pane 정합성.
4. **리뷰 및 위생:**
   - **Loop Breaker:** 같은 에러의 자동 수정은 연속 2회까지. 실패 시 MCP 호출을 멈추고 5줄 이내로 보고: (1) VI·엔진 (2) 에러 원문 (3) 원인 가설 (4) 수동 확인 사항.
   - Raw AIXML, `pylabview` 덤프, 전체 감사 로그는 붙여넣지 않고 요약한다.
   - 리포트에 미검증 항목(실장비 미연결, 미실행 VI 등)과 수동 확인할 배선 영역을 명시한다.
   - VI 추가·Connector Pane 변경 시 `VI_INDEX.md`(VI당 1줄)를 갱신하고, LabVIEW VI Compare 검수를 안내한다.
   - 단위 작업 후 `/compact`(주제 전환 시 `/clear`)를 권장한다.

## 4. 에러 처리 및 안전 종료
- 신규·수정 SubVI는 Connector Pane에 `Error In`(좌하단)·`Error Out`(우하단)을 둔다. `Error In`에 에러가 있으면 `Case_Structure`로 주요 로직을 바이패스한다.
- 명세서에 Custom Error Code가 있으면 해당 코드·메시지를 정확히 발생시킨다.
- 오류가 조용히 무시되지 않고 `Error Out` 또는 `Error List`로 전파되게 한다(*Enable automatic error handling* 설정은 감사로 점검).
- **상시 루프 Instrument VI:**
  - 전역 종료 신호(Stop Notifier / User Event / 종료 Queue 명령 / Stop FGV) 또는 치명적 에러(`status = True`) 시 `While_Loop`를 탈출한다.
  - 루프 내 대기(`Dequeue Element`, `Wait on Notification`, `TCP/VISA Read` 등)에 `-1` 무한 대기를 금지하고 100~500 ms 타임아웃을 쓴다.
  - 루프 탈출 후에는 에러와 무관하게 VISA/TCP/CAN 세션, 파일 핸들, DB 연결, 큐/노티파이어 참조를 `Close`/`Release`한다.

## 5. 명명·레이아웃·문서화
- 폴더·파일·컨트롤·터미널 라벨은 영문 PascalCase/snake_case, 공백 대신 `_`.
- 신규 SubVI는 약 25~30노드 이하. 공용 클러스터/열거형은 `lvai_create_typedef`로 `.ctl` Type Def 정의.
- `@spec_*.md` 명세의 Connector Pane 배치·타입·기본값을 임의로 바꾸지 않는다.
- 공용 SubVI·Type Def·Public VI의 Connector Pane 수정 전 모든 호출자와 영향도를 조회한다. 지시되지 않은 공용 Type Def·타 모듈 SubVI는 수정·삭제하지 않는다.
- **다이어그램:** 좌→우 데이터플로우, 와이어 꼬임·노드 겹침 방지, Error 체인은 하단 직선 레일, Control은 좌측·Indicator는 우측, Constant는 소비 노드 옆, 구조체는 내용에 맞게 확장, Free Label은 대상 노드 옆.
- 신규 SubVI는 `lvai_set_vi_icon`으로 텍스트 아이콘을, `lvai_set_vi_descriptions`로 역할·입출력 설명을 설정한다.

## 6. 폴더 구조 및 접두어
신규 프로젝트 생성 및 기존 프로젝트 수정 시 아래 구조를 준수하고, 파일은 성격에 맞는 지정 폴더에만 만든다.
- 루트: `CLAUDE.md`, `.claude/settings.json`, `*.lvproj`, `Configuration.txt|.ini`, `DLL/`(CLFN 호출 DLL), `Support_Files/`(보조 파일), `Logs/`(Fail/Data/System 하위 분리, Git 제외), `VIs/`.
- 모든 VI·컨트롤은 `VIs/` 아래 지정 폴더에 두고, 신규 파일은 접두어를 필수 적용한다. `)` 뒤에 공백·`_` 없이 기능명을 붙인다(예: `(SubVI)Calc_Array_Stats.vi`).

| `VIs/` 하위 | 접두어 | 대상 |
| :--- | :--- | :--- |
| (루트) | `Main.vi` | 최상위 메인 VI |
| `Controls/` | `(Ctrl)*.ctl` | Type Def·커스텀 컨트롤 |
| `Instruments/` | `(Instr)*.vi` | 장비 통신·DB/CSV I/O·상시 루프 로직(4절 준수). 시뮬레이션은 `Instruments_simulation/` |
| `Libraries/` | `*.lvlib` | 프로젝트 라이브러리 |
| `Sub_VIs/` | `(SubVI)*.vi` | 비즈니스 로직 단위 SubVI |
| `Test_VIs/` | `(TestVI)*.vi` | 테스트 VI(빌드 제외, 기존 `(Test)*.vi` 호환) |
| `Variables/` | `(Var)*.vi` | Global Variable·FGV |
