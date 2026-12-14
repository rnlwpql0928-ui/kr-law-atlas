/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=216 block_sha256=f876dfbd0bad2e9e370e932130b609f7692748eaefad05a0bfca0c11dc683e92
투자합자회사의 정관변경(제195조 준용, 제1항), 지분증권(제208조 준용, 제2항), 해산ㆍ청산 및 합병(제202조ㆍ제203조ㆍ제204조 준용, 제3항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_216

open LawSlice

structure IncorporatedArticle195Facts where
  amendmentOfArticlesOfIncorporationOfInvestmentLimitedPartnership : Bool
  article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool

def incorporatedArticle195Satisfied (f : IncorporatedArticle195Facts) : Bool :=
  !f.amendmentOfArticlesOfIncorporationOfInvestmentLimitedPartnership ||
  f.article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLimitedPartnershipWithSubstitutedTerms

example : incorporatedArticle195Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle195Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle195Satisfied ⟨true, false⟩ = false := by decide

structure IncorporatedArticle208Facts where
  equitySecuritiesOfInvestmentLimitedPartnership : Bool
  article208SatisfiedForEquitySecuritiesOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool

def incorporatedArticle208Satisfied (f : IncorporatedArticle208Facts) : Bool :=
  !f.equitySecuritiesOfInvestmentLimitedPartnership ||
  f.article208SatisfiedForEquitySecuritiesOfInvestmentLimitedPartnershipWithSubstitutedTerms

example : incorporatedArticle208Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle208Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle208Satisfied ⟨true, false⟩ = false := by decide

structure IncorporatedArticles202To204Facts where
  dissolutionLiquidationOrMergerOfInvestmentLimitedPartnership : Bool
  article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool
  article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool
  article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool

def incorporatedArticles202To204Satisfied (f : IncorporatedArticles202To204Facts) : Bool :=
  !f.dissolutionLiquidationOrMergerOfInvestmentLimitedPartnership ||
  (f.article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedPartnershipWithSubstitutedTerms &&
   f.article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedPartnershipWithSubstitutedTerms &&
   f.article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedPartnershipWithSubstitutedTerms)

example : incorporatedArticles202To204Satisfied ⟨true, true, true, true⟩ = true := by decide
example : incorporatedArticles202To204Satisfied ⟨false, false, false, false⟩ = true := by decide
example : incorporatedArticles202To204Satisfied ⟨true, false, true, true⟩ = false := by decide
example : incorporatedArticles202To204Satisfied ⟨true, true, false, true⟩ = false := by decide
example : incorporatedArticles202To204Satisfied ⟨true, true, true, false⟩ = false := by decide

end KR.Act_010513.Art_216
