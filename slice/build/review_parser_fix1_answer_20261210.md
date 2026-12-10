S1 고침 완성, 검사 통과

**R1\~R9 모두 재현 및 수정 완료. S1\~S4 반영 완료. 전체 시험 48개 통과.**

지정된 격리 사본에서 작업했으며, `slice/graph.lawgokr.json`도 릴리스 실행으로 다시 생성했어요.

## 1\. 지적별 처리 결과

최초 구현에서 회귀 시험 19개가 모두 실패하는 것을 확인한 후 수정했어요. 최종 신규 회귀 시험 23개는 모두 통과했습니다.

| 번호 | 판정 | 시험 이름 및 검증 결과 |
|--------|--------|--------|
| R1 | 고침 | `r1_wrong_law_name`, `r1_wrong_effective_date` — 수정 전 실패, 수정 후 통과. `r1_folder_effective_date_is_checked` 추가 통과 |
| R2 | 고침 | `r2_not_found_has_no_node`, `r2_broken_outer_json`, `r2_broken_inner_json` — 수정 전 실패, 수정 후 통과 |
| R3 | 고침 | `r3_filename_mismatch_and_duplicate`, `r3_branch_mismatch` — 수정 전 실패, 수정 후 통과 |
| R4 | 고침 | `r4_empty_item_and_subitem_are_lines` — 수정 전 해시 불일치, 수정 후 통과 |
| R5 | 고침 | `r5_ranges_use_existing_siblings_and_branches`, `r5_article_range_missing_end` — 수정 전 실패, 수정 후 통과 |
| R6 | 고침 | `r6_newline_in_range` — 수정 전 실패, 수정 후 통과 |
| R7 | 고침 | `r7_bundle_inside_output_rejected_before_write`, `r7_bundle_dot_dot_and_non_shard_rejected` — 수정 전 실패, 수정 후 통과. 대소문자 및 Windows 확장 경로 시험 추가 통과 |
| R8 | 고침 | `r8_diagnostics_in_shards` — 수정 전 실패, 수정 후 통과 |
| R9 | 고침 | `r9_wrong_law_id_rejected`, `r9_unresolved_edge_is_not_match`, `r9_missing_target_is_not_match` — 수정 전 실패, 수정 후 통과 |
| S1 | 고침 | `s1_missing_directory_differs_from_empty` — 수정 전 실패, 수정 후 통과 |
| S2 | 고침 | `s2_diagnostics_are_relocation_independent` — 수정 전 실패, 수정 후 출력 바이트 일치 |
| S3 | 고침 | R1\~R3 시험으로 요구된 비정상 입력 6종의 처리 검증. 수정 전 실패 확인 |
| S4 | 고침 | `compare_directory_and_crosscheck`, `s4_outside_graph_csv_exact` — CSV 실제 내용, 그래프 외부 조문 수 및 `same_id` 정확값 단언 통과 |

재현되지 않은 지적은 없어요.

R7의 추가 검증에서 Windows `\\?\` 확장 절대 경로로 충돌 검사를 우회할 수 있는 사례도 발견했습니다. `r7_bundle_verbatim_alias_rejected`를 추가하여 종료 코드 0으로 잘못 성공하는 것을 확인하고, 수정 후 종료 코드 2로 거절하는 시험까지 통과시켰어요.

추가 보강 시험 중 폴더 시행일, 대소문자, 그래프 외부 CSV 시험은 수정 후 통과를 확인했으며, 각각의 수정 전 실행까지 별도로 수행한 것은 아닙니다.

## 2\. 검사 명령 결과

전체 시험

# 48/48

지정 검사 명령

# 6/6

실패 시험

# 0

---

| 검사 명령 | 종료 코드 | 출력 끝 줄 |
|--------|--------|--------|
| `cargo fmt --check` | 0 | 출력 없음 |
| `cargo clippy --all-targets -- -D warnings` | 0 | Finished `dev` profile \[unoptimized + debuginfo\] target(s) in 2.40s |
| `cargo test -j 2` | 0 | `test result: ok. 0 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.00s`¹ |
| `cargo run --release -- build ...` | 0 | `built ../graph.lawgokr.json: 229 nodes, 343 edges, 1 unresolved mentions` |
| `cargo run --release -- compare ...` | 0 | `match=6 graph_only=0 three_tier_only=1 law_articles=2 with_pairs=2 graph_unresolved=0` |
| `cargo run --release -- crosscheck ...` | 0 | `edges_by_kind(a/b) delegation=6/6 reference=333/317 external_reference=13/13 notice_delegation=7/7` |

¹ 마지막 출력은 문서 시험의 결과입니다. 전체 실제 시험 수는 48개입니다.

**3단 비교 실제 출력**

```text
three_tier_only_outside_graph=0
match=6 graph_only=0 three_tier_only=1 law_articles=2 with_pairs=2 graph_unresolved=0
```

**Crosscheck 실제 출력**

```text
only_a=0 only_b=0 same_id=229 text_diff=5
edges_by_kind(a/b) delegation=6/6 reference=333/317 external_reference=13/13 notice_delegation=7/7
```

추가로 `git diff --check` 통과, 라이브러리 소스의 금지 함수 호출 검색 결과 0건, UTF-8 BOM 및 CRLF 검사 통과를 확인했어요.

## 3\. 조각 그래프 변경 전후

노드

# 229 → 229

전체 레코드 동일

전체 선

# 335 → 343

순증 8개

---

못 찾은 언급

## 6 → 1

수정 전

6

수정 후

1

| 항목 | 수정 전 | 수정 후 | 증감 |
|--------|--------|--------|--------|
| 노드 | 229 | 229 | 0 |
| `reference` | 309 | 317 | \+8 |
| `delegation` | 6 | 6 | 0 |
| `external_reference` | 13 | 13 | 0 |
| `notice_delegation` | 7 | 7 | 0 |
| 전체 선 | 335 | 343 | \+8 |
| `resolved=true`인 선 | 89 | 91 | \+2 |
| `unresolved_mentions` | 6 | 1 | −5 |
| `unparsed` | 0 | 1 | \+1 |

기존 Git HEAD의 그래프와 새 그래프를 Python으로 직접 대조했습니다.

```text
NODE_RECORDS_EQUAL True IDS 229 229
PREVIEW_BYTE_EQUAL True
EDGE_COUNTS 19 11
FINAL_GRAPH_CHECK_OK
```

- 노드 ID 229개 전부 동일.
- 노드 글·해시뿐 아니라 전체 노드 레코드가 동일.
- 본보기 8개 조문의 기대 블록 해시 유지.
- 디버그 생성물과 릴리스 생성물의 바이트 동일.
- 변경된 선 30개 모두 해당 노드 원문에 근거 구절이 실제 존재함을 확인.

새로 생긴 `unparsed` 1건은 S1에서 요구한 정상적인 진단입니다.

```json
{
  "law_id": "010820",
  "file": "articles",
  "reason": "articles 폴더 없음"
}
```

남은 미해결 언급은 법률 제172조제1항의 `이 장` 1건입니다.

## 4\. 달라진 선 전체 목록

총 **19개 추가, 11개 제거**입니다. 변경 종류는 모두 `reference`입니다.

가독성을 위해 다음 ID 접두사를 축약했어요.

- `A#` \= `KR:act:010513:20261209#`
- `D#` \= `KR:decree:010817:20261209#`

**추가된 선 19개**

| from → to | 종류 | 원문 구절 |
|--------|--------|--------|
| `D#375-0 → A#172` | reference | 법 제172조부터 제174조까지 |
| `D#375-0 → A#174` | reference | 법 제172조부터 제174조까지 |
| `D#375-0 → A#176` | reference | 제176조 |
| `D#375-0 → A#178` | reference | 제178조 |
| `D#375-0 → A#178_2` | reference | 제178조의2 |
| `D#375-0 → A#180` | reference | 제180조 |
| `D#375-0 → A#180_2` | reference | 제180조의2부터 제180조의6까지 |
| `D#375-0 → A#180_6` | reference | 제180조의2부터 제180조의6까지 |
| `D#384-1 → A#172` | reference | 법 제172조부터 제174조까지 |
| `D#384-1 → A#174` | reference | 법 제172조부터 제174조까지 |
| `D#384-1 → A#176` | reference | 제176조 |
| `D#384-1 → A#178` | reference | 제178조 |
| `D#384-1 → A#178_2` | reference | 제178조의2 |
| `D#384-1 → A#180` | reference | 제180조 |
| `D#384-1 → A#180_2` | reference | 제180조의2부터 제180조의6까지 |
| `D#384-1 → A#180_6` | reference | 제180조의2부터 제180조의6까지 |
| `D#387_2-1-13 → A#136` | reference | 제136조부터 제139조까지 |
| `D#387_2-1-13 → A#139` | reference | 제136조부터 제139조까지 |
| `D#387_2-1-13 → A#143` | reference | 제143조 |

**제거된 선 11개**

| from → to | 종류 | 원문 구절 |
|--------|--------|--------|
| `D#375-0 → D#176` | reference | 제176조 |
| `D#375-0 → D#178` | reference | 제178조 |
| `D#375-0 → D#178_2` | reference | 제178조의2 |
| `D#375-0 → D#180` | reference | 제180조 |
| `D#384-1 → D#176` | reference | 제176조 |
| `D#384-1 → D#178` | reference | 제178조 |
| `D#384-1 → D#178_2` | reference | 제178조의2 |
| `D#384-1 → D#180` | reference | 제180조 |
| `D#387_2-1 → D#387-2` | reference | 제387조제1항부터 제3항까지 |
| `D#387_2-1-13 → D#143` | reference | 제143조 |
| `D#387_2-4-10 → A#426_3-4` | reference | 법 제426조의3제3항부터 제5항까지 |

변경 원인은 다음 세 가지입니다.

- **범위 복원 10개\:** 종전에는 끝 조문이 없으면 범위 전체를 읽지 못했지만, 이제 확인된 자리와 명시된 양끝을 보존합니다.
- **법령 문맥 교정 9개\:** 범위를 읽은 후에도 법률을 참조하는 문맥이 유지되어, 시행령으로 잘못 연결되던 선 9개를 법률 참조로 교체했습니다.
- **추정 중간 자리 제거 2개\:** 사본에서 존재를 확인하지 못하고 원문에도 직접 명시되지 않은 중간 항을 숫자만으로 생성하던 동작을 제거했습니다.

추가된 선 중 제172조로 향하는 2개만 `resolved=true`이며, 나머지 17개는 `resolved=false`입니다. 제거된 선은 모두 `resolved=false`였습니다.

## 5\. 규격 해석 및 제한 사항

- R1: 폴더명이 `<mst>_<ef_yd>` 형식이면 폴더 시행일과 `law_info.json` 시행일을 모두 대조합니다. 일반 이름으로 복사한 사본은 `law_info.json` 시행일을 기준으로 삼습니다.
- R2: 조문 자체를 식별할 수 없는 응답은 노드를 생성하지 않습니다. 정상적으로 식별된 조문의 하위 항목만 손상된 경우에는 기존 부분 파싱 정책을 유지합니다.
- R5: 존재가 확인된 같은 깊이의 자리를 펼치며, 확인하지 못한 중간 번호를 추정하지 않습니다. 명시된 양끝은 대상 노드가 없어도 미해결 선으로 보존합니다.
- R7: 상대·절대 경로, `.`·`..`, Windows 대소문자 및 확장 경로 접두사를 정규화합니다. 정션·하드링크 등 물리적으로 동일한 파일의 별칭까지 판별하는 검사는 이번 범위에 포함하지 않았습니다.
- R8: 진단 종류 필드는 `kind`, `meta.json`의 진단 수 필드는 `diagnostics`로 정했습니다.
- R9: 동일 조문 쌍에 여러 위임 선이 있으면 유효한 선이 하나라도 존재할 때 `match`로 집계합니다. 법령ID가 없는 결과 없음 응답은 비교할 쌍이 없는 응답으로 처리합니다.
- Crosscheck의 `text_diff=5`는 기존 Markdown 기반 그래프와 JSON 사본 기반 그래프 사이의 차이입니다. 이번 수정 전후 `graph.lawgokr.json`의 노드 변경은 0건입니다.

## 6\. 변경 파일

```text
M  slice/parser/src/compare.rs
M  slice/parser/src/main.rs
M  slice/parser/src/output.rs
M  slice/parser/src/references.rs
M  slice/parser/src/snapshot.rs
M  slice/parser/tests/snapshot.rs
A  slice/parser/tests/review_fix1.rs
M  slice/graph.lawgokr.json
```

지정 범위 밖의 추적 파일 변경 없음. 크레이트 추가 없음. 기존 파일 삭제 없음. 외부 법령 서버 호출 없음. Git commit·push 없음.

**상태 기계 없음.**