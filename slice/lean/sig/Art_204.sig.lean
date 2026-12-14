import LawSlice.Basic

namespace KR.Act_010513.Art_204

structure MergerMethodFacts where
  mergingEntityIsInvestmentCompany : Bool
  mergesByAbsorbingAnotherInvestmentCompanyWithSameCorporateDirectorAsThatInvestmentCompany : Bool

-- nodes: KR:act:010513:20261209#204-1
def mergerMethodPermitted (f : MergerMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233_2-1-1-1 KR:decree:010817:20261209#233_2-1-1-2
def shareCapitalBalanceBelowFiftyEok (shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth : Nat) : Bool :=
  BODY

structure MergingInvestmentCompanyFacts where
  nonPrivateInvestmentCompany : Bool
  canAdditionallyRaiseInvestmentWhileExisting : Bool
  shareCapitalBalanceBelowFiftyEokOnDayOneYearAfterIncorporation : Bool
  shareCapitalBalanceContinuouslyBelowFiftyEokForOneMonthAfterOneYearFromIncorporation : Bool

-- nodes: KR:decree:010817:20261209#233_2-1-1-1
def decree233_2SubitemA (c : MergingInvestmentCompanyFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233_2-1-1-2 KR:decree:010817:20261209#233_2-1-1-1
def decree233_2SubitemB (c : MergingInvestmentCompanyFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233_2-1-1
def decree233_2Item1Company (c : MergingInvestmentCompanyFacts) : Bool :=
  BODY

structure SmallMergerExemptionFacts where
  investmentCompanyIntendsToMergeUnderAct204Paragraph1 : Bool
  sameCollectiveInvestmentVehicleTypeUnderAct229AmongThoseInvestmentCompanies : Bool
  similarInvestmentTargetAssetsEtcUnderCollectiveInvestmentRulesAmongThoseInvestmentCompanies : Bool
  obtainedFscConfirmationBeforeMergerOnMergerRatioAppropriateness : Bool
  obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters : Bool

-- nodes: KR:decree:010817:20261209#233_2-1 KR:decree:010817:20261209#233_2-1-1 KR:decree:010817:20261209#233_2-1-2 KR:decree:010817:20261209#233_2-1-3
def decree233_2ExemptionGround (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233_2-1
def decree233_2ConfirmationSatisfied (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233_2-1 KR:act:010513:20261209#204-2
def decree233_2ExemptionRequirements (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  BODY

structure MergerResolutionFacts where
  investmentCompanyIntendsToMergeUnderParagraph1 : Bool
  obtainedShareholdersMeetingResolutionUnderArticle201Paragraph2Proviso : Bool

-- nodes: KR:act:010513:20261209#204-2
def mergerShareholderResolutionDutySatisfied (f : MergerResolutionFacts) (mergingCompanies : List MergingInvestmentCompanyFacts) (e : SmallMergerExemptionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_204
