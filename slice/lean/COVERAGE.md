# 조문 자리와 Lean 표현의 대응 (시범 조각)

범위: 「자본시장과 금융투자업에 관한 법률」 제172조(법령ID 010513, MST 289411)와 같은 법 시행령 제194조~제199조(법령ID 010817, MST 292487). 시행일은 모두 2026-12-09.
센 방법: `SCOPE_Art_172.tsv`의 53개 노드(조 노드 제외, 삭제 자리 포함)와 `sources/Art_172.sources.json` schema 2의 `slots`를 대조. 각 자리의 상태는 한 가지로 센다.

| 상태 | 개수 |
|---|---:|
| `direct` | 19 |
| `fact_input` | 20 |
| `computed_input` | 4 |
| `open_predicate` | 3 |
| `value` | 4 |
| `unlinked` | 2 |
| `deleted` | 1 |
| 합계 | 53 |

## unlinked·open_predicate 자리

| 노드 | 상태 | 이유 |
|---|---|---|
| `KR:decree:010817:20261209#195-2-2` | `unlinked` | 증권선물위원회가 정하여 고시하는 지분증권 환산 방법의 고시 원문이 사본에 없음. |
| `KR:decree:010817:20261209#195-6` | `unlinked` | 단기매매차익 계산의 구체적인 기준·방법 및 세부사항의 고시 원문이 사본에 없음. |
| `KR:decree:010817:20261209#197-0` | `open_predicate` | 「지체 없이」의 시간 기준이 원문에 없어 충족 여부를 입력으로 받음. 공시 항목의 결합은 disclosureRequirements에 둠. |
| `KR:decree:010817:20261209#198-0-1` | `open_predicate` | 「불가피하게」의 기준을 정하지 않고 법령에 따른 불가피성 여부를 입력으로 받음. |
| `KR:decree:010817:20261209#198-0-13` | `open_predicate` | 「미공개중요정보를 이용할 염려가 없는」 기준 및 증권선물위원회의 인정 여부를 각각 입력으로 받음. |

## 부분만 옮겨졌던 다섯 항목

| 자리 | 대응 및 남은 입력 |
|---|---|
| 법 제172조제1항 후단 | `calculatedProfit`으로 산정 연결. 반환절차 세부 원문은 사본에 없음. |
| 법 제172조제2항 전단 | `shareholderDemand` 추가, `shareholderSubrogation`에서 호출. 주주 지위·청구 기초·요구 도달 및 기간은 입력. |
| 법 제172조제7항·시행령 제199조 | `dealerClaimRequirements`가 제1항 함수, `dealerShareholderDemand`·`dealerShareholderSubrogation`이 제2항 함수를 호출. 기간 계산은 입력. 제198조제3호·제4호 외의 준용 범위는 별도 판단하지 않음. |
| 시행령 제195조 | 같은 종류 다른 종목의 가격 선택과 대응 쌍의 이익 합산을 추가. 시기순 거래 대응·잔여 수량·초일 산입 및 고시 환산 결과는 입력. |
| 시행령 제198조 | `ExceptionFacts`의 호별 사실과 `exceptionCaseHolds`를 `excludedBy198`에 연결. 제10호와 제13호의 두 조건을 각각 입력. |
