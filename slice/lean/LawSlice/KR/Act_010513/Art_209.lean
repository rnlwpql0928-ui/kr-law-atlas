/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=209 block_sha256=68db64cdc2fa421939f29468eb0ed70be659b54c1c1d9b4ddab357ebc1a18dad
투자유한회사의 법인이사(제1항)와 제198조 준용(제2항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_209

open LawSlice

def requiredNumberOfDirectorsThatAreCollectiveInvestmentBusinessEntities : Nat := 1

example : requiredNumberOfDirectorsThatAreCollectiveInvestmentBusinessEntities = 1 := by decide

def directorThatIsCollectiveInvestmentBusinessEntityCountMet (numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities : Nat) : Bool :=
  decide (numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities = requiredNumberOfDirectorsThatAreCollectiveInvestmentBusinessEntities)

example : directorThatIsCollectiveInvestmentBusinessEntityCountMet 1 = true := by decide
example : directorThatIsCollectiveInvestmentBusinessEntityCountMet 2 = false := by decide
example : directorThatIsCollectiveInvestmentBusinessEntityCountMet 0 = false := by decide

structure CorporateDirectorFacts where
  investmentLlc : Bool
  oneDirectorThatIsCollectiveInvestmentBusinessEntityPlaced : Bool

def corporateDirectorPlacementSatisfied (f : CorporateDirectorFacts) : Bool :=
  !f.investmentLlc || f.oneDirectorThatIsCollectiveInvestmentBusinessEntityPlaced

example : corporateDirectorPlacementSatisfied ⟨true, true⟩ = true := by decide
example : corporateDirectorPlacementSatisfied ⟨false, false⟩ = true := by decide
example : corporateDirectorPlacementSatisfied ⟨true, false⟩ = false := by decide

structure IncorporatedArticle198Facts where
  corporateDirectorOfInvestmentLlc : Bool
  article198Paras1And4And5SatisfiedForCorporateDirectorOfInvestmentLlcWithSubstitutedTerms : Bool

def incorporatedArticle198Satisfied (f : IncorporatedArticle198Facts) : Bool :=
  !f.corporateDirectorOfInvestmentLlc ||
  f.article198Paras1And4And5SatisfiedForCorporateDirectorOfInvestmentLlcWithSubstitutedTerms

example : incorporatedArticle198Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle198Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle198Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_209
