/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=217_6 block_sha256=5c0e6b850628308f949e65ec114b2b5b1e78d470d1f35057e655bfefad61902d
투자유한책임회사의 정관변경(제195조 준용, 제1항)과 해산ㆍ청산 및 합병(제202조ㆍ제203조ㆍ제204조 준용, 제2항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_217_6

open LawSlice

structure IncorporatedArticle195Facts where
  amendmentOfArticlesOfIncorporationOfInvestmentLimitedLiabilityCompany : Bool
  article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms : Bool

def incorporatedArticle195Satisfied (f : IncorporatedArticle195Facts) : Bool :=
  !f.amendmentOfArticlesOfIncorporationOfInvestmentLimitedLiabilityCompany ||
  f.article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms

example : incorporatedArticle195Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle195Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle195Satisfied ⟨true, false⟩ = false := by decide

structure IncorporatedArticles202To204Facts where
  dissolutionLiquidationOrMergerOfInvestmentLimitedLiabilityCompany : Bool
  article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms : Bool
  article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms : Bool
  article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms : Bool

def incorporatedArticles202To204Satisfied (f : IncorporatedArticles202To204Facts) : Bool :=
  !f.dissolutionLiquidationOrMergerOfInvestmentLimitedLiabilityCompany ||
  (f.article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms &&
   f.article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms &&
   f.article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLimitedLiabilityCompanyWithSubstitutedTerms)

example : incorporatedArticles202To204Satisfied ⟨true, true, true, true⟩ = true := by decide
example : incorporatedArticles202To204Satisfied ⟨false, false, false, false⟩ = true := by decide
example : incorporatedArticles202To204Satisfied ⟨true, false, true, true⟩ = false := by decide
example : incorporatedArticles202To204Satisfied ⟨true, true, false, true⟩ = false := by decide
example : incorporatedArticles202To204Satisfied ⟨true, true, true, false⟩ = false := by decide

end KR.Act_010513.Art_217_6
