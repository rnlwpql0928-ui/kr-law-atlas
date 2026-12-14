# lawgen S1·S2 규격

중앙 법령 웹 본문(넓이 층)과 MCP 조문·체계도 수집, 참조 그래프·구조 판정·Lean 증명 자료를 만든다. 입력 사본은 읽기 전용이다.

## 웹 정본 글

- 한 줄 글 = 그 <p>의 태그를 걷고 HTML 엔터티를 풀고, 그림은 [그림:{flSeq}]로 바꾸고, 공백류(ASCII 공백·탭·줄바꿈·U+00A0)의 연속을 공백 하나로 줄이고 앞뒤를 자른 것. 따옴표·가운뎃점·개정 표시 글자는 **바꾸지 않는다**.
- 머리 줄에 첫 항이 붙어 있으면(제목 괄호 뒤 첫 글자가 ①… 원문자) 머리 줄은 「제N조(제목)」까지, 나머지는 항 1의 글로 가른다. 항이 없는 조는 머리 줄이 글 전체(「제N조(제목) 글…」).
- 조문 블록 글 = 머리 줄, 그다음 문서 순서대로 항·호·목·세목 글(빈 항 자리표시 줄은 건너뜀), LF로 잇고 끝 줄바꿈 없음. [본조신설 …]·[제목개정 …]·[종전 …] 같은 대괄호 주석 줄은 블록 글에 넣지 않고 조문 notes에 담는다(MCP 참고자료와 같은 자리).
- block_sha256(조), text_sha256(노드 한 줄) = SHA-256 소문자 16진수. 이 해시에는 web_ 이름을 붙여 MCP 해시와 섞이지 않게 해라: 칸 이름 web_block_sha256·web_text_sha256.

## 구조

- 법령 ID는 KR:{const|act|decree|rule}:{법령ID}:{시행일}. 헌법 const, 법률 act, 대통령령 decree, 총리령·부령 rule.
- 조 #N 또는 #N_M, 항/호/목/세목은 -번호; 호 3의2는 3_2. 목은 가~하, 거~허 등의 표시 순번이다. 중복 표시는 ~2, ~3을 붙이고 진단한다.
- 조 노드 text는 웹 정본 머리 줄, 항 0은 제목·조번호를 뺀 본문 부분이다. 항 0의 호는 그 아래에 둔다. 법령 노드 text는 빈 문자열이며 법령명은 label에 넣는다. chars는 유니코드 스칼라 개수이다. source.file은 입력 HTML의 파일명이며 source.p_index는 문서의 p 시작 태그 순번(1부터, 법령 노드 0)이다.
- 줄 앞 표식을 우선하고 클래스 불일치·미해석·부모 누락은 진단한다. 미해석 본문 줄은 블록 글 및 진단에 보존한다. 부칙·편장절 제목은 별도 JSONL, 본문 노드 아님.
- 링크 인자와 그림 번호는 원문 텍스트와 별도 기록한다. 모든 노드 JSONL은 ID 사전순, 다른 줄 자료는 문서 순서. meta에는 실행 시각이 없고 파일명만 사용하여 반복 결과가 같다.

## CLI

    lawgen parse --html FILE --kind 법률 --mst M --ef-yd YYYYMMDD --out DIR
    lawgen compare-mcp --html FILE --kind 법률 --mst M --ef-yd YYYYMMDD --mcp-dir DIR --graph FILE --out DIR
    lawgen list --out DIR [--queries 법,령,규칙,규정,직제,헌법,…] [--delay-ms 1100]
    lawgen fetch-web --list FILE --out DIR [--delay-ms 1100] [--timeout-s 240] [--max N]
    lawgen fetch-hier --list FILE --out DIR [--delay-ms 1100]
    lawgen verify --dir DIR
    lawgen graph --corpus DIR --list FILE --out DIR
    lawgen check --graph DIR --out DIR
    lawgen lean --graph DIR --check DIR --out DIR [--laws ID,ID,…] [--chunk-arts 400] [--chunk-refs 1500]

대조 시 조 노드의 웹 머리 글을 MCP JSON 본문과 대조한다(깊이 그래프의 조 text는 빈 문자열). 다른 노드는 깊이 그래프의 text와 직접 대조한다. MCP 블록은 본문·항·호·목으로 다시 조립하여 기존 깊이 해시와도 대조한다. Q(곡선 따옴표), D(개정 등 꺾쇠 안 날짜), W(공백), I(그림 표식), N(주석 표식)은 오직 비교에만 적용한다. TSV에서 탭·줄바꿈·역슬래시는 가역 이스케이프한다. ID 차이는 별도 집계한다.

## 수집기

- 법제처 이외 서버를 호출하지 않는 단일 동기 HTTP 전송. MCP tools/call JSON-RPC, Content-Type: application/json, Accept: application/json, text/event-stream. 웹 요청은 lsInfoR.do의 lsiSeq·efYd로 고정한다.
- 기본 1100ms, 1000 미만 거절. 요청 시작 간격을 단조 시계로 재고, 시간 제한·연결 실패·5xx에 첫 시도 뒤 5/15/45초 대기하여 최대 세 번 재시도한다. 403·429·차단/과다 요청/captcha 표시는 즉시 종료 3; 다른 대상 세 개 연속 실패도 3. invalid 본문은 보관하지 않고 장부에 기록한다.
- 출력 루트 OS 잠금, ledger.jsonl 덧붙이기, state.json 임시 파일/rename. 원문은 받은 바이트 그대로 원자적으로 게시한다. 게시 전 pending 원장 기록을 상태에 보존하며, 재시작은 파일과 SHA-256을 확인하고 필요한 장부 행을 복구한다. 임시 파일은 이름으로 소유권을 구분한다. 같은 판 파일의 SHA-256·크기와 최신 성공 장부가 같을 때 건너뛴다.
- list는 질의 순서를 고정하고 페이지 원문을 보관한다. 질의 결과는 (mst, ef_yd)로 합치고 서로 다른 시행일은 진단하며 유지한다. 목록에 법령구분 제한을 적용한다.
- fetch-web/hier는 입력 목록의 바이트 사본을 출력 루트 laws.jsonl에 고정한다. hier는 법률만 MST별 한 번 받는다. verify는 목록상 웹/체계도, 목록 원문(장부가 있는 경우)을 해시·크기와 대조하고 verify.json에 결과를 쓴다. verify 0=모두 받음, 1=누락/불일치. 중단은 3. 일반 인자·I/O 실패는 1.
- 표본에는 목록/체계도 API 원문과 조문 없는 법령 화면의 사례가 없어 해당 실제 응답 스키마는 실호출 전까지 미확인이다. 법령명 부분 검색의 합집합이 전 중앙 법령을 완전히 덮는지도 별도 확인해야 한다.

## 의존성

serde/serde_json(스키마·JSON-RPC), sha2(원문 해시), ureq 3 native-tls(기존 lawfetch와 같은 HTTP 방식). 추가 html-escape는 HTML5 이름/숫자 엔터티를 직접 불완전하게 구현하는 것을 피하기 위한 것으로, HTML 구조는 자체 토크나이저가 처리한다.

## S2 그래프와 검사

- 목록의 정확한 이름과 수집된 웹 판본으로 먼저 조·자리 목록을 만들고, 두 번째 순회에서 참조를 읽는다. 파일 경로는 법령ID/MST_시행일이다. 범위는 실제 번호 순서의 기존 가지번호를 포함한다. 원문 인용의 span은 UTF-8 바이트 반개구간이다. 조 머리에서는 제목만 읽어 항0과 중복되지 않게 한다.
- 같은 법령 안은 reference, 다른 법령은 external_reference, 준용은 junyong, 하위 법령으로 가는 위임은 delegation이다. 미수집 법령에는 MST와 시행일만 알 수 있으므로 target_law는 null이다. resolved는 해당 대상 노드가 있고 제외 사유가 없음을 뜻한다. 조·자리 누락도 선으로 보존하여 검사한다.
- C(원문자 16~50) 및 S(목 본문과 모든 자식 세목 합치기)는 대조 전용이다. 이동 조에는 status=moved와 빈 항0 제거를 적용한다. 범위 삭제는 삭제된 조 이름 각각을 만들고 진단한다. 세세목 가)는 세목 1)의 하위 경로로 둔다.
- check는 ok_refs.jsonl, faults.jsonl, unresolved.jsonl, check_summary.json을 쓴다. 커널 Evidence.gap/artGap의 실제 양쪽 이웃이 없는 처음 번호 누락은 unproved_numbering.jsonl에 별도 보존한다. 법령 자체로 향하는 위임·인용은 현 Loc 구조가 표현할 수 없어서 law_level로 분리한다.
- Lean 구조 조각은 커널만, R/F는 필요한 구조 조각만 가져온다. Index의 law.matches, R의 all Ref.ok, F의 all Fault.ok는 decide +kernel로 확인한다. --laws는 루트의 선택을 제한하되 외부 의존 구조를 포함한 생성물은 보존한다. 이 정리는 추출된 자료의 구조적 성질이며 자연어 파싱의 완전성과 법률 자체의 오류를 증명하지 않는다.

## S3 기계 결함·결과 파일·KrLaw 맞대기

    lawgen machine --graph DIR --corpus DIR --as-of YYYYMMDD --out DIR [--list FILE] [--old-names TSV]
    lawgen lean --graph DIR --check DIR --out DIR [--machine DIR] …
    lawgen results --check DIR --machine DIR --graph DIR --out DIR [--explorer DIR] [--fetch-log TSV] [--generated-at TIME]
    lawgen compare-krlaw --items TSV --results DIR --graph DIR --out DIR

- machine은 본문 노드(nodes.jsonl, 부칙은 들어 있지 않음)만 읽는다. 조 노드는 항 0과 글이 겹치므로 글 규칙에서 뺀다. 시행 중이 아닌 노드도 뺀다. `--list` 기본값은 `<corpus>/laws.jsonl`.
- 규칙과 증거: delegationGap/noImpl(법률의 위임 선마다, 하위 법령 모든 노드의 그 법률 조 인용 목록에 위임한 조가 없음; 하위 법령 없음은 unresolved `sub_missing`, 조 0개 하위 법령은 후보 아님), basisGap/noDelegWord(하위 법령 글이 「법 제N조(제M항)에서 "?○○령으로 정하」·「…에 따라 ○○령으로 정하」로 위임 말을 옮겼는데 상위 조(항) 아래 위임 선의 위임 말(대통령령·총리령·부령)에 없음; 상위 조를 못 푼 인용은 unresolved), missingList/noChildren(「다음 각 호」·「다음 각 목」인데 그 자리 아래 자리가 없음, 방법 proof), expired/pastDate(「YYYY년 M월 D일까지」, 공백 변형, 날짜 < as-of, 노드·날짜마다 한 건, matched는 앞뒤 40자 창과 hit), staleName/oldName(옛 이름 목록에 있고 지금 이름 목록에 없는 이름, 왼쪽 글자가 한글이면 아님, 오른쪽은 허용 꼬리나 한글 아닌 글자), figureSlip/figures(「N(한글 수)」·「한글 수(N)」 값이 다름).
- 지금 이름 목록 = 정부조직법 본문의 「○○을/를 둔다」·「○○장관」 앞 한글 이름과 「N. ○○부」 호(근거 노드 id를 current_names.jsonl에 남김) ∪ 목록의 소관부처.
- 방법은 증거 꼴이 정한다(noChildren은 proof, 나머지 기계 꼴은 machine). 결과의 `basis`는 proof→proved, machine→mechanical.
- machine 출력: faults.jsonl(법령 id 순, 그 안은 결함 id 순), unresolved.jsonl, current_names.jsonl, machine_summary.json.
- lean `--machine`: F.lean에 check 결함과 machine 결함을 함께 싣는다. noImpl의 인용 목록은 `citesN` 정의로 한 번만 쓴다.
- results: faults.csv(RFC 4180, CRLF, BOM 없음), faults.jsonl, by_family/{reference,numbering,wording,outdated}.jsonl, faults.sqlite(faults·laws·refs_summary, 색인 law_id·family·kind), laws.jsonl, refs_summary.jsonl, summary.json, manifest.json. 행은 id 순. `matched`의 start·end는 words 안 UTF-8 바이트 위치이고, 탐색 화면 자료(`--explorer`)에서만 UTF-16 위치로 바꾼다. 5만 건이 넘으면 faults.js만 evidence_args를 빼고 words를 500자로 자른다(`words_cut`). 등급은 쓰지 않는다.
- compare-krlaw: 열쇠는 인용 법령 이름(공백 무시)+인용 조, 대상 법령 이름+대상 조·항. 우리 쪽은 호·목을 떼어 조·항으로 줄인다. 그쪽 행에 항이 없으면 어느 항이든 맞음으로 본다. 옛 법 이름 행(src=outdated)은 그래프 못 푼 참조 중 `name_unknown`과 맞대고, 인용 행(final)은 결과 결함과 맞댄 뒤 못 맞으면 그래프 못 푼 참조와 맞댄다(`ours_unresolved`). 인용 법령이 우리 그래프에 없으면 `out_of_scope`. grade가 비었거나 excluded인 행은 음성 대조군으로 따로 센다.
