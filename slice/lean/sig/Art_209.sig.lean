import LawSlice.Basic

namespace KR.Act_010513.Art_209

-- nodes: KR:act:010513:20261209#209-1
def requiredNumberOfDirectorsThatAreCollectiveInvestmentBusinessEntities : Nat := 1

-- nodes: KR:act:010513:20261209#209-1
def directorThatIsCollectiveInvestmentBusinessEntityCountMet (numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities : Nat) : Bool :=
  BODY

structure CorporateDirectorFacts where
  investmentLlc : Bool
  oneDirectorThatIsCollectiveInvestmentBusinessEntityPlaced : Bool

-- nodes: KR:act:010513:20261209#209-1
def corporateDirectorPlacementSatisfied (f : CorporateDirectorFacts) : Bool :=
  BODY

structure IncorporatedArticle198Facts where
  corporateDirectorOfInvestmentLlc : Bool
  article198Paras1And4And5SatisfiedForCorporateDirectorOfInvestmentLlcWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#209-2
def incorporatedArticle198Satisfied (f : IncorporatedArticle198Facts) : Bool :=
  BODY

end KR.Act_010513.Art_209
