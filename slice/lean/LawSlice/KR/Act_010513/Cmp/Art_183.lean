import LawSlice.KR.Act_010513.Art_183
import LawSlice.KR.Act_010513.Alt.Art_183

namespace KR.Act_010513.Art_183.Cmp

-- Enumerate finite domains; sample only the functions whose input product exceeds the limit
-- or whose input type has no finite domain.
set_option maxRecDepth 4096
set_option maxHeartbeats 0

private def allBool : List Bool := [true, false]
private def allFundKind : List FundKind := [.securities, .realEstate, .specialAssets, .mixedAssets, .shortTermFinance, .corporateGrowth]

-- Include every literal in the linked text, empty/unrelated strings and affixed variants.
private def markSamples : List String := ["증권", "부동산", "특별자산", "혼합자산", "단기금융", "기업성장", "", "다른 명칭", "증권펀드", "부동산펀드", "특별자산펀드", "혼합자산펀드", "단기금융펀드", "기업성장펀드"]
private def nameSamples : List String := ["집합투자", "간접투자", "투자신탁", "투자회사", "투자유한회사", "투자합자회사", "기관전용 사모집합투자기구", "투자유한책임회사", "투자합자조합", "투자익명조합", "", "다른 명칭", "가집합투자", "집합투자펀드", "가간접투자", "간접투자펀드", "가투자신탁", "투자신탁펀드", "가투자회사", "투자회사펀드", "가투자유한회사", "투자유한회사펀드", "가투자합자회사", "투자합자회사펀드", "가기관전용 사모집합투자기구", "기관전용 사모집합투자기구펀드", "가투자유한책임회사", "투자유한책임회사펀드", "가투자합자조합", "투자합자조합펀드", "가투자익명조합", "투자익명조합펀드"]
private def markListSamples : List (List String) :=
  [[]] ++ markSamples.map (fun x => [x]) ++
    (markSamples.flatMap (fun x => markSamples.map (fun y => [x, y])))

private structure Stats where
  inputs : Nat := 0
  diff : Nat := 0
  samples : List String := []

private def addCase (s : Stats) (a b : Bool) (describe : Unit → String) : Stats :=
  if a == b then { s with inputs := s.inputs + 1 }
  else
    { inputs := s.inputs + 1
      diff := s.diff + 1
      samples := if s.diff < 5 then s.samples ++ [s!"A={a} B={b} input={describe ()}"] else s.samples }

private def printCase (name : String) (exhaustive : Bool) (s : Stats) : IO Unit := do
  IO.println s!"CMP {name} inputs={s.inputs} diff={s.diff} exhaustive={exhaustive}"
  for sample in s.samples do
    IO.println s!"DIFF {name} {sample}"

private def result1 : Stats := Id.run do
  let mut s : Stats := {}
  for isCollectiveInvestmentScheme in allBool do
    for kind in allFundKind do
      for marksUsedInTradeNameOrName in markListSamples do
        let aResult := KR.Act_010513.Art_183.kindMarkDutyMet isCollectiveInvestmentScheme kind marksUsedInTradeNameOrName
        let bResult := KR.Act_010513.Art_183.Alt.kindMarkDutyMet isCollectiveInvestmentScheme kind marksUsedInTradeNameOrName
        s := addCase s aResult bResult (fun _ =>
          "isCollectiveInvestmentScheme=" ++ toString isCollectiveInvestmentScheme ++
          ", kind=" ++ reprStr kind ++
          ", marksUsedInTradeNameOrName=" ++ reprStr marksUsedInTradeNameOrName)
  return s
#eval printCase "kindMarkDutyMet" false result1

private def result2 : Stats := Id.run do
  let mut s : Stats := {}
  for nameUsed in nameSamples do
    for similarNameUsed in allBool do
      let aResult := KR.Act_010513.Art_183.reservedOrSimilarNameUsed nameUsed similarNameUsed
      let bResult := KR.Act_010513.Art_183.Alt.reservedOrSimilarNameUsed nameUsed similarNameUsed
      s := addCase s aResult bResult (fun _ =>
        "nameUsed=" ++ reprStr nameUsed ++
        ", similarNameUsed=" ++ toString similarNameUsed)
  return s
#eval printCase "reservedOrSimilarNameUsed" false result2

private def result3 : Stats := Id.run do
  let mut s : Stats := {}
  for isCollectiveInvestmentSchemeUnderAct in allBool do
    for isCollectiveInvestmentManager in allBool do
      for isArticle6Paragraph5Item1Entity in allBool do
        for nameUsed in nameSamples do
          for similarNameUsed in allBool do
            let aResult := KR.Act_010513.Art_183.restrictedNameUseProhibited isCollectiveInvestmentSchemeUnderAct isCollectiveInvestmentManager isArticle6Paragraph5Item1Entity nameUsed similarNameUsed
            let bResult := KR.Act_010513.Art_183.Alt.restrictedNameUseProhibited isCollectiveInvestmentSchemeUnderAct isCollectiveInvestmentManager isArticle6Paragraph5Item1Entity nameUsed similarNameUsed
            s := addCase s aResult bResult (fun _ =>
              "isCollectiveInvestmentSchemeUnderAct=" ++ toString isCollectiveInvestmentSchemeUnderAct ++
              ", isCollectiveInvestmentManager=" ++ toString isCollectiveInvestmentManager ++
              ", isArticle6Paragraph5Item1Entity=" ++ toString isArticle6Paragraph5Item1Entity ++
              ", nameUsed=" ++ reprStr nameUsed ++
              ", similarNameUsed=" ++ toString similarNameUsed)
  return s
#eval printCase "restrictedNameUseProhibited" false result3

#eval IO.println s!"CMP_TOTAL functions=3 compared=3 skipped=0 with_diff={([result1, result2, result3].filter (fun s => s.diff > 0)).length}"

end KR.Act_010513.Art_183.Cmp

