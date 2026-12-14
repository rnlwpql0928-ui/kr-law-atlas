/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=211 block_sha256=d0bf4cd25b566a0808e4b78c7036c2611a2fe83944ef35d308dad105a75e910a
투자유한회사의 정관변경(제195조 준용, 제1항)과 해산ㆍ청산 및 합병(제202조ㆍ제203조ㆍ제204조 준용, 제2항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_211

open LawSlice

structure IncorporatedArticle195Facts where
  amendmentOfArticlesOfIncorporationOfInvestmentLlc : Bool
  article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLlcWithSubstitutedTerms : Bool

def incorporatedArticle195Satisfied (f : IncorporatedArticle195Facts) : Bool :=
  !f.amendmentOfArticlesOfIncorporationOfInvestmentLlc ||
  f.article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLlcWithSubstitutedTerms

example : incorporatedArticle195Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle195Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle195Satisfied ⟨true, false⟩ = false := by decide

structure IncorporatedArticles202To204Facts where
  dissolutionLiquidationOrMergerOfInvestmentLlc : Bool
  article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms : Bool
  article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms : Bool
  article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms : Bool

def incorporatedArticles202To204Satisfied (f : IncorporatedArticles202To204Facts) : Bool :=
  !f.dissolutionLiquidationOrMergerOfInvestmentLlc ||
  (f.article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms &&
   f.article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms &&
   f.article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms)

example : incorporatedArticles202To204Satisfied ⟨true, true, true, true⟩ = true := by decide
example : incorporatedArticles202To204Satisfied ⟨false, false, false, false⟩ = true := by decide
example : incorporatedArticles202To204Satisfied ⟨true, false, true, true⟩ = false := by decide
example : incorporatedArticles202To204Satisfied ⟨true, true, false, true⟩ = false := by decide
example : incorporatedArticles202To204Satisfied ⟨true, true, true, false⟩ = false := by decide

end KR.Act_010513.Art_211
