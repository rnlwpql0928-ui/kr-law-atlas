# kr-law-atlas — 한국 법령 관계 지도와 Lean 4 검증

한국 법령을 조·항·호·목 단위로 규격화해 **어느 조문이 어느 조문과 이어지는지** 2D 정적 지도로 보이고, 조문과 위임·참조 구조를 **Lean 4 (v4.35.0, 코어 전용 · Mathlib 없음)**로 옮겨 서로 맞지 않는 조건이나 끊긴 인용이 나오는 자리를 **「검토 대기 후보」**로 표시하는 비영리 오픈소스 프로젝트입니다.

- **공개 2D 법령 지도 (GitHub Pages)**: [https://rnlwpql0928-ui.github.io/kr-law-atlas/](https://rnlwpql0928-ui.github.io/kr-law-atlas/)
- **형제 저장소 (전문 분야 위임 사슬·별표·학습 지도)**: [rnlwpql0928-ui/kr-delegation-atlas](https://github.com/rnlwpql0928-ui/kr-delegation-atlas)

> **실험이며 법률 자문이 아닙니다.** 화면과 데이터에는 법령 이름·조문 번호·원문·경로·출처만 싣고, 「위법이다」「위반이다」 같은 결론 문장은 만들지 않습니다. 효력이 있는 본문은 관보와 [국가법령정보센터](https://www.law.go.kr) 원문입니다. 원문 출처: 국가법령정보센터(법제처).

## 지금 상태 (2026-12-14 실측 기준)

깊이층(자본시장법 3단 실행 판정 함수), 넓이층(전 중앙법령 + 전국 자치법규), 2D 정적 사이트(`site/`) 세 트랙이 통합 빌드·교차 검증을 마쳤습니다.

| 트랙 | 범위 | 핵심 실측 근거 |
|---|---|---|
| **깊이층 (자본시장법 3단)** | 법률 62개 조문 승격 (`제172조`~`제217조의7`) + 위임 시행령·시행규칙 (`125` 원문 조문) | 옮긴 자리 **`1,020`** (`L3 1,012 + L2 8`), 표본 오독 누계 `5/350` (V4 구간 `0/45 = 0.00%`), Lean 4.35 이중 빌드 `65/65` `.olean` 일치, `9,356` 선언 표준 공리 전용, `lawgate` 종료 `0` |
| **넓이층 — 중앙 법령 (Pass 23)** | 현행 중앙 법령 **`5,254`**건 (`196,492`조 · `1,030,006`자리) | 검토 대기 후보 **`5,023`**건 (`증명 2,498 + 기계 2,525`), 참조 보존식 오차 `0`, [krlaw](https://github.com/CodeBBakGoSu/krlaw) 재현율 **`256/260 (98.5%)`**, 미공개 시드 30표본 엄격 합집합 오탐 **`1/30 (3.33%)`**, `Kernel+S+Index` `10,531`모듈 + 대표 `F.lean` 7모듈 검증 *(잔여 중앙 `R*`/`F` 일괄 컴파일은 후속 배치 예정)* |
| **넓이층 — 자치법규 (v14)** | 전국 **`245`**개 지자체 자치법규 **`1,466`**건 (`46,476`조; 미래 시행 20건 `notYet` 격리) | 검토 대기 후보 **`1,400`**건 (`증명 1,249 + 기계 151`), 미래 시행 결함 `0`, 30표본 오탐 **`0/30 (0.00%)`**, Lean 4.35 이중 빌드 `25/25` `.olean` 일치, `57/57` 표준 공리, `8/8` 부정 대조군 기각 |
| **2D 법령 지도 (`site/`)** | 자본시장법 3단(`12,435`선) + 중앙 5,254법령 + 자치법규 1,466건/245지자체 검색 | `1,243` 파일 결정론적 이중 생성, `tools/sitegen` 시험 전부 통과, `boteye check 1,227/1,227 PASS`, `boteye xray` 최저 BVR **`99.2%`**, 데스크톱·390px 모바일 콘솔 오류 `0` |

- 상세 진행표: [`data/progress.csv`](data/progress.csv) · 넓이층 기록: [`docs/06_넓이층.md`](docs/06_넓이층.md) · 사이트 계약: [`docs/07_사이트.md`](docs/07_사이트.md)

## 어떻게 검증하나

조문·결함 후보가 「통과」하려면 아래 관문을 모두 넘어야 합니다.

1. `lake build` 종료 `0`, 경고 `0`, 금지어(`sorry`·`admit`·`axiom`·`unsafe`·`native_decide`) `0`건, 표준 공리(`propext`·`Classical.choice`·`Quot.sound`) 외 사용 `0`건
2. Lean 파일 머리의 법령ID·시행일·조문 원문 SHA-256이 원문 사본과 일치(`lawgate bind`)
3. Lean 파일의 모든 숫자·기간·금액이 그 조문 원문에 실제로 존재(`lawgate numbers`)
4. 요건마다 만족 예시·불만족 예시와 고의 오류 **부정 대조군(negative control)** 커널 기각 확인
5. 입력 칸마다 원문 발췌(한정어까지)가 묶여 있고, 칸 이름이 한정어를 빠뜨리지 않았는지 검수(`lawgate fields`)
6. 서로 다른 계열의 독립 모델·검수자가 블라인드로 원문 대조 및 반례 재현
7. 표본 검수 오탐률·오독률 `5%` 이하

빌드 통과는 「옮긴 글이 그 자체로 맞물린다」까지만 뜻합니다. 원문 해석의 정확성은 교차 표본 대조와 사람의 확인으로 검증합니다.

## 폴더 구조

- `slice/lean/` — 자본시장법 깊이층 Lean 4 프로젝트(`LawSlice.lean` 승격 62개 법률 조문 + 시행령·시행규칙, Mathlib 없음)
- `slice/parser/` — 조·항·호·목 트리와 참조·위임 선 파서(Rust)
- `gen/` — 전 법령 넓이층 공통 Lean 4 커널(`LawKr/Kernel/{Basic,Fault,Norm,Examples}.lean`) 및 규범 정의
- `results/` — 중앙 5,254법령(`summary.json`, `faults.jsonl`, `krlaw/`) 및 자치법규 1,466건(`ordinances/`) 집계·후보 데이터
- `site/` — 빌드된 2D 정적 법령 지도(HTML/CSS/JS, `llms.txt`, `robots.txt`, `sitemap.xml`)
- `tools/lawfetch/` · `tools/lawgate/` · `tools/lawgen/` · `tools/sitegen/` — 수집기·관문 검사기·넓이층 검사/Lean 생성기·정적 사이트 생성기(Rust)
- `web/explorer/` · `web/proto/` — 넓이층 탐색기 및 초기 프로토타입
- `data/` — 3단 조문 그래프와 진행표(`progress.csv`)
- `docs/` — 전제 확인, 후보 비교, 수집 조건, 자료 규격, 넓이층·사이트 명세

## Quick Start (로컬 검증)

```bash
# 1. 깊이층 관문 검사 및 Rust 테스트
cd tools/lawgate && cargo test
cd ../lawgen && cargo test
cd ../sitegen && cargo test

# 2. 정적 2D 사이트 결정성 검증
cd tools/sitegen
cargo run --release -- check --root ../.. --base-url https://rnlwpql0928-ui.github.io/kr-law-atlas

# 3. Lean 4 빌드 (leanprover/lean4:v4.35.0, 코어 전용)
cd slice/lean && lake build LawSlice
cd ../../gen && lake build LawKr
```

원문을 다시 받는 방법은 [`docs/03_수집조건.md`](docs/03_수집조건.md)와 `tools/lawfetch/`를 참고하세요. (대용량 중앙 법령 원문 캐시 `upstream/lawgokr_all/`은 저장소 크기 절감을 위해 `.gitignore`로 제외합니다.)

## 함께 볼 프로젝트

- [rnlwpql0928-ui/kr-delegation-atlas](https://github.com/rnlwpql0928-ui/kr-delegation-atlas) — `LawKr/Kernel`을 공유하며 전문 분야 위임 사슬(법률→시행령→시행규칙→고시·HWP 별표→자치법규)과 국가자격 2D 학습 지도를 다루는 형제 저장소
- [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) — 미국 연방법 전체를 Lean 4로 옮긴 프로젝트(CC0)
- [CodeBBakGoSu/krlaw](https://github.com/CodeBBakGoSu/krlaw) — 한국 헌법·법률의 깨진 인용·낡은 표현·문구 오류를 Lean 4로 검증한 프로젝트(MIT)

## 라이선스

- 코드(`tools/`, `slice/parser/`, `web/`, `.github/`): MIT — [`LICENSE`](LICENSE)
- Lean 파일·생성 데이터·문서: CC0 1.0 Universal — [`LICENSE-DATA`](LICENSE-DATA)
- 법령 원문: 저작권법 제7조에 따라 보호받지 않는 저작물이며, 출처는 국가법령정보센터입니다. 국가법령정보센터가 제공하는 법령정보는 법적 효력이 없는 참고자료입니다.
