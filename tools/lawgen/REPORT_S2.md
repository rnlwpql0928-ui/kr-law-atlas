# S2 구현 및 검증 보고

## 산출물과 재현 방법

- `src/references.rs`: 깊이 쪽 참조 문법을 출처 주석과 함께 이식·확장. 명시·상대·나열·범위 참조, 약칭·외부 법령명, 위임과 준용, 옛 판·별표/별지 등 제외 대상, UTF-8 바이트 범위.
- `src/graph.rs`: 수집된 웹 본문 인벤토리와 전체 목록을 두 번 순회하여 참조를 해석. 법령별 노드·선·미해결·진단·메타, 전체 목록 출력.
- `src/check.rs`: 커널 Evidence와 같은 구조 판정, 번호 검사, 원문과 SHA-256 기반 결함 식별자, 합본 및 요약.
- `src/lean.rs`: S(400조), Index, R(1500참조), F, 루트 import와 manifest 생성. 커널 사본은 원문 그대로 유지. R/F는 필요한 S 모듈을 가져온다. `--laws`는 루트 import 선택에만 적용하여 교차 참조의 의존 구조를 유지한다.
- `src/parse.rs`, `src/compare.rs`: 이동 조, 범위 삭제, 세목의 하위 표시, C·S 대조를 보강. S1 수집기의 실제 목록 응답 수정과 시험 유지.
- `tests/s2.rs`, `tests/parse.rs`, 모듈 단위 시험, `SPEC.md`, `scripts/pilot_s2.py`, `out_s1/compare_*`, `out_s2/`.

```powershell
cargo build
target/debug/lawgen.exe graph --corpus fixtures --list fixtures/laws_all.jsonl --out out_s2/graph
target/debug/lawgen.exe check --graph out_s2/graph --out out_s2/check
target/debug/lawgen.exe lean --graph out_s2/graph --check out_s2/check --out out_s2/lean
python scripts/pilot_s2.py
```

마지막 스크립트는 위 세 명령을 독립 출력 루트 두 곳에 실행하고, 상대 경로별 SHA-256을 비교하며, 깊이 선 대조와 S1 엄격 대조를 다시 생성하고, 지정한 v4.35.0 lake.exe로 빌드한다. 입력 fixture는 읽기 전용으로 사용했다. 격리 사본 밖의 프로젝트 수정과 git commit/push는 하지 않았다. 독립 워커 4개는 채팅 연결 기동에 실패하여 구현과 검증을 한 작업자가 수행했다.

## 실행 검사

| 명령 | 종료 코드 | 결과 |
|---|---:|---|
| cargo fmt --check | 0 | 최종 소스 |
| cargo clippy --all-targets -- -D warnings | 0 | 최종 소스 |
| cargo test | 0 | 31개 통과(라이브러리 13, CLI 1, 수집 7, 대조 2, 파서 7, S2 통합 1) |
| cargo build | 0 | 시범 실행에 사용한 바이너리 |

`src`에서 금지된 unwrap/expect/todo/unimplemented/panic 호출 검색 결과 없음. 생성된 LawKr/Laws 및 LawKr.lean에서 금지된 증명 우회 키워드 검색 결과 없음. `lean_manifest.json`에 기록된 105개 파일의 실제 SHA-256과 핵심 네 Lean 파일의 원본 바이트 일치를 별도로 확인했다.

S1 엄격 대조(노드 기준 C/S, 블록 별도):

| 법령ID | C | S | 노드 other | 블록 other | 웹에만(세목 제외) | 깊이에만 | 웹 세목 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 010513 | 16 | 0 | 0 | 0 | 0 | 0 | 0 |
| 010817 | 11 | 25 | 0 | 0 | 0 | 0 | 77 |
| 010820 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

C 27건·S 25건을 새 비교 갈래로 설명했다. 기존 비교 외 정본 글을 정규화하지 않는다. 이동 조의 빈 항0은 생성하지 않고, 세목 아래 가)·나)는 그 부모를 보존한다.

## 시범 20법령

목록 5,254행에서 실제 웹 20판을 대상으로 조 4,293개, 노드 32,473개, 선 38,278개를 생성했다. 선 종류는 reference 16,508, external_reference 15,568, delegation 3,641, junyong 2,561이다.

| 검사 분류 | 수 |
|---|---:|
| 건전 참조 | 24,811 |
| 결함이 있는 참조선 | 320 |
| 미해결 | 13,147 |
| 합계 | 38,278 |
| 중복 증거를 합친 결함 후보 | 307 |

그래프 단계 미해결 9,165건에 검사 단계의 law_level 3,982건을 더했다. 미해결 이유:

| 이유 | 수 |
|---|---:|
| not_fetched | 7,255 |
| law_level | 3,982 |
| outside_corpus | 1,580 |
| name_unknown | 162 |
| ambiguous | 112 |
| old_version | 56 |
| not_yet | 0 |

| 결함 종류 | Evidence | 수 |
|---|---|---:|
| danglingRef | noArticle | 25 |
| danglingRef | missing | 110 |
| wrongLevel | levelSlip | 111 |
| refToInactive | inactive | 61 |
| duplicateDesignation | duplicate / dupArticle | 0 |
| designationGap | gap / artGap | 0 |

번호 결함 양성/음성은 합성 입력에서 시험했다. 증명할 수 없는 선두 번호 누락은 unproved_numbering.jsonl에 별도 보존하며 시범에서는 0건이었다.

재현성: 그래프 101개, 검사 5개, Lean 106개 파일의 상대 경로 및 SHA-256이 독립 재생성 결과와 모두 일치했다. Lean 빌드 캐시(.lake)와 lake-manifest.json은 생성 입력 비교에서 제외했다. `out_s2/determinism.json` 참조.

## 깊이 쪽 reference 선 대조

각 쪽의 kind=reference이며 to가 있는 선에서 (from,to)의 집합을 비교했다. 증거 글이 다른 동일 쌍과 반복 인용은 한 쌍으로 센다.

| 법령ID | 같음 | 우리만 | 깊이만 |
|---|---:|---:|---:|
| 010513 | 3,367 | 286 | 855 |
| 010817 | 2,673 | 172 | 2,401 |
| 010820 | 106 | 2 | 143 |
| 합계 | 6,146 | 460 | 3,399 |

`out_s2/depth_edges_compare.json` 및 `depth_edges_compare.tsv`(양쪽 각각 10개 예시). 깊이 쪽 reference에 포함되는 일부 교차 법령 인용은 새 그래프에서 external_reference로 분류하며, 준용·범위·문맥·세목 처리도 차이가 있다. 수치 전체가 단순 추출 오류 수는 아니지만, 전부 설명하거나 두 파서의 참조 집합 동등성을 입증하지는 않았다.

## 결함 예시

다음은 실제 faults.jsonl의 후보 5개다. 증거는 생성된 구조에 대한 판정이며, 법률적 오류 확정은 아니다.

| 법령·자리 | 원문 | 대상·Evidence |
|---|---|---|
| 조세특례제한법 시행령 제7조제1항제1호 | 1. 제4조제2항에 따른 사업용자산 | 제4조, missing("2") |
| 자본시장과 금융투자업에 관한 법률 시행규칙 제11조제1호가목 | 가. 법 제22조제1호에 따른 은행 | 법 제22조, missing("0/1") |
| 자본시장과 금융투자업에 관한 법률 시행령 제345조제1항제2호 | 2. 제10조제3항제2호 및 제4호의2의 자 | 시행령 제10조, inactive("3/4_2") |
| 자본시장과 금융투자업에 관한 법률 시행규칙 제11조제1호마목 | 마. 금융투자업자(법 제22조에 따른 겸영금융투자업자는 제외한다) | 법 제22조, inactive("") |
| 조세특례제한법 시행규칙 제61조제1항제92호 | 92. 제46조의2제2호에 따른 배분한도 초과결손금계산서: 별지 제109호서식 | 제46조의2, levelSlip("0/2", "2") |

## Lean 및 남은 한계

- Lean v4.35.0 설치 확인. 초기 생성물과 최종 생성물 모두 lake build 종료 코드 0. 최종 시범 스크립트 전체 종료 코드도 0이며, 최종 빌드 기록은 out_s2/lean_build.log에 보존했다.
- 법령 노드만 가리키는 위임·법령명 인용은 현재 커널의 Ref/Loc가 요구하는 Sec를 구성할 수 없다. 그래프에는 보존하고 검사에서는 law_level로 분리했다. 실제 조문 참조만 R에 넣는다.
- 선두 번호가 누락되면 커널 gap/artGap 증거에 요구되는 실제 앞 이웃을 제시할 수 없다. 이러한 경우에는 증명 없는 별도 후보로 남긴다. 커널 정의를 임의 변경하지 않았다.
- Lean은 생성한 Sec/Loc/Ref/Fault의 구조적 성질을 검증한다. 한국어 문맥 해석, 데이터의 정본성·완전성, 실제 법률 해석까지 보증하지 않는다. 예를 들어 자본시장법 제300조의 ‘「상법」 중 주식회사에 관한 규정(제517조부터 제521조의2까지의 규정을 제외한다)’은 멀리 있는 외부 법령 문맥을 잘못 이어 자법 참조 후보를 만들 수 있다. 명시 인용 외의 문맥·인용문과 삭제 범위의 법적 취지는 후속 검수 대상이다. 시범 후보 307건 전체를 법률 오류로 확정하지 않는다.
- 전체 5,254법령의 본문 수집·검사 및 최대 모듈별 메모리 계측은 이 사본에서 실행하지 않았다. 400조/1500참조 단위 분할은 구현했으나 전체 말뭉치에서 1~2GB 상한을 실측 보증하지 않는다.
