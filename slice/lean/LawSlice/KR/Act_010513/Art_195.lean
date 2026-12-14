/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=195 block_sha256=47c6855ef67985b6ebe6f6c50568f9b3876218af66497566f1c3325bf6285d1e
@source law_id=010817 mst=292487 ef_yd=20261209 article=229 block_sha256=c089e35700ba8e7418722adbf914bfda363a2fc46721c1a985d36275b56a7d76
법 제195조와 그 위임 시행령 제229조.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_195

-- 시행령 제229조제1항: 법 제195조제1항제4호의 「대통령령으로 정하는 사항」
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

def decreeTypeChangeMatter (d : DecreeImportantMatterFacts) : Bool :=
  d.changesInvestmentCompanyTypeUnderAct229Classification &&
    !(d.conversionToOtherTypeOfInvestmentCompanyPlannedFromIncorporation && d.thatConversionContentStatedInArticles)

example : decreeTypeChangeMatter ⟨true, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : decreeTypeChangeMatter ⟨true, true, true, false, false, false, false, false, false, false, false⟩ = false := by decide

def decreeLimitChangeMatter (d : DecreeImportantMatterFacts) : Bool :=
  d.changesInvestmentLimitOnInvestmentTargetAssets && d.thatLimitChangeDueToInvestmentActUnderDecree80_1_3_2Chapeau

example : decreeLimitChangeMatter ⟨false, false, false, false, true, true, false, false, false, false, false⟩ = true := by decide
example : decreeLimitChangeMatter ⟨false, false, false, false, true, false, false, false, false, false, false⟩ = false := by decide

def decreeProvisoCase (d : DecreeImportantMatterFacts) : Bool :=
  d.noRiskOfHarmingBeneficiaryProtectionAndStableOperationOfInvestmentCompanyProperty && d.caseNotifiedByFsc

example : decreeProvisoCase ⟨false, false, false, false, false, false, false, false, false, true, true⟩ = true := by decide
example : decreeProvisoCase ⟨false, false, false, false, false, false, false, false, false, true, false⟩ = false := by decide

def decreeImportantMatter (d : DecreeImportantMatterFacts) : Bool :=
  d.extendsRedemptionPaymentDate || d.matterNotifiedByFsc ||
    (!decreeProvisoCase d &&
      (decreeTypeChangeMatter d || d.changesPrincipalInvestmentTargetAssets || decreeLimitChangeMatter d ||
        d.changesOpenEndCompanyUnderAct196_4ToFixedDurationNoRedemptionCompany))

example : decreeImportantMatter ⟨false, false, false, true, false, false, false, false, false, false, false⟩ = true := by decide
example : decreeImportantMatter ⟨false, false, false, false, false, false, false, true, false, true, true⟩ = true := by decide
example : decreeImportantMatter ⟨false, false, false, true, false, false, false, false, false, true, true⟩ = false := by decide
example : decreeImportantMatter ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide

-- 법 제195조제1항 각 호: 주주총회 결의를 거쳐야 하는 정관 변경 사항
structure ShareholderMeetingMatterFacts where
  raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc : Bool
  changesManagerOrTrustee : Bool
  articlesFixedCompanyDurationOrDissolutionGround : Bool
  changesThatDurationOrDissolutionGround : Bool

def shareholderMeetingMatter (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) : Bool :=
  m.raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc || m.changesManagerOrTrustee ||
    (m.articlesFixedCompanyDurationOrDissolutionGround && m.changesThatDurationOrDissolutionGround) ||
    decreeImportantMatter d

example : shareholderMeetingMatter ⟨false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : shareholderMeetingMatter ⟨false, false, false, false⟩ ⟨false, false, false, false, false, false, false, true, false, false, false⟩ = true := by decide
example : shareholderMeetingMatter ⟨false, false, false, true⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide

-- 법 제195조제1항 본문·단서
structure ArticlesAmendmentFacts where
  isInvestmentCompany : Bool
  boardResolutionToAmendArticles : Bool
  intendsToAmendArticlesMatterListedInItems : Bool
  passedShareholderMeetingResolutionUnderAct201_2Main : Bool

def boardResolutionAmendmentPermitted (f : ArticlesAmendmentFacts) (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) : Bool :=
  f.isInvestmentCompany && f.boardResolutionToAmendArticles && !shareholderMeetingMatter m d

example : boardResolutionAmendmentPermitted ⟨true, true, false, false⟩ ⟨false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : boardResolutionAmendmentPermitted ⟨true, true, false, false⟩ ⟨false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide

-- 시행령 제229조제2항: 법 제195조제2항의 「대통령령으로 정하는 사유」
structure DecreeChangeGroundFacts where
  managerChangedByFscMeasureUnderAct420_3_1And2 : Bool
  managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8 : Bool
  allInvestmentCompanyPropertyCustodyAndManagementContractTransferredByBusinessTransferEtc : Bool
  partOfInvestmentCompanyPropertyCustodyAndManagementContractTransferred : Bool
  thatPartialTransferUnavoidableToComplyWithRelatedLawsIncludingAct184_4AndAct246_1 : Bool
  trusteeChangedByFscMeasureUnderAct420_3_1And2 : Bool
  trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8 : Bool

def decreeManagerChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  g.managerChangedByFscMeasureUnderAct420_3_1And2 ||
    g.managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8

example : decreeManagerChangeGround ⟨true, false, false, false, false, false, false⟩ = true := by decide
example : decreeManagerChangeGround ⟨false, false, false, false, false, true, true⟩ = false := by decide

def decreeTrusteeChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  g.allInvestmentCompanyPropertyCustodyAndManagementContractTransferredByBusinessTransferEtc ||
    (g.partOfInvestmentCompanyPropertyCustodyAndManagementContractTransferred &&
      g.thatPartialTransferUnavoidableToComplyWithRelatedLawsIncludingAct184_4AndAct246_1) ||
    g.trusteeChangedByFscMeasureUnderAct420_3_1And2 ||
    g.trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementAct10_1_6To8

example : decreeTrusteeChangeGround ⟨false, false, false, true, true, false, false⟩ = true := by decide
example : decreeTrusteeChangeGround ⟨false, false, false, true, false, false, false⟩ = false := by decide

def decreeChangeGround (g : DecreeChangeGroundFacts) : Bool :=
  decreeManagerChangeGround g || decreeTrusteeChangeGround g

example : decreeChangeGround ⟨false, false, false, false, false, false, true⟩ = true := by decide
example : decreeChangeGround ⟨false, false, false, true, false, false, false⟩ = false := by decide

-- 법 제195조제2항
structure NoResolutionAmendmentFacts where
  isInvestmentCompany : Bool
  managerOrTrusteeChangedDueToMergerSplitSplitMerger : Bool

def noResolutionAmendmentGround (f : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  f.managerOrTrusteeChangedDueToMergerSplitSplitMerger || decreeChangeGround g

example : noResolutionAmendmentGround ⟨true, true⟩ ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : noResolutionAmendmentGround ⟨true, false⟩ ⟨false, false, false, false, false, false, false⟩ = false := by decide

def noResolutionAmendmentPermitted (f : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  f.isInvestmentCompany && noResolutionAmendmentGround f g

example : noResolutionAmendmentPermitted ⟨true, false⟩ ⟨true, false, false, false, false, false, false⟩ = true := by decide
example : noResolutionAmendmentPermitted ⟨false, true⟩ ⟨false, false, false, false, false, false, false⟩ = false := by decide

def shareholderMeetingResolutionDutySatisfied (f : ArticlesAmendmentFacts) (m : ShareholderMeetingMatterFacts) (d : DecreeImportantMatterFacts) (n : NoResolutionAmendmentFacts) (g : DecreeChangeGroundFacts) : Bool :=
  let nonExemptMatter :=
    m.raisesRemunerationAndOtherFeesReceivedByManagerTrusteeEtc ||
      (m.changesManagerOrTrustee && !noResolutionAmendmentGround n g) ||
      (m.articlesFixedCompanyDurationOrDissolutionGround && m.changesThatDurationOrDissolutionGround) ||
      decreeImportantMatter d
  !(f.isInvestmentCompany && f.intendsToAmendArticlesMatterListedInItems && nonExemptMatter) ||
    f.passedShareholderMeetingResolutionUnderAct201_2Main

example : shareholderMeetingResolutionDutySatisfied ⟨true, false, true, true⟩ ⟨false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true, false⟩ ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : shareholderMeetingResolutionDutySatisfied ⟨true, false, true, false⟩ ⟨false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true, false⟩ ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : shareholderMeetingResolutionDutySatisfied ⟨true, false, true, false⟩ ⟨false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true, false⟩ ⟨false, false, false, false, false, false, false⟩ = false := by decide
example : shareholderMeetingResolutionDutySatisfied ⟨true, false, true, false⟩ ⟨false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : shareholderMeetingResolutionDutySatisfied ⟨true, false, true, false⟩ ⟨true, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false, false, false⟩ = false := by decide
example : shareholderMeetingResolutionDutySatisfied ⟨true, false, true, false⟩ ⟨false, true, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true, false⟩ ⟨false, false, false, false, false, true, false⟩ = true := by decide

-- 법 제195조제3항
structure AmendmentDisclosureFacts where
  isInvestmentCompany : Bool
  amendedArticlesUnderPara1OrPara2 : Bool
  amendedArticlesUnderPara1Proviso : Bool
  disclosedThatAmendmentUsingWebsiteEtc : Bool
  notifiedThatAmendmentToShareholders : Bool

def amendmentDisclosureDutySatisfied (f : AmendmentDisclosureFacts) : Bool :=
  !(f.isInvestmentCompany && f.amendedArticlesUnderPara1OrPara2) || f.disclosedThatAmendmentUsingWebsiteEtc

example : amendmentDisclosureDutySatisfied ⟨true, true, false, true, false⟩ = true := by decide
example : amendmentDisclosureDutySatisfied ⟨true, true, false, false, false⟩ = false := by decide

def provisoAmendmentShareholderNoticeDutySatisfied (f : AmendmentDisclosureFacts) : Bool :=
  !(f.isInvestmentCompany && f.amendedArticlesUnderPara1Proviso) || f.notifiedThatAmendmentToShareholders

example : provisoAmendmentShareholderNoticeDutySatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : provisoAmendmentShareholderNoticeDutySatisfied ⟨true, true, true, true, false⟩ = false := by decide

def amendmentDisclosureAndNoticeDutiesSatisfied (f : AmendmentDisclosureFacts) : Bool :=
  amendmentDisclosureDutySatisfied f && provisoAmendmentShareholderNoticeDutySatisfied f

example : amendmentDisclosureAndNoticeDutiesSatisfied ⟨true, true, false, true, false⟩ = true := by decide
example : amendmentDisclosureAndNoticeDutiesSatisfied ⟨true, true, true, true, false⟩ = false := by decide

end KR.Act_010513.Art_195
