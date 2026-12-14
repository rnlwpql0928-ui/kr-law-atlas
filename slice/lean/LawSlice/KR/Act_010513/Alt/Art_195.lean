-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_195

namespace KR.Act_010513.Art_195.Alt

open LawSlice
open KR.Act_010513.Art_195

def decreeTypeChangeMatter (d : DecreeImportantMatterFacts) : Bool :=
  d.changesInvestmentCompanyTypeUnderAct229Classification &&
    !(d.conversionToOtherTypeOfInvestmentCompanyPlannedFromIncorporation &&
      d.thatConversionContentStatedInArticles)

-- nodes: KR:decree:010817:20261209#229-1-2_2

def decreeLimitChangeMatter (d : DecreeImportantMatterFacts) : Bool :=
  d.changesInvestmentLimitOnInvestmentTargetAssets &&
    d.thatLimitChangeDueToInvestmentActUnderDecree80_1_3_2Chapeau

-- nodes: KR:decree:010817:20261209#229-1

def decreeProvisoCase (d : DecreeImportantMatterFacts) : Bool :=
  d.noRiskOfHarmingBeneficiaryProtectionAndStableOperationOfInvestmentCompanyProperty &&
    d.caseNotifiedByFsc

-- nodes: KR:decree:010817:20261209#229-1 KR:decree:010817:20261209#229-1-1 KR:decree:010817:20261209#229-1-2 KR:decree:010817:20261209#229-1-2_2 KR:decree:010817:20261209#229-1-3 KR:decree:010817:20261209#229-1-4 KR:decree:010817:20261209#229-1-5

def decreeImportantMatter (d : DecreeImportantMatterFacts) : Bool :=
  if decreeProvisoCase d then
    d.extendsRedemptionPaymentDate || d.matterNotifiedByFsc
  else
    decreeTypeChangeMatter d || d.changesPrincipalInvestmentTargetAssets ||
      decreeLimitChangeMatter d || d.changesOpenEndCompanyUnderAct196_4ToFixedDurationNoRedemptionCompany ||
      d.extendsRedemptionPaymentDate || d.matterNotifiedByFsc

-- nodes: KR:act:010513:20261209#195-1-1 KR:act:010513:20261209#195-1-2 KR:act:010513:20261209#195-1-3 KR:act:010513:20261209#195-1-4

def shareholderMeetingMatter (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) : Bool :=
  m.raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc ||
    m.changesManagerOrTrustee ||
    (m.articlesFixedCompanyDurationOrDissolutionGround && m.changesThatDurationOrDissolutionGround) ||
    decreeImportantMatter d

-- nodes: KR:act:010513:20261209#195-1

def boardResolutionAmendmentPermitted (f : ArticlesAmendmentFacts) (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) : Bool :=
  f.isInvestmentCompany && f.boardResolutionToAmendArticles

-- nodes: KR:act:010513:20261209#195-1

def shareholderMeetingResolutionDutySatisfied (f : ArticlesAmendmentFacts) (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) (_n : NoResolutionAmendmentFacts) (_g : DecreeChangeGroundFacts) : Bool :=
  !(f.isInvestmentCompany && f.intendsToAmendArticlesMatterListedInItems) ||
    f.passedShareholderMeetingResolutionUnderAct201_2Main

-- nodes: KR:decree:010817:20261209#229-2-1 KR:decree:010817:20261209#229-2-1-1 KR:decree:010817:20261209#229-2-1-2

def decreeManagerChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  g.managerChangedByFscMeasureUnderAct420_3_1And2 ||
    g.managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8

-- nodes: KR:decree:010817:20261209#229-2-2 KR:decree:010817:20261209#229-2-2-1 KR:decree:010817:20261209#229-2-2-2 KR:decree:010817:20261209#229-2-2-3 KR:decree:010817:20261209#229-2-2-4

def decreeTrusteeChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  g.allInvestmentCompanyPropertyCustodyAndManagementContractTransferredByBusinessTransferEtc ||
    (g.partOfInvestmentCompanyPropertyCustodyAndManagementContractTransferred &&
      g.thatPartialTransferUnavoidableToComplyWithRelatedLawsIncludingAct184_4AndAct246_1) ||
    g.trusteeChangedByFscMeasureUnderAct420_3_1And2 ||
    g.trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8

-- nodes: KR:decree:010817:20261209#229-2

def decreeChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  decreeManagerChangeGround g || decreeTrusteeChangeGround g

-- nodes: KR:act:010513:20261209#195-2 KR:decree:010817:20261209#229-2

def noResolutionAmendmentGround (f : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  f.managerOrTrusteeChangedDueToMergerSplitSplitMerger || decreeChangeGround g

-- nodes: KR:act:010513:20261209#195-2

def noResolutionAmendmentPermitted (f : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  f.isInvestmentCompany && noResolutionAmendmentGround f g

-- nodes: KR:act:010513:20261209#195-3

def amendmentDisclosureDutySatisfied (f : AmendmentDisclosureFacts) : Bool :=
  !(f.isInvestmentCompany && f.amendedArticlesUnderPara1OrPara2) ||
    f.disclosedThatAmendmentUsingWebsiteEtc

-- nodes: KR:act:010513:20261209#195-3

def provisoAmendmentShareholderNoticeDutySatisfied (f : AmendmentDisclosureFacts) : Bool :=
  !(f.isInvestmentCompany && f.amendedArticlesUnderPara1Proviso) ||
    f.notifiedThatAmendmentToShareholders

-- nodes: KR:act:010513:20261209#195-3

def amendmentDisclosureAndNoticeDutiesSatisfied (f : AmendmentDisclosureFacts) : Bool :=
  amendmentDisclosureDutySatisfied f && provisoAmendmentShareholderNoticeDutySatisfied f

end KR.Act_010513.Art_195.Alt
