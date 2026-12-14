-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_211

namespace KR.Act_010513.Art_211.Alt

open LawSlice
open KR.Act_010513.Art_211

def incorporatedArticle195Satisfied (f : IncorporatedArticle195Facts) : Bool :=
  !f.amendmentOfArticlesOfIncorporationOfInvestmentLlc ||
    f.article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLlcWithSubstitutedTerms

def incorporatedArticles202To204Satisfied (f : IncorporatedArticles202To204Facts) : Bool :=
  !f.dissolutionLiquidationOrMergerOfInvestmentLlc ||
    (f.article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms &&
     f.article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms &&
     f.article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms)

end KR.Act_010513.Art_211.Alt
