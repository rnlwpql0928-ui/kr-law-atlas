import LawSlice.Basic

namespace KR.Act_010513.Art_211

structure IncorporatedArticle195Facts where
  amendmentOfArticlesOfIncorporationOfInvestmentLlc : Bool
  article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLlcWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#211-1
def incorporatedArticle195Satisfied (f : IncorporatedArticle195Facts) : Bool :=
  BODY

structure IncorporatedArticles202To204Facts where
  dissolutionLiquidationOrMergerOfInvestmentLlc : Bool
  article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms : Bool
  article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms : Bool
  article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#211-2
def incorporatedArticles202To204Satisfied (f : IncorporatedArticles202To204Facts) : Bool :=
  BODY

end KR.Act_010513.Art_211
