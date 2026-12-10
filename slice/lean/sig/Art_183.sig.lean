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

-- nodes: KR:act:010513:20261209#183-1
def kindMark (kind : FundKind) : String :=
  match kind with
  | .securities => "증권"
  | .realEstate => "부동산"
  | .specialAssets => "특별자산"
  | .mixedAssets => "혼합자산"
  | .shortTermFinance => "단기금융"
  | .corporateGrowth => "기업성장"

-- nodes: KR:act:010513:20261209#183-1
def kindMarkDutyMet (isCollectiveInvestmentScheme : Bool) (kind : FundKind) (marksUsedInTradeNameOrName : List String) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#183-2
def reservedNames : List String :=
  ["집합투자", "간접투자", "투자신탁", "투자회사", "투자유한회사", "투자합자회사", "기관전용 사모집합투자기구", "투자유한책임회사", "투자합자조합", "투자익명조합"]

-- nodes: KR:act:010513:20261209#183-2
def reservedOrSimilarNameUsed (nameUsed : String) (similarNameUsed : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#183-2
def restrictedNameUseProhibited (isCollectiveInvestmentSchemeUnderAct isCollectiveInvestmentManager isArticle6Paragraph5Item1Entity : Bool) (nameUsed : String) (similarNameUsed : Bool) : Bool :=
  BODY

end KR.Act_010513.Art_183
