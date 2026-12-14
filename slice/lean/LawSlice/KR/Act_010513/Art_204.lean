/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=204 block_sha256=a58e344f4793951ba61019629d59dd7e85d024784de6fb31817649567d7e8a1b
@source law_id=010817 mst=292487 ef_yd=20261209 article=233_2 block_sha256=908921ed04a79bafa18b84c8209432bd1425a3a8010044dcd93089ed57da9e6a
법 제204조와 그 위임 조문(시행령 제233조의2).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_204

structure MergerMethodFacts where
  mergingEntityIsInvestmentCompany : Bool
  mergesByAbsorbingAnotherInvestmentCompanyWithSameCorporateDirectorAsThatInvestmentCompany : Bool

def mergerMethodPermitted (f : MergerMethodFacts) : Bool :=
  f.mergingEntityIsInvestmentCompany && f.mergesByAbsorbingAnotherInvestmentCompanyWithSameCorporateDirectorAsThatInvestmentCompany

example : mergerMethodPermitted ⟨true, true⟩ = true := by decide
example : mergerMethodPermitted ⟨true, false⟩ = false := by decide

def shareCapitalBalanceBelowFiftyEok (shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth : Nat) : Bool :=
  shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth < 5000000000

example : shareCapitalBalanceBelowFiftyEok 4999999999 = true := by decide
example : shareCapitalBalanceBelowFiftyEok 5000000000 = false := by decide

structure MergingInvestmentCompanyFacts where
  nonPrivateInvestmentCompany : Bool
  canAdditionallyRaiseInvestmentWhileExisting : Bool
  shareCapitalBalanceBelowFiftyEokOnDayOneYearAfterIncorporation : Bool
  shareCapitalBalanceContinuouslyBelowFiftyEokForOneMonthAfterOneYearFromIncorporation : Bool

def decree233_2SubitemA (c : MergingInvestmentCompanyFacts) : Bool :=
  c.nonPrivateInvestmentCompany && c.canAdditionallyRaiseInvestmentWhileExisting && c.shareCapitalBalanceBelowFiftyEokOnDayOneYearAfterIncorporation

example : decree233_2SubitemA ⟨true, true, true, false⟩ = true := by decide
example : decree233_2SubitemA ⟨true, false, true, false⟩ = false := by decide

def decree233_2SubitemB (c : MergingInvestmentCompanyFacts) : Bool :=
  c.nonPrivateInvestmentCompany && c.canAdditionallyRaiseInvestmentWhileExisting && c.shareCapitalBalanceContinuouslyBelowFiftyEokForOneMonthAfterOneYearFromIncorporation

example : decree233_2SubitemB ⟨true, true, false, true⟩ = true := by decide
example : decree233_2SubitemB ⟨false, true, false, true⟩ = false := by decide

def decree233_2Item1Company (c : MergingInvestmentCompanyFacts) : Bool :=
  decree233_2SubitemA c || decree233_2SubitemB c

example : decree233_2Item1Company ⟨true, true, true, false⟩ = true := by decide
example : decree233_2Item1Company ⟨true, true, false, true⟩ = true := by decide
example : decree233_2Item1Company ⟨true, true, false, false⟩ = false := by decide

structure SmallMergerExemptionFacts where
  investmentCompanyIntendsToMergeUnderAct204Paragraph1 : Bool
  sameCollectiveInvestmentVehicleTypeUnderAct229AmongThoseInvestmentCompanies : Bool
  similarInvestmentTargetAssetsEtcUnderCollectiveInvestmentRulesAmongThoseInvestmentCompanies : Bool
  obtainedFscConfirmationBeforeMergerOnMergerRatioAppropriateness : Bool
  obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters : Bool

def decree233_2ExemptionGround (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  f.investmentCompanyIntendsToMergeUnderAct204Paragraph1 && mergingCompanies.any decree233_2Item1Company && f.sameCollectiveInvestmentVehicleTypeUnderAct229AmongThoseInvestmentCompanies && f.similarInvestmentTargetAssetsEtcUnderCollectiveInvestmentRulesAmongThoseInvestmentCompanies

example : decree233_2ExemptionGround [⟨true, true, true, false⟩, ⟨false, false, false, false⟩] ⟨true, true, true, false, false⟩ = true := by decide
example : decree233_2ExemptionGround [⟨true, true, false, false⟩] ⟨true, true, true, true, true⟩ = false := by decide
example : decree233_2ExemptionGround [⟨true, true, true, false⟩] ⟨true, true, false, true, true⟩ = false := by decide

def decree233_2ConfirmationSatisfied (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  !(decree233_2ExemptionGround mergingCompanies f && mergingCompanies.any (fun c => !decree233_2Item1Company c)) || (f.obtainedFscConfirmationBeforeMergerOnMergerRatioAppropriateness && f.obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters)

example : decree233_2ConfirmationSatisfied [⟨true, true, true, false⟩] ⟨true, true, true, false, false⟩ = true := by decide
example : decree233_2ConfirmationSatisfied [⟨true, true, true, false⟩, ⟨false, false, false, false⟩] ⟨true, true, true, true, true⟩ = true := by decide
example : decree233_2ConfirmationSatisfied [⟨true, true, true, false⟩, ⟨false, false, false, false⟩] ⟨true, true, true, true, false⟩ = false := by decide
example : decree233_2ConfirmationSatisfied [⟨false, false, false, false⟩] ⟨true, true, true, false, false⟩ = true := by decide

def decree233_2ExemptionRequirements (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  decree233_2ExemptionGround mergingCompanies f && decree233_2ConfirmationSatisfied mergingCompanies f

example : decree233_2ExemptionRequirements [⟨true, true, true, false⟩] ⟨true, true, true, false, false⟩ = true := by decide
example : decree233_2ExemptionRequirements [⟨true, true, true, false⟩, ⟨false, false, false, false⟩] ⟨true, true, true, false, true⟩ = false := by decide

structure MergerResolutionFacts where
  investmentCompanyIntendsToMergeUnderParagraph1 : Bool
  obtainedShareholdersMeetingResolutionUnderArticle201Paragraph2Proviso : Bool

def mergerShareholderResolutionDutySatisfied (f : MergerResolutionFacts) (mergingCompanies : List MergingInvestmentCompanyFacts) (e : SmallMergerExemptionFacts) : Bool :=
  !f.investmentCompanyIntendsToMergeUnderParagraph1 || f.obtainedShareholdersMeetingResolutionUnderArticle201Paragraph2Proviso || decree233_2ExemptionRequirements mergingCompanies e

example : mergerShareholderResolutionDutySatisfied ⟨true, true⟩ [] ⟨false, false, false, false, false⟩ = true := by decide
example : mergerShareholderResolutionDutySatisfied ⟨true, false⟩ [⟨true, true, true, false⟩] ⟨true, true, true, false, false⟩ = true := by decide
example : mergerShareholderResolutionDutySatisfied ⟨false, false⟩ [] ⟨false, false, false, false, false⟩ = true := by decide
example : mergerShareholderResolutionDutySatisfied ⟨true, false⟩ [] ⟨true, true, true, true, true⟩ = false := by decide

end KR.Act_010513.Art_204
