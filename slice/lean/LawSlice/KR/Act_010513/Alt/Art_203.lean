-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_203

namespace KR.Act_010513.Art_203.Alt

open LawSlice
open KR.Act_010513.Art_203

def rule21SubmissionWithinFifteenDays (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting : Nat) : Bool :=
  decide (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting ≤ 15)

-- nodes: KR:act:010513:20261209#203-1 KR:rule:010820:20261020#21-0

def inventoryAndBalanceSheetDutySatisfied (f : LiquidatorInventoryFacts) (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting : Nat) : Bool :=
  !f.liquidatorTookOffice ||
    (f.investigatedInvestmentCompanyPropertyStatusWithoutDelayAfterTakingOffice &&
     f.preparedPropertyInventoryAndBalanceSheet &&
     f.submittedThemToLiquidatorsMeetingAndObtainedItsApproval &&
     f.submittedCertifiedCopyOfThemToFscWithoutDelay &&
     rule21SubmissionWithinFifteenDays calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting)

-- nodes: KR:act:010513:20261209#203-2

def liquidationSupervisorReportRequired (f : LiquidationSupervisorReportFacts) : Bool :=
  f.liquidationSupervisorFoundLiquidatorViolatedStatutesOrArticlesOfIncorporationInConnectionWithPerformingDuties ||
    f.liquidationSupervisorFoundOtherFactInConnectionWithLiquidatorPerformingDutiesThatMaySignificantlyCauseLossToInvestmentCompany

-- nodes: KR:act:010513:20261209#203-2

def liquidationSupervisorReportDutySatisfied (f : LiquidationSupervisorReportFacts) : Bool :=
  !(liquidationSupervisorReportRequired f) ||
    f.liquidationSupervisorReportedItToFsc

-- nodes: KR:act:010513:20261209#203-3

def claimFilingDemandNoticeAtLeastTwice (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) : Bool :=
  decide (2 ≤ investmentCompanyCreditorClaimFilingDemandPublicNoticeCount)

-- nodes: KR:act:010513:20261209#203-3

def creditorClaimDemandSatisfied (f : CreditorClaimDemandFacts) (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) : Bool :=
  !f.liquidatorTookOffice ||
    (f.demandedByPublicNoticeWithinOneMonthFromLiquidatorTakingOfficeDay &&
     f.noticeToldInvestmentCompanyCreditorsToFileClaimsWithinFixedPeriod &&
     f.noticeToldThemUnfiledClaimsWithinThatPeriodAreExcludedFromLiquidation &&
     f.claimFilingPeriodAtLeastOneMonth &&
     claimFilingDemandNoticeAtLeastTwice investmentCompanyCreditorClaimFilingDemandPublicNoticeCount)

-- nodes: KR:decree:010817:20261209#233-1

def decree233NewspaperNoticeAtLeastTwice (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  decide (2 ≤ creditorDemandOmissionNationwideDailyNewspaperNoticeCount)

-- nodes: KR:decree:010817:20261209#233-1

def decree233OmissionMethodFollowed (f : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  f.investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText &&
    f.noticeContainsThatIntentAndDebtRelatedMattersSuchAsDebtContentsAndPerformanceMethod &&
    f.publishedInDailyNewspaperWithNationwideDistributionArea &&
    decree233NewspaperNoticeAtLeastTwice creditorDemandOmissionNationwideDailyNewspaperNoticeCount &&
    f.reportedItToFscWithoutDelay

-- nodes: KR:decree:010817:20261209#233-1

def decree233OmissionNoticeDutySatisfied (f : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  !f.investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText ||
    decree233OmissionMethodFollowed f creditorDemandOmissionNationwideDailyNewspaperNoticeCount

-- nodes: KR:decree:010817:20261209#233-2 KR:decree:010817:20261209#233-2-1 KR:decree:010817:20261209#233-2-2 KR:decree:010817:20261209#233-2-3

def decree233OmissionProhibitedCase (f : OmissionProhibitedCaseFacts) : Bool :=
  f.hasContractPerformanceLiabilityFromTradingExchangeTradedOrOverTheCounterDerivatives ||
    f.lawsuitThatMaySignificantlyAffectInvestmentCompanyPropertyIsPending ||
    f.hasRemainingDebtDueToMoneyBorrowingEtcUnderAct83Paragraph1Proviso

-- nodes: KR:act:010513:20261209#203-4 KR:decree:010817:20261209#233-1 KR:decree:010817:20261209#233-2

def creditorDemandOmissionPermitted (o : CreditorDemandOmissionFacts) (m : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) (p : OmissionProhibitedCaseFacts) : Bool :=
  o.investmentCompanyRestrictedInBorrowingFundsOrGuaranteeingDebtsOrProvidingCollateral &&
    decree233OmissionMethodFollowed m creditorDemandOmissionNationwideDailyNewspaperNoticeCount &&
    !decree233OmissionProhibitedCase p

-- nodes: KR:act:010513:20261209#203-4 KR:decree:010817:20261209#233-2

def omissionProhibitionSatisfied (o : CreditorDemandOmissionFacts) (p : OmissionProhibitedCaseFacts) : Bool :=
  !decree233OmissionProhibitedCase p ||
    !o.liquidatorOmittedCreditorDemandProcedure

-- nodes: KR:act:010513:20261209#203-3 KR:act:010513:20261209#203-4

def creditorDemandDutySatisfied (f : CreditorClaimDemandFacts) (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) (o : CreditorDemandOmissionFacts) (m : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) (p : OmissionProhibitedCaseFacts) : Bool :=
  creditorClaimDemandSatisfied f investmentCompanyCreditorClaimFilingDemandPublicNoticeCount ||
    (o.liquidatorOmittedCreditorDemandProcedure &&
     creditorDemandOmissionPermitted o m creditorDemandOmissionNationwideDailyNewspaperNoticeCount p)

-- nodes: KR:act:010513:20261209#203-5

def finalSettlementReportDutySatisfied (f : LiquidatorFinalSettlementReportFacts) : Bool :=
  !f.liquidationAffairsConcluded ||
    (f.preparedFinalSettlementReportWithoutDelay &&
     f.obtainedShareholdersMeetingApprovalOfIt &&
     f.publiclyNoticedThatFinalSettlementReport &&
     f.submittedItToFscAndAssociation)

-- nodes: KR:act:010513:20261209#203-6

def remunerationReceiptPermitted (f : RemunerationFacts) : Bool :=
  f.recipientIsLiquidatorOrLiquidationSupervisor &&
    ((f.caseUnderArticle202Paragraph5 &&
      f.paidAsDeterminedByArticlesOfIncorporationOrShareholdersMeeting) ||
     (f.appointedUnderArticle202Paragraphs6And7 &&
      f.paidAsDeterminedByFsc)) &&
    f.remunerationPaidByInvestmentCompany

-- nodes: KR:act:010513:20261209#203-7

def approvedInventoryKeepingDutySatisfied (f : LiquidatorApprovedInventoryKeepingFacts) : Bool :=
  !f.propertyInventoryAndBalanceSheetApprovedUnderParagraph1 ||
    (f.keptThemAtInvestmentCompanyUntilLiquidationConclusion &&
     f.sentThemToCollectiveInvestmentBusinessEntityAndInvestmentDealerAndInvestmentBroker &&
     f.hadThemKeptAtThoseEntitiesBusinessOffices)

end KR.Act_010513.Art_203.Alt
