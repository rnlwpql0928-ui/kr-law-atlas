# 시범 조각 (G3) — 조문 하나가 원문에서 빌드 기록까지

학습·법령 정비 참고용이다. 법률 상담이 아니다. 이 폴더의 문서와 자료에는 법령 이름·조문 번호·원문·경로·출처만 싣는다. Lean에서 나온 것은 「검토 대기 건」이라고 부른다.

대상: 「자본시장과 금융투자업에 관한 법률」 제172조(법령ID 010513, MST 289411, 시행 2026-12-09)와 그 위임을 받은 같은 법 시행령 조문(법령ID 010817, 입력본 MST 291669, 시행 2026-11-13). 시행규칙(법령ID 010820)에는 해당 조문이 없다.

## 폴더

| 자리 | 내용 | 언어 |
|---|---|---|
| `input\` | 법률·시행령·시행규칙 Markdown 원문(`legalize-kr/legalize-kr`에서 해당 파일만 받음, 사본은 `..\upstream\legalize-kr\`) | — |
| `raw\` | 법제처 응답 원본: 3단 비교(`three_tier_art172.json`), 체계도(`law_hierarchy_010513.json`), 판례 2022다253724 | — |
| `parser\` | `lawslice` — 조·항·호·목 트리와 참조·위임 선을 뽑아 `graph.json`을 만들고(`build`), 법제처 응답과 대조한다(`compare`) | Rust(저장해 두고 다시 쓰는 도구) |
| `graph.json` | 파서 출력(검수 지적을 고친 뒤). 노드 229개, 선 359개(위임 6·참조 333·외부 참조 13·고시 위임 7), 풀지 못한 글자 1건(「이 장」). 고치기 전에는 노드 224·선 345(위임 11) | — |
| `lean\` | `LawSlice` — 요건 판정 함수와 예시(`Art_172.lean`), 정의별 조문 연결·입력 가정·검토 대기 건(`sources\Art_172.sources.json`), 다루지 않은 자리(`COVERAGE.md`) | Lean 4(예외: 검증 파일은 Lean이어야 함 — 플랫폼 요구). Mathlib 없음 |
| `build\run_checks.ps1` | 검사 묶음을 돌려 `build\logs\`에 기록을 남김 | PowerShell(예외: Windows 빌드 기계에서 도구를 부르는 짧은 묶음 — 플랫폼 요구) |
| `build\logs\` | 검사 기록(아래 표) | — |
| `build\oldlap_setup\` | Lean 설치 스크립트와 기록 | — |
| `build\review_*.md` | 코드 검수·설계 검토 답 사본 | — |

## 돌리는 법 (구노트북 `oldlap`, 이 폴더에서)

```
powershell -NoProfile -ExecutionPolicy Bypass -File build\run_checks.ps1 -Part all
```

Lean은 `%USERPROFILE%\.elan\toolchains\leanprover--lean4---v4.35.0\bin`의 실행 파일을 절대 경로로 쓴다(없으면 Lean 단계를 돌리지 않고 그렇게 적는다).

## 검사 기록 (2026-12-09, 오케가 직접 돌림)

Rust 줄은 검수 지적을 고친 뒤 본노트북에서 돌린 기록이다(구노트북 연산 자리가 차서 거절됨, rustc 1.100.1). 고치기 전 코드를 구노트북(rustc 1.99.1)에서 돌린 기록은 `build\logs_before_fix1\`에 있고 그때도 모두 종료 0이었다. Lean 줄은 구노트북 기록이다(Lean 파일은 고치기 전후가 같다).

| 검사 | 종료 | 기록 |
|---|---|---|
| `cargo fmt --check` | 0 | `build\logs\cargo_fmt.txt` |
| `cargo clippy --all-targets -- -D warnings` | 0 | `cargo_clippy.txt` |
| `cargo test`(단위 16·명령 4, 실패 경로 시험과 검수 지적별 시험 `fix01`~`fix10` 포함) | 0 | `cargo_test.txt` |
| `lawslice build … --article 172` | 0 | `lawslice_build.txt` — `229 nodes, 359 edges, 1 unresolved mentions` |
| `lawslice compare …` | 0 | `lawslice_compare.txt` — `match=6 graph_only=0 three_tier_only=0` / `match=10 mismatch=2`(고치기 전 `graph_only=1`) |
| Rust 금지 호출(`.unwrap(`·`.expect(`·`todo!`·`unimplemented!`·`panic!(`) | 0건 | `banned_rust.txt` |
| `lake clean` → `lake build` | 0 | `lake_build.txt` — `Build completed successfully (5 jobs).` |
| Lean 금지어(`sorry`·`admit`·`axiom`·`unsafe`) | 0건 | `banned_lean.txt` |

요약 파일: `build\logs\summary_rust.txt`, `build\logs\summary_lean.txt`.

## 대조에서 맞지 않은 것

- 위임 선: 고친 뒤 6건 모두 법제처 3단 비교 목록(제194조~제199조)과 맞는다. 고치기 전에는 그래프에만 있는 위임 선이 1건(시행령 제387조의2) 있었고, 지금은 참조 선으로 잡힌다.
- 시행령의 MST·시행일: 입력본은 291669·2026-11-13, 법제처 체계도 응답은 292487·2026-12-09.

## 알려진 것 (고치지 않은 것 포함)

- 파서 코드 검수 지적 9건·제안 3건: `build\review_parser_20261209.md`. 수정 일감 지시문 `TASK_G3_fix1.md`의 10항목을 워커가 고쳤고(`build\G3_fix1_cos.patch`) 항목마다 시험이 붙었다. 고친 코드를 다시 검수받지는 않았다. 「이 장」은 장 노드가 없어 그대로다.
- Lean에 연결되지 않은 조문 자리 11개와 부분만 옮겨진 자리: `lean\COVERAGE.md`. 설계 검토 답: `build\review_lean_design_20261209.md`.
- 선 359개 중 도착 노드가 이 그래프 안에 있는 것은 91개다. 나머지는 이 조각에 싣지 않은 조문·다른 법령·고시를 가리킨다.
- 일부 소스 파일(`parser\src\*.rs`, `lean\**\*.lean`)의 줄 끝이 CRLF다(워커 패치 그대로). `graph.json`은 파서가 낸 LF다.
