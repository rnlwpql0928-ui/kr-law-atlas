/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=203 block_sha256=0fa92f7174b2a769a3c5a4594f655efd0c8fe79ae293a5c5714eed9c4632d333
@source law_id=010817 mst=292487 ef_yd=20261209 article=233 block_sha256=4a065d0d1eb9b652e0c6e8234f823114561ebd670f9fad1977386b80a7806ee5
@source law_id=010820 mst=291415 ef_yd=20261020 article=21 block_sha256=6a2470987e2f9b7bcdc9447a37c6df644b510860d32e0a918af364d84ab119d0
법 제203조와 그 위임 조문(시행령 제233조, 시행규칙 제21조).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_203

def rule21SubmissionWithinFifteenDays (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting : Nat) : Bool :=
  calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting ≤ 15

example : rule21SubmissionWithinFifteenDays 15 = true := by decide
example : rule21SubmissionWithinFifteenDays 16 = false := by decide

structure LiquidatorInventoryFacts where
  liquidatorTookOffice : Bool
  investigatedInvestmentCompanyPropertyStatusWithoutDelayAfterTakingOffice : Bool
  preparedPropertyInventoryAndBalanceSheet : Bool
  submittedThemToLiquidatorsMeetingAndObtainedItsApproval : Bool
  submittedCertifiedCopyOfThemToFscWithoutDelay : Bool

def inventoryAndBalanceSheetDutySatisfied (f : LiquidatorInventoryFacts) (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting : Nat) : Bool :=
  !f.liquidatorTookOffice || (f.investigatedInvestmentCompanyPropertyStatusWithoutDelayAfterTakingOffice && f.preparedPropertyInventoryAndBalanceSheet && rule21SubmissionWithinFifteenDays calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting && f.submittedThemToLiquidatorsMeetingAndObtainedItsApproval && f.submittedCertifiedCopyOfThemToFscWithoutDelay)

example : inventoryAndBalanceSheetDutySatisfied ⟨true, true, true, true, true⟩ 10 = true := by decide
example : inventoryAndBalanceSheetDutySatisfied ⟨false, false, false, false, false⟩ 30 = true := by decide
example : inventoryAndBalanceSheetDutySatisfied ⟨true, true, true, true, true⟩ 16 = false := by decide
example : inventoryAndBalanceSheetDutySatisfied ⟨true, true, true, true, false⟩ 10 = false := by decide

structure LiquidationSupervisorReportFacts where
  liquidationSupervisorFoundLiquidatorViolatedStatutesOrArticlesOfIncorporationInConnectionWithPerformingDuties : Bool
  liquidationSupervisorFoundOtherFactInConnectionWithLiquidatorPerformingDutiesThatMaySignificantlyCauseLossToInvestmentCompany : Bool
  liquidationSupervisorReportedItToFsc : Bool

def liquidationSupervisorReportRequired (f : LiquidationSupervisorReportFacts) : Bool :=
  f.liquidationSupervisorFoundLiquidatorViolatedStatutesOrArticlesOfIncorporationInConnectionWithPerformingDuties || f.liquidationSupervisorFoundOtherFactInConnectionWithLiquidatorPerformingDutiesThatMaySignificantlyCauseLossToInvestmentCompany

example : liquidationSupervisorReportRequired ⟨true, false, false⟩ = true := by decide
example : liquidationSupervisorReportRequired ⟨false, true, false⟩ = true := by decide
example : liquidationSupervisorReportRequired ⟨false, false, true⟩ = false := by decide

def liquidationSupervisorReportDutySatisfied (f : LiquidationSupervisorReportFacts) : Bool :=
  !(liquidationSupervisorReportRequired f) || f.liquidationSupervisorReportedItToFsc

example : liquidationSupervisorReportDutySatisfied ⟨true, false, true⟩ = true := by decide
example : liquidationSupervisorReportDutySatisfied ⟨false, false, false⟩ = true := by decide
example : liquidationSupervisorReportDutySatisfied ⟨false, true, false⟩ = false := by decide

def claimFilingDemandNoticeAtLeastTwice (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) : Bool :=
  2 ≤ investmentCompanyCreditorClaimFilingDemandPublicNoticeCount

example : claimFilingDemandNoticeAtLeastTwice 2 = true := by decide
example : claimFilingDemandNoticeAtLeastTwice 1 = false := by decide

structure CreditorClaimDemandFacts where
  liquidatorTookOffice : Bool
  demandedByPublicNoticeWithinOneMonthFromLiquidatorTakingOfficeDay : Bool
  noticeToldInvestmentCompanyCreditorsToFileClaimsWithinFixedPeriod : Bool
  noticeToldThemUnfiledClaimsWithinThatPeriodAreExcludedFromLiquidation : Bool
  claimFilingPeriodAtLeastOneMonth : Bool

def creditorClaimDemandSatisfied (f : CreditorClaimDemandFacts) (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) : Bool :=
  !f.liquidatorTookOffice || (f.demandedByPublicNoticeWithinOneMonthFromLiquidatorTakingOfficeDay && f.noticeToldInvestmentCompanyCreditorsToFileClaimsWithinFixedPeriod && f.noticeToldThemUnfiledClaimsWithinThatPeriodAreExcludedFromLiquidation && claimFilingDemandNoticeAtLeastTwice investmentCompanyCreditorClaimFilingDemandPublicNoticeCount && f.claimFilingPeriodAtLeastOneMonth)

example : creditorClaimDemandSatisfied ⟨true, true, true, true, true⟩ 2 = true := by decide
example : creditorClaimDemandSatisfied ⟨false, false, false, false, false⟩ 0 = true := by decide
example : creditorClaimDemandSatisfied ⟨true, true, true, true, true⟩ 1 = false := by decide
example : creditorClaimDemandSatisfied ⟨true, true, true, true, false⟩ 3 = false := by decide

def decree233NewspaperNoticeAtLeastTwice (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  2 ≤ creditorDemandOmissionNationwideDailyNewspaperNoticeCount

example : decree233NewspaperNoticeAtLeastTwice 2 = true := by decide
example : decree233NewspaperNoticeAtLeastTwice 1 = false := by decide

structure DecreeOmissionNoticeFacts where
  investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText : Bool
  noticeContainsThatIntentAndDebtRelatedMattersSuchAsDebtContentsAndPerformanceMethod : Bool
  publishedInDailyNewspaperWithNationwideDistributionArea : Bool
  reportedItToFscWithoutDelay : Bool

def decree233OmissionMethodFollowed (f : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  f.noticeContainsThatIntentAndDebtRelatedMattersSuchAsDebtContentsAndPerformanceMethod && f.publishedInDailyNewspaperWithNationwideDistributionArea && decree233NewspaperNoticeAtLeastTwice creditorDemandOmissionNationwideDailyNewspaperNoticeCount && f.reportedItToFscWithoutDelay

example : decree233OmissionMethodFollowed ⟨true, true, true, true⟩ 2 = true := by decide
example : decree233OmissionMethodFollowed ⟨true, true, true, false⟩ 2 = false := by decide
example : decree233OmissionMethodFollowed ⟨true, true, true, true⟩ 1 = false := by decide

def decree233OmissionNoticeDutySatisfied (f : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  !f.investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText || decree233OmissionMethodFollowed f creditorDemandOmissionNationwideDailyNewspaperNoticeCount

example : decree233OmissionNoticeDutySatisfied ⟨false, false, false, false⟩ 0 = true := by decide
example : decree233OmissionNoticeDutySatisfied ⟨true, true, true, true⟩ 3 = true := by decide
example : decree233OmissionNoticeDutySatisfied ⟨true, false, true, true⟩ 3 = false := by decide

structure OmissionProhibitedCaseFacts where
  hasContractPerformanceLiabilityFromTradingExchangeTradedOrOverTheCounterDerivatives : Bool
  lawsuitThatMaySignificantlyAffectInvestmentCompanyPropertyIsPending : Bool
  hasRemainingDebtDueToMoneyBorrowingEtcUnderAct83Paragraph1Proviso : Bool

def decree233OmissionProhibitedCase (f : OmissionProhibitedCaseFacts) : Bool :=
  f.hasContractPerformanceLiabilityFromTradingExchangeTradedOrOverTheCounterDerivatives || f.lawsuitThatMaySignificantlyAffectInvestmentCompanyPropertyIsPending || f.hasRemainingDebtDueToMoneyBorrowingEtcUnderAct83Paragraph1Proviso

example : decree233OmissionProhibitedCase ⟨true, false, false⟩ = true := by decide
example : decree233OmissionProhibitedCase ⟨false, true, false⟩ = true := by decide
example : decree233OmissionProhibitedCase ⟨false, false, true⟩ = true := by decide
example : decree233OmissionProhibitedCase ⟨false, false, false⟩ = false := by decide

structure CreditorDemandOmissionFacts where
  investmentCompanyRestrictedInBorrowingFundsOrGuaranteeingDebtsOrProvidingCollateral : Bool
  liquidatorOmittedCreditorDemandProcedure : Bool

def creditorDemandOmissionPermitted (o : CreditorDemandOmissionFacts) (m : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) (p : OmissionProhibitedCaseFacts) : Bool :=
  o.investmentCompanyRestrictedInBorrowingFundsOrGuaranteeingDebtsOrProvidingCollateral && decree233OmissionMethodFollowed m creditorDemandOmissionNationwideDailyNewspaperNoticeCount && !(decree233OmissionProhibitedCase p)

example : creditorDemandOmissionPermitted ⟨true, true⟩ ⟨true, true, true, true⟩ 2 ⟨false, false, false⟩ = true := by decide
example : creditorDemandOmissionPermitted ⟨true, true⟩ ⟨true, true, true, true⟩ 2 ⟨true, false, false⟩ = false := by decide
example : creditorDemandOmissionPermitted ⟨false, true⟩ ⟨true, true, true, true⟩ 2 ⟨false, false, false⟩ = false := by decide

def omissionProhibitionSatisfied (o : CreditorDemandOmissionFacts) (p : OmissionProhibitedCaseFacts) : Bool :=
  !(decree233OmissionProhibitedCase p) || !o.liquidatorOmittedCreditorDemandProcedure

example : omissionProhibitionSatisfied ⟨true, true⟩ ⟨false, false, false⟩ = true := by decide
example : omissionProhibitionSatisfied ⟨true, false⟩ ⟨false, true, false⟩ = true := by decide
example : omissionProhibitionSatisfied ⟨true, true⟩ ⟨false, false, true⟩ = false := by decide

def creditorDemandDutySatisfied (f : CreditorClaimDemandFacts) (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) (o : CreditorDemandOmissionFacts) (m : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) (p : OmissionProhibitedCaseFacts) : Bool :=
  creditorClaimDemandSatisfied f investmentCompanyCreditorClaimFilingDemandPublicNoticeCount || (o.liquidatorOmittedCreditorDemandProcedure && creditorDemandOmissionPermitted o m creditorDemandOmissionNationwideDailyNewspaperNoticeCount p)

example : creditorDemandDutySatisfied ⟨true, true, true, true, true⟩ 2 ⟨false, false⟩ ⟨false, false, false, false⟩ 0 ⟨false, false, false⟩ = true := by decide
example : creditorDemandDutySatisfied ⟨true, false, false, false, false⟩ 0 ⟨true, true⟩ ⟨true, true, true, true⟩ 2 ⟨false, false, false⟩ = true := by decide
example : creditorDemandDutySatisfied ⟨true, false, false, false, false⟩ 0 ⟨true, true⟩ ⟨true, true, true, true⟩ 2 ⟨false, true, false⟩ = false := by decide

structure LiquidatorFinalSettlementReportFacts where
  liquidationAffairsConcluded : Bool
  preparedFinalSettlementReportWithoutDelay : Bool
  obtainedShareholdersMeetingApprovalOfIt : Bool
  publiclyNoticedThatFinalSettlementReport : Bool
  submittedItToFscAndAssociation : Bool

def finalSettlementReportDutySatisfied (f : LiquidatorFinalSettlementReportFacts) : Bool :=
  !f.liquidationAffairsConcluded || (f.preparedFinalSettlementReportWithoutDelay && f.obtainedShareholdersMeetingApprovalOfIt && f.publiclyNoticedThatFinalSettlementReport && f.submittedItToFscAndAssociation)

example : finalSettlementReportDutySatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : finalSettlementReportDutySatisfied ⟨false, false, false, false, false⟩ = true := by decide
example : finalSettlementReportDutySatisfied ⟨true, true, true, false, true⟩ = false := by decide

structure RemunerationFacts where
  recipientIsLiquidatorOrLiquidationSupervisor : Bool
  caseUnderArticle202Paragraph5 : Bool
  paidAsDeterminedByArticlesOfIncorporationOrShareholdersMeeting : Bool
  appointedUnderArticle202Paragraphs6And7 : Bool
  paidAsDeterminedByFsc : Bool
  remunerationPaidByInvestmentCompany : Bool

def remunerationReceiptPermitted (f : RemunerationFacts) : Bool :=
  f.recipientIsLiquidatorOrLiquidationSupervisor && f.remunerationPaidByInvestmentCompany && ((f.caseUnderArticle202Paragraph5 && f.paidAsDeterminedByArticlesOfIncorporationOrShareholdersMeeting) || (f.appointedUnderArticle202Paragraphs6And7 && f.paidAsDeterminedByFsc))

example : remunerationReceiptPermitted ⟨true, true, true, false, false, true⟩ = true := by decide
example : remunerationReceiptPermitted ⟨true, false, false, true, true, true⟩ = true := by decide
example : remunerationReceiptPermitted ⟨true, true, false, false, true, true⟩ = false := by decide
example : remunerationReceiptPermitted ⟨false, true, true, false, false, true⟩ = false := by decide

structure LiquidatorApprovedInventoryKeepingFacts where
  propertyInventoryAndBalanceSheetApprovedUnderParagraph1 : Bool
  keptThemAtInvestmentCompanyUntilLiquidationConclusion : Bool
  sentThemToCollectiveInvestmentBusinessEntityAndInvestmentDealerAndInvestmentBroker : Bool
  hadThemKeptAtThoseEntitiesBusinessOffices : Bool

def approvedInventoryKeepingDutySatisfied (f : LiquidatorApprovedInventoryKeepingFacts) : Bool :=
  !f.propertyInventoryAndBalanceSheetApprovedUnderParagraph1 || (f.keptThemAtInvestmentCompanyUntilLiquidationConclusion && f.sentThemToCollectiveInvestmentBusinessEntityAndInvestmentDealerAndInvestmentBroker && f.hadThemKeptAtThoseEntitiesBusinessOffices)

example : approvedInventoryKeepingDutySatisfied ⟨true, true, true, true⟩ = true := by decide
example : approvedInventoryKeepingDutySatisfied ⟨false, false, false, false⟩ = true := by decide
example : approvedInventoryKeepingDutySatisfied ⟨true, true, false, true⟩ = false := by decide

end KR.Act_010513.Art_203
