# 검토 대기 건 화면 (`web/explorer`)

빌드가 없는 정적 화면입니다. `index.html`을 브라우저에서 바로 열면 됩니다(`file://`로도 열림). 외부 CDN·글꼴·스크립트는 쓰지 않습니다.

## 파일

| 파일 | 하는 일 |
|---|---|
| `index.html` | 화면 뼈대. `data/summary.js` → `data/faults.js` → `app.js` 순서로 `<script>` 읽기 |
| `app.js` | 머리 숫자, 갈래별·종류별 SVG 막대, 거르개, 법령별 목록, 주소 끝 `#id` 이동 |
| `style.css` | 시스템 글꼴, 밝은 바탕, 표 꼴 |
| `data/faults.json`, `data/faults.js` | 건 목록. `.js`는 같은 내용을 `window.LAW_FAULTS = [...]`로 감싼 것 |
| `data/summary.json`, `data/summary.js` | 요약. `.js`는 `window.LAW_SUMMARY = {...}` |

`fetch`는 `file://`에서 막히므로 화면은 `.js` 두 개만 읽습니다. `.json` 두 개는 같은 내용의 원본으로 함께 둡니다.

지금 `data/`에 있는 것은 현행 중앙 법령 전수 실행 결과(`sample: false`, 법령 `5,254`개, 검토 대기 건 `5,023`건 — 증명 `2,498`건·기계 `2,525`건, 확인된 정상 참조 `802,232`건, 기준일 `2026-12-13`, 법제처 공개 원문 링크 포함)입니다. 모든 행은 법률 결론이 아닌 중립적 「검토 대기 건」으로만 표시됩니다.

## 자료 꼴

### `faults.json` — 배열, 한 칸이 한 건

| 칸 | 꼴 | 뜻 |
|---|---|---|
| `id` | 문자열 | 안정된 id. 주소 끝 `#id`로 바로 감 |
| `family` | `reference`·`numbering`·`wording`·`logic`·`outdated` | 갈래 |
| `kind` | `danglingRef` 등 10가지 | 종류 |
| `method` | `proof`·`machine` | 아는 방법 |
| `law_id`, `law_name` | 문자열 | 건이 있는 법령 |
| `law_kind` | `헌법`·`법률`·`대통령령`·`총리령`·`부령` | 위계(그 밖의 값은 그대로 보이고 거르개에 덧붙음) |
| `site`, `site_label` | 문자열 | 건 글이 있는 자리, 화면용 이름(예 `제12조제3항제2호`) |
| `target`, `target_label` | 문자열 또는 `null` | 가리키는 곳(없으면 `—`) |
| `evidence`, `evidence_args` | 문자열, 객체 | 증거 꼴과 값(화면에는 싣지 않음) |
| `words` | 문자열 | 원문 그대로의 인용 |
| `matched` | `{text, start, end}` 또는 `null` | 강조할 부분. `start`·`end`는 `words` 안 위치(JS 문자열 첨자, UTF-16) |
| `source_url` | 문자열 | 원문 주소. `http`·`https`만 링크로 씀 |
| `fetched_at` | 문자열 | 원문 받은 때 |
| `sample` | 참·거짓(선택) | 표본이면 `true`. 머리에 표본 안내가 뜸 |

`matched`의 `words.slice(start, end)`가 `text`와 다르면 `words`에서 `text`를 찾아 강조하고, 못 찾으면 강조 없이 보입니다.

### `summary.json` — 객체

`generated_at`, `as_of`(기준일), `fetched_on`(원문 받은 날), `laws`, `articles`, `places`, `refs_total`, `refs_ok`, `unresolved_by_reason`(사유 → 수), `by_family`(갈래 → `{total, proof, machine}`, `logic`이 0건이면 「이번 실행에서 만들지 않음」), `by_kind`(종류 → `{family, total, proof, machine}`), `top_laws`(`[{law_id, law_name, count}]`), `sample`(선택).

막대 두 개는 `by_family`·`by_kind`로 그립니다(전체 자료 기준). 두 칸이 없으면 건 목록에서 직접 셉니다. 목록과 목록 위 건수는 모든 거르개를 적용한 값입니다.

## 실제 자료로 바꾸는 법

1. `data/faults.json`, `data/summary.json`을 실제 결과로 덮어씁니다(위 꼴, `sample` 칸은 빼거나 `false`).
2. 이 폴더에서 다음을 돌려 `.js` 두 개를 다시 만듭니다.

```
node -e "const fs=require('fs');for(const [n,v] of [['faults','LAW_FAULTS'],['summary','LAW_SUMMARY']]){const j=JSON.parse(fs.readFileSync('data/'+n+'.json','utf8'));fs.writeFileSync('data/'+n+'.js','window.'+v+' = '+JSON.stringify(j)+';\n')}"
```

## 크기와 쪽 나누기

처음에는 머리·막대·접힌 법령 줄(한 쪽 50개)만 그립니다. 법령을 펼칠 때 그 법령의 건만 그리고, 건도 50개씩 쪽을 나눕니다. 전수 자료(`5,254`개 법령·`5,023`건) 기준으로 쪽 나누기와 거르개 동작을 헤드리스 브라우저에서 확인했습니다.
