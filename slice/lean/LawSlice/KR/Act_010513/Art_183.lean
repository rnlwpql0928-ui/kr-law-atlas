/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=183 block_sha256=5eb6ab72cf3f40700731990f9294f99dc645296eb93f665466765a4358887832
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_183

inductive FundKind where
  | securities
  | realEstate
  | specialAssets
  | mixedAssets
  | shortTermFinance
  | corporateGrowth
  deriving DecidableEq, Repr, Inhabited

def kindMark (kind : FundKind) : String :=
  match kind with
  | .securities => "증권"
  | .realEstate => "부동산"
  | .specialAssets => "특별자산"
  | .mixedAssets => "혼합자산"
  | .shortTermFinance => "단기금융"
  | .corporateGrowth => "기업성장"

def kindMarkDutyMet (isCollectiveInvestmentScheme : Bool) (kind : FundKind) (marksUsedInTradeNameOrName : List String) : Bool :=
  !isCollectiveInvestmentScheme || marksUsedInTradeNameOrName.contains (kindMark kind)

example : kindMarkDutyMet true .securities ["증권"] = true := by decide
example : kindMarkDutyMet true .securities [] = false := by decide
example : kindMarkDutyMet true .realEstate ["부동산"] = true := by decide
example : kindMarkDutyMet true .realEstate [] = false := by decide
example : kindMarkDutyMet true .specialAssets ["특별자산"] = true := by decide
example : kindMarkDutyMet true .specialAssets [] = false := by decide
example : kindMarkDutyMet true .mixedAssets ["혼합자산"] = true := by decide
example : kindMarkDutyMet true .mixedAssets [] = false := by decide
example : kindMarkDutyMet true .shortTermFinance ["단기금융"] = true := by decide
example : kindMarkDutyMet true .shortTermFinance [] = false := by decide
example : kindMarkDutyMet true .corporateGrowth ["기업성장"] = true := by decide
example : kindMarkDutyMet true .corporateGrowth [] = false := by decide
example : kindMarkDutyMet false .securities [] = true := by decide

def reservedNames : List String :=
  ["집합투자", "간접투자", "투자신탁", "투자회사", "투자유한회사", "투자합자회사", "기관전용 사모집합투자기구", "투자유한책임회사", "투자합자조합", "투자익명조합"]

def reservedOrSimilarNameUsed (nameUsed : String) (similarNameUsed : Bool) : Bool :=
  reservedNames.contains nameUsed || similarNameUsed

example : reservedOrSimilarNameUsed "집합투자" false = true := by decide
example : reservedOrSimilarNameUsed "간접투자" false = true := by decide
example : reservedOrSimilarNameUsed "투자신탁" false = true := by decide
example : reservedOrSimilarNameUsed "투자회사" false = true := by decide
example : reservedOrSimilarNameUsed "투자유한회사" false = true := by decide
example : reservedOrSimilarNameUsed "투자합자회사" false = true := by decide
example : reservedOrSimilarNameUsed "기관전용 사모집합투자기구" false = true := by decide
example : reservedOrSimilarNameUsed "투자유한책임회사" false = true := by decide
example : reservedOrSimilarNameUsed "투자합자조합" false = true := by decide
example : reservedOrSimilarNameUsed "투자익명조합" false = true := by decide
example : reservedOrSimilarNameUsed "다른 명칭" true = true := by decide
example : reservedOrSimilarNameUsed "다른 명칭" false = false := by decide

def restrictedNameUseProhibited (isCollectiveInvestmentSchemeUnderAct isCollectiveInvestmentManager isArticle6Paragraph5Item1Entity : Bool) (nameUsed : String) (similarNameUsed : Bool) : Bool :=
  !isCollectiveInvestmentSchemeUnderAct && !isCollectiveInvestmentManager &&
    !isArticle6Paragraph5Item1Entity && reservedOrSimilarNameUsed nameUsed similarNameUsed

example : restrictedNameUseProhibited false false false "투자신탁" false = true := by decide
example : restrictedNameUseProhibited false false false "다른 명칭" true = true := by decide
example : restrictedNameUseProhibited true false false "투자신탁" false = false := by decide
example : restrictedNameUseProhibited false true false "투자신탁" false = false := by decide
example : restrictedNameUseProhibited false false true "투자신탁" false = false := by decide
example : restrictedNameUseProhibited false false false "다른 명칭" false = false := by decide

end KR.Act_010513.Art_183
