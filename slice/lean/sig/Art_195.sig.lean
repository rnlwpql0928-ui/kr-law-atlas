import LawSlice.Basic

namespace KR.Act_010513.Art_195

structure DecreeImportantMatterFacts where
  changesInvestmentCompanyTypeUnderAct229Classification : Bool
  conversionToOtherTypeOfInvestmentCompanyPlannedFromIncorporation : Bool
  thatConversionContentStatedInArticles : Bool
  changesPrincipalInvestmentTargetAssets : Bool
  changesInvestmentLimitOnInvestmentTargetAssets : Bool
  thatLimitChangeDueToInvestmentActUnderDecree80_1_3_2Chapeau : Bool
  changesOpenEndCompanyUnderAct196_4ToFixedDurationNoRedemptionCompany : Bool
  extendsRedemptionPaymentDate : Bool
  matterNotifiedByFsc : Bool
  noRiskOfHarmingBeneficiaryProtectionAndStableOperationOfInvestmentCompanyProperty : Bool
  caseNotifiedByFsc : Bool

-- nodes: KR:decree:010817:20261209#229-1-1
def decreeTypeChangeMatter (d : DecreeImportantMatterFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#229-1-2_2
def decreeLimitChangeMatter (d : DecreeImportantMatterFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#229-1
def decreeProvisoCase (d : DecreeImportantMatterFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#229-1 KR:decree:010817:20261209#229-1-1 KR:decree:010817:20261209#229-1-2 KR:decree:010817:20261209#229-1-2_2 KR:decree:010817:20261209#229-1-3 KR:decree:010817:20261209#229-1-4 KR:decree:010817:20261209#229-1-5
def decreeImportantMatter (d : DecreeImportantMatterFacts) : Bool :=
  BODY

structure ShareholderMeetingMatterFacts where
  raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc : Bool
  changesManagerOrTrustee : Bool
  articlesFixedCompanyDurationOrDissolutionGround : Bool
  changesThatDurationOrDissolutionGround : Bool

-- nodes: KR:act:010513:20261209#195-1-1 KR:act:010513:20261209#195-1-2 KR:act:010513:20261209#195-1-3 KR:act:010513:20261209#195-1-4
def shareholderMeetingMatter (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) : Bool :=
  BODY

structure ArticlesAmendmentFacts where
  isInvestmentCompany : Bool
  boardResolutionToAmendArticles : Bool
  intendsToAmendArticlesMatterListedInItems : Bool
  passedShareholderMeetingResolutionUnderAct201_2Main : Bool

-- nodes: KR:act:010513:20261209#195-1
def boardResolutionAmendmentPermitted (f : ArticlesAmendmentFacts) (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#195-1 KR:act:010513:20261209#195-2
def shareholderMeetingResolutionDutySatisfied (f : ArticlesAmendmentFacts) (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) (n : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  BODY

structure DecreeChangeGroundFacts where
  managerChangedByFscMeasureUnderAct420_3_1And2 : Bool
  managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8 : Bool
  allInvestmentCompanyPropertyCustodyAndManagementContractTransferredByBusinessTransferEtc : Bool
  partOfInvestmentCompanyPropertyCustodyAndManagementContractTransferred : Bool
  thatPartialTransferUnavoidableToComplyWithRelatedLawsIncludingAct184_4AndAct246_1 : Bool
  trusteeChangedByFscMeasureUnderAct420_3_1And2 : Bool
  trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8 : Bool

-- nodes: KR:decree:010817:20261209#229-2-1 KR:decree:010817:20261209#229-2-1-1 KR:decree:010817:20261209#229-2-1-2
def decreeManagerChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#229-2-2 KR:decree:010817:20261209#229-2-2-1 KR:decree:010817:20261209#229-2-2-2 KR:decree:010817:20261209#229-2-2-3 KR:decree:010817:20261209#229-2-2-4
def decreeTrusteeChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#229-2
def decreeChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  BODY

structure NoResolutionAmendmentFacts where
  isInvestmentCompany : Bool
  managerOrTrusteeChangedDueToMergerSplitSplitMerger : Bool

-- nodes: KR:act:010513:20261209#195-2 KR:decree:010817:20261209#229-2
def noResolutionAmendmentGround (f : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#195-2
def noResolutionAmendmentPermitted (f : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  BODY

structure AmendmentDisclosureFacts where
  isInvestmentCompany : Bool
  amendedArticlesUnderPara1OrPara2 : Bool
  amendedArticlesUnderPara1Proviso : Bool
  disclosedThatAmendmentUsingWebsiteEtc : Bool
  notifiedThatAmendmentToShareholders : Bool

-- nodes: KR:act:010513:20261209#195-3
def amendmentDisclosureDutySatisfied (f : AmendmentDisclosureFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#195-3
def provisoAmendmentShareholderNoticeDutySatisfied (f : AmendmentDisclosureFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#195-3
def amendmentDisclosureAndNoticeDutiesSatisfied (f : AmendmentDisclosureFacts) : Bool :=
  BODY

end KR.Act_010513.Art_195
