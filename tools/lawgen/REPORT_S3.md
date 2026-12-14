# S3 구현 및 검증 보고 — 기계 결함, 결과 파일, KrLaw 맞대기

(하위 에이전트 보고를 오케가 옮겨 적음 — 하위 에이전트는 보고 파일을 쓸 수 없었다.)

## 만든 것

| 명령 | 파일 | 하는 일 |
|---|---|---|
| `lawgen machine --graph --corpus --as-of --out [--list] [--old-names]` | `src/machine.rs` | 기계 결함 후보 6규칙을 낸다. 출력은 `faults.jsonl`, `unresolved.jsonl`, `current_names.jsonl`, `machine_summary.json` |
| `lawgen lean … [--machine DIR]` | `src/lean.rs` | `F.lean`에 check 결함과 machine 결함을 함께 싣는다(`noImpl`, `noChildren`, `pastDate`, `oldName`, `figures`, `noDelegWord`). noImpl의 인용 목록은 `citesN` 정의로 한 번만 쓴다. 핵심 Lean은 고치지 않았다 |
| `lawgen results --check --machine --graph --out [--explorer] [--fetch-log] [--generated-at]` | `src/results.rs` | `faults.csv`(RFC 4180, CRLF, BOM 없음), `faults.jsonl`, `by_family/*.jsonl`, `faults.sqlite`(faults·laws·refs_summary, 색인 law_id·family·kind), `laws.jsonl`, `refs_summary.jsonl`, `summary.json`, `manifest.json`, 탐색 화면 자료 4개 |
| `lawgen compare-krlaw --items --results --graph --out` | `src/krlaw.rs` | `krlaw_compare.tsv`, `ours_only.tsv`, `krlaw_compare_summary.json` |

rusqlite(bundled)를 더한 까닭은 SQLite 결과 파일이 요구되었기 때문이다. 규칙 층(norms)은 만들지 않았다.

## 규칙을 읽는 방법

- **읽는 범위**: 본문 노드만 본다. 부칙은 `nodes.jsonl`에 들어 있지 않다. 조 노드는 항 0과 글이 겹치므로 빼고, 법령 노드와 시행 중이 아닌 노드도 뺀다.
- **delegationGap/noImpl**: 법률의 위임 선마다 하위 법령의 모든 노드에서 이 법률 조를 인용한 조 이름을 모은다(정렬, 중복 없음). 위임한 조가 이 목록에 없으면 후보다. 하위 법령이 없거나(`target_law`가 비었거나) 그래프가 사유를 붙인 위임은 unresolved `sub_missing`으로 보낸다. S2는 위임 선에 `via`를 늘 붙이므로 「via 없음」을 이렇게 판정했다. 조가 0개인 하위 법령은 후보로 보지 않는다.
- **basisGap/noDelegWord**: 하위 법령에서 인용 바로 뒤가 「에서 "?○○령으로 정하」 또는 「에 따라 ○○령으로 정하」인 경우만 본다. 옮긴 위계 말(○○부령은 「부령」으로 센다)이, 상위 조(항) 아래 S2 위임 선의 `evidence`에서 읽은 위임 위계 목록에 없으면 후보다. 상위 조를 못 푼 인용은 unresolved로 보낸다.
- **missingList/noChildren(proof)**: 「다음 각 호」·「다음 각 목」이 있는데 `경로/`로 시작하는 하위 자리가 하나도 없으면 후보다. 같은 조의 다른 자리 아래에 하위 자리가 있으면 `note`에 적는다.
- **expired/pastDate**: 「YYYY년 M월 D일까지」(공백 변형 포함)의 날짜가 as-of보다 앞서면 후보다. 같은 노드의 같은 날짜는 한 건. `matched`는 날짜 앞뒤 40자, 맞은 날짜 글 자체는 `matched.hit`.
- **staleName/oldName**: 지금 이름 목록 = 정부조직법 본문의 「○○을/를 둔다」·「○○장관」 앞 한글 이름과 「N. ○○부」 호(근거 노드 id를 남김) ∪ 목록의 소관부처. 이름 바로 왼쪽 글자가 한글이면 맞은 것으로 보지 않는다. 오른쪽은 허용 목록(장관·령·의·와·과·는·은·이·가·을·를·에·로·및)이나 한글이 아닌 글자만. 다시 쓰는 이름(지금 이름 목록에도 있음)은 후보가 아니다.
- **figureSlip/figures**: 「N(한글 수)」·「한글 수(N)」에서 두 값이 다르면 후보다.
- **방법과 근거**: 방법은 Lean `Evidence.method`처럼 증거 꼴이 정한다. 결과 파일의 `basis`는 proof→proved, machine→mechanical. 등급은 쓰지 않는다.
- **위치 단위**: `matched`의 start·end는 `words` 안의 UTF-8 바이트 위치다. 탐색 화면 자료에서만 화면 README 꼴에 맞춰 UTF-16 위치로 바꾼다.

## 검사 (빌드 컴퓨터, 마지막 소스 기준)

| 명령 | 종료 코드 | 비고 |
|---|---:|---|
| `cargo fmt --check` | 0 | — |
| `cargo clippy --all-targets -- -D warnings` | 0 | 처음 `question_mark` 지적 하나를 고친 뒤 통과 |
| `cargo test` | 0 | 모든 묶음 통과. lib 8, parse 7, s2 1, s3 2(규칙 단위, 끝에서 끝) 등 |
| `lake build`(out_s3/lean) | 0 | 105개, 362초 |

- 라이브러리 소스에서 `.unwrap(`·`.expect(`·`todo!`·`unimplemented!`·`panic!(`는 찾지 못했다.
- 끝에서 끝 시험: 기계 후보 하나하나가 Lean `Evidence.check`와 같은 조건을 만족하는지 Rust로 다시 확인, results를 두 번 만들었을 때 CSV·JSONL·summary가 바이트까지 같음, SQLite는 두 결과의 행 내용이 같음.
- 생성된 Lean 모듈 가운데 8개에 기계 증거 꼴이 들어 있다.

## 재현

```
lawgen graph --corpus fixtures --list fixtures/laws_all.jsonl --out out_s3/graph
lawgen check --graph out_s3/graph --out out_s3/check
lawgen machine --graph out_s3/graph --corpus fixtures --list fixtures/laws_all.jsonl --old-names fixtures/ref/old_ministries.tsv --as-of 20261211 --out out_s3/machine
lawgen lean --graph out_s3/graph --check out_s3/check --machine out_s3/machine --out out_s3/lean
lawgen results --check out_s3/check --machine out_s3/machine --graph out_s3/graph --out out_s3/results --explorer out_s3/explorer --fetch-log fixtures/web_pilot_log.tsv --generated-at 2026-12-11T00:00:00Z
lawgen compare-krlaw --items fixtures/krlaw/krlaw_machine_items.tsv --results out_s3/results --graph out_s3/graph --out out_s3/krlaw
```

두 출력 폴더에서 따로 돌려 파일 233개의 SHA-256이 모두 같았다(비교에서 `faults.sqlite`·`.lake`·`lake-manifest.json` 제외). 해시 목록 `out_s3/determinism_sha256.txt`, Lean 빌드 기록 `out_s3/lean_build.log`. `out_s3`는 약 60MB.

## 시범 20법령 결과 (as-of 20261211)

| 규칙 | 후보 | 못 푼 것 |
|---|---:|---|
| delegationGap | 28 | sub_missing 47 |
| basisGap | 13 | not_fetched 50, outside_corpus 27, missing 3 |
| missingList(proof) | 6 | — |
| expired | 209 | — |
| staleName | 0 | 옛 이름 62개 중 본문에 나온 것 없음. 지금 이름 155개(정부조직법에서 뽑은 것 86개) |
| figureSlip | 0 | 이 꼴 자체가 0번 나옴 |

- 결함 563건(check 307 + machine 256). 근거별 proved 313·mechanical 250. 갈래별 reference 348·wording 6·outdated 209·numbering 0(logic은 만들지 않음).
- 참조 38,278: 건전 24,811, 결함 320, 못 푼 것 13,147. 위계를 건너는 참조 10,872(그중 못 푼 것 3,704). 대상 법령을 몰라 위계를 따질 수 없는 8,906은 따로 셌다.
- basisGap 13건 모두 `found`가 빈 목록이다. 그중 10건은 대상 상위 조(항) 글에 「령으로 정하」가 실제로 있다 — 대부분 S2가 위임 말을 놓친 것으로 보이고, 남을 수 있는 것은 3건이다.
- expired 209건은 대부분 조세특례제한법 계열의 일몰 기한이다. 거짓 후보 비율은 표본 검수로 따로 잰다(규칙을 줄여 숫자를 맞추지 않음).

### 결과 파일과 줄 수

| 파일 | 줄 |
|---|---:|
| results/faults.csv | 564(머리줄 포함) |
| results/faults.jsonl | 563 |
| results/by_family/reference·wording·outdated·numbering.jsonl | 348·6·209·0 |
| results/laws.jsonl·refs_summary.jsonl | 20·20 |
| results/faults.sqlite | faults 563, laws 20, refs_summary 20 |
| machine/unresolved.jsonl·current_names.jsonl | 127·155 |
| krlaw/krlaw_compare.tsv·ours_only.tsv | 374·63(머리줄 포함) |
| explorer/faults.json·faults.js·summary.json·summary.js | 563건(5만 건 이하라 자르지 않음) |

### 후보 예시 (규칙마다 둘)

| 규칙 | 법령·자리 | 원문 일부 | 증거 |
|---|---|---|---|
| delegationGap | 조세특례제한법 제100조의17제1항 | 대통령령으로 정하는 바에 따라 | 시행령 인용 목록에 100_17 없음 |
| delegationGap | 조세특례제한법 제100조의17제2항 | 대통령령으로 정하는 바에 따라 | 같음 |
| basisGap | 조세특례제한법 시행령 제104조의21제11항 | 법 제104조의24제6항제2호에서 “대통령령으로 정하… | said 대통령령, found [] |
| basisGap | 조세특례제한법 시행령 제104조의21제8항 | 법 제104조의24제4항제2호에서 “대통령령으로 정하… | said 대통령령, found [] |
| missingList | 조세특례제한법 제100조의29제1항제1호 | 다음 각 목 | 1/1 아래 자리 없음 |
| missingList | 조세특례제한법 제100조의29제1항제2호 | 다음 각 목 | 1/2 아래 자리 없음 |
| expired | 조세특례제한법 제100조 | …자금을 2009년 12월 31일까지 보조하는 경우… | 20091231 < 20261211 |
| expired | 조세특례제한법 제102조제1항 | …2018년 12월 31일까지 벌채(伐採) 또는 양도함… | 20181231 < 20261211 |

missingList 두 건은 목이 파싱되지 않았을 가능성도 함께 봐야 한다.

## KrLaw 맞대기

출처: KrLaw (https://github.com/CodeBBakGoSu/krlaw), CC BY 4.0 (summary에도 넣음).

- KrLaw 표 373행: both 9, ours_unresolved 6, krlaw_only 3, out_of_scope 355(그쪽 인용 법령 대부분이 시범 20법령 밖).
- 음성 대조군(grade가 비었거나 excluded) 113행: 우리가 같은 결함을 낸 행 0(ours_unresolved 4, krlaw_only 3, out_of_scope 106). krlaw_only 3행은 그쪽이 already_amended로 뺀 옛 법 이름 행.
- ours_only: 그쪽에 없는 우리 법률의 danglingRef·refToInactive 62건.
- 열쇠 정의는 `SPEC.md` S3 절.

## 남은 한계와 결함

- `krlaw_compare_summary.json`의 `ours_considered.rows`(196)는 「law_kind 법률」이라고 적혀 있지만 결함 종류로만 걸러 모든 위계를 센 값이다 — `ours_only`처럼 법률로도 걸러야 한다.
- basisGap은 S2 위임 읽기에 기대고 있어 지금은 거짓 후보가 대부분(13건 중 10건).
- 시험 빈칸: 「다음 각 호」에 자기 호가 있는 노드는 후보가 아니라는 경우를 합성 시험에 넣지 않았다. 부칙 제외는 `nodes.jsonl`에 부칙이 없다는 구조로만 보장되고 따로 시험하지 않았다.
- staleName·figureSlip은 시범에서 0건이라 실제 자료로 규칙이 맞는 경우를 보지 못했다(합성 시험에서만 확인).
- 지금 이름 뽑기는 「둔다」·「장관」 꼴에 기댄다(다른 꼴은 소관부처가 보완).
- 5,254법령 전체로는 돌리지 않았다. expired·basisGap 표본 검수도 하지 않았다.
