-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_204

namespace KR.Act_010513.Art_204.Alt

open LawSlice
open KR.Act_010513.Art_204

def mergerMethodPermitted (f : MergerMethodFacts) : Bool :=
  f.mergingEntityIsInvestmentCompany &&
    f.mergesByAbsorbingAnotherInvestmentCompanyWithSameCorporateDirectorAsThatInvestmentCompany

def shareCapitalBalanceBelowFiftyEok (shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth : Nat) : Bool :=
  decide (shareCapitalBalanceWonOfNonPrivateInvestmentCompanyAbleToRaiseAdditionalInvestmentWhileExistingAtFirstAnniversaryOrDuringFollowingMonth < 5000000000)

def decree233_2SubitemA (c : MergingInvestmentCompanyFacts) : Bool :=
  c.nonPrivateInvestmentCompany &&
    c.canAdditionallyRaiseInvestmentWhileExisting &&
    c.shareCapitalBalanceBelowFiftyEokOnDayOneYearAfterIncorporation

def decree233_2SubitemB (c : MergingInvestmentCompanyFacts) : Bool :=
  c.nonPrivateInvestmentCompany &&
    c.canAdditionallyRaiseInvestmentWhileExisting &&
    c.shareCapitalBalanceContinuouslyBelowFiftyEokForOneMonthAfterOneYearFromIncorporation

def decree233_2Item1Company (c : MergingInvestmentCompanyFacts) : Bool :=
  decree233_2SubitemA c || decree233_2SubitemB c

def decree233_2ExemptionGround (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  f.investmentCompanyIntendsToMergeUnderAct204Paragraph1 &&
    mergingCompanies.any decree233_2Item1Company &&
    f.sameCollectiveInvestmentVehicleTypeUnderAct229AmongThoseInvestmentCompanies &&
    f.similarInvestmentTargetAssetsEtcUnderCollectiveInvestmentRulesAmongThoseInvestmentCompanies

def decree233_2ConfirmationSatisfied (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  !(f.investmentCompanyIntendsToMergeUnderAct204Paragraph1 &&
      !(mergingCompanies.all decree233_2Item1Company)) ||
    (f.obtainedFscConfirmationBeforeMergerOnMergerRatioAppropriateness &&
      f.obtainedFscConfirmationBeforeMergerOnOtherFscNotifiedMatters)

def decree233_2ExemptionRequirements (mergingCompanies : List MergingInvestmentCompanyFacts) (f : SmallMergerExemptionFacts) : Bool :=
  decree233_2ExemptionGround mergingCompanies f &&
    decree233_2ConfirmationSatisfied mergingCompanies f

def mergerShareholderResolutionDutySatisfied (f : MergerResolutionFacts) (mergingCompanies : List MergingInvestmentCompanyFacts) (e : SmallMergerExemptionFacts) : Bool :=
  !(f.investmentCompanyIntendsToMergeUnderParagraph1 &&
      !(decree233_2ExemptionRequirements mergingCompanies e)) ||
    f.obtainedShareholdersMeetingResolutionUnderArticle201Paragraph2Proviso

end KR.Act_010513.Art_204.Alt
