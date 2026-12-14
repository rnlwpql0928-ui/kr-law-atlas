import LawSlice.Basic

namespace KR.Act_010513.Art_203

-- nodes: KR:rule:010820:20261020#21-0
def rule21SubmissionWithinFifteenDays (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting : Nat) : Bool :=
  BODY

structure LiquidatorInventoryFacts where
  liquidatorTookOffice : Bool
  investigatedInvestmentCompanyPropertyStatusWithoutDelayAfterTakingOffice : Bool
  preparedPropertyInventoryAndBalanceSheet : Bool
  submittedThemToLiquidatorsMeetingAndObtainedItsApproval : Bool
  submittedCertifiedCopyOfThemToFscWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#203-1 KR:rule:010820:20261020#21-0
def inventoryAndBalanceSheetDutySatisfied (f : LiquidatorInventoryFacts) (calendarDaysFromLiquidatorTakingOfficeDayToPropertyInventoryAndBalanceSheetSubmissionToLiquidatorsMeeting : Nat) : Bool :=
  BODY

structure LiquidationSupervisorReportFacts where
  liquidationSupervisorFoundLiquidatorViolatedStatutesOrArticlesOfIncorporationInConnectionWithPerformingDuties : Bool
  liquidationSupervisorFoundOtherFactInConnectionWithLiquidatorPerformingDutiesThatMaySignificantlyCauseLossToInvestmentCompany : Bool
  liquidationSupervisorReportedItToFsc : Bool

-- nodes: KR:act:010513:20261209#203-2
def liquidationSupervisorReportRequired (f : LiquidationSupervisorReportFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#203-2
def liquidationSupervisorReportDutySatisfied (f : LiquidationSupervisorReportFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#203-3
def claimFilingDemandNoticeAtLeastTwice (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) : Bool :=
  BODY

structure CreditorClaimDemandFacts where
  liquidatorTookOffice : Bool
  demandedByPublicNoticeWithinOneMonthFromLiquidatorTakingOfficeDay : Bool
  noticeToldInvestmentCompanyCreditorsToFileClaimsWithinFixedPeriod : Bool
  noticeToldThemUnfiledClaimsWithinThatPeriodAreExcludedFromLiquidation : Bool
  claimFilingPeriodAtLeastOneMonth : Bool

-- nodes: KR:act:010513:20261209#203-3
def creditorClaimDemandSatisfied (f : CreditorClaimDemandFacts) (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233-1
def decree233NewspaperNoticeAtLeastTwice (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  BODY

structure DecreeOmissionNoticeFacts where
  investmentCompanyIntendsToOmitCreditorDemandUnderAct203Paragraph4MainText : Bool
  noticeContainsThatIntentAndDebtRelatedMattersSuchAsDebtContentsAndPerformanceMethod : Bool
  publishedInDailyNewspaperWithNationwideDistributionArea : Bool
  reportedItToFscWithoutDelay : Bool

-- nodes: KR:decree:010817:20261209#233-1
def decree233OmissionMethodFollowed (f : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#233-1
def decree233OmissionNoticeDutySatisfied (f : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) : Bool :=
  BODY

structure OmissionProhibitedCaseFacts where
  hasContractPerformanceLiabilityFromTradingExchangeTradedOrOverTheCounterDerivatives : Bool
  lawsuitThatMaySignificantlyAffectInvestmentCompanyPropertyIsPending : Bool
  hasRemainingDebtDueToMoneyBorrowingEtcUnderAct83Paragraph1Proviso : Bool

-- nodes: KR:decree:010817:20261209#233-2 KR:decree:010817:20261209#233-2-1 KR:decree:010817:20261209#233-2-2 KR:decree:010817:20261209#233-2-3
def decree233OmissionProhibitedCase (f : OmissionProhibitedCaseFacts) : Bool :=
  BODY

structure CreditorDemandOmissionFacts where
  investmentCompanyRestrictedInBorrowingFundsOrGuaranteeingDebtsOrProvidingCollateral : Bool
  liquidatorOmittedCreditorDemandProcedure : Bool

-- nodes: KR:act:010513:20261209#203-4 KR:decree:010817:20261209#233-1 KR:decree:010817:20261209#233-2
def creditorDemandOmissionPermitted (o : CreditorDemandOmissionFacts) (m : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) (p : OmissionProhibitedCaseFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#203-4 KR:decree:010817:20261209#233-2
def omissionProhibitionSatisfied (o : CreditorDemandOmissionFacts) (p : OmissionProhibitedCaseFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#203-3 KR:act:010513:20261209#203-4
def creditorDemandDutySatisfied (f : CreditorClaimDemandFacts) (investmentCompanyCreditorClaimFilingDemandPublicNoticeCount : Nat) (o : CreditorDemandOmissionFacts) (m : DecreeOmissionNoticeFacts) (creditorDemandOmissionNationwideDailyNewspaperNoticeCount : Nat) (p : OmissionProhibitedCaseFacts) : Bool :=
  BODY

structure LiquidatorFinalSettlementReportFacts where
  liquidationAffairsConcluded : Bool
  preparedFinalSettlementReportWithoutDelay : Bool
  obtainedShareholdersMeetingApprovalOfIt : Bool
  publiclyNoticedThatFinalSettlementReport : Bool
  submittedItToFscAndAssociation : Bool

-- nodes: KR:act:010513:20261209#203-5
def finalSettlementReportDutySatisfied (f : LiquidatorFinalSettlementReportFacts) : Bool :=
  BODY

structure RemunerationFacts where
  recipientIsLiquidatorOrLiquidationSupervisor : Bool
  caseUnderArticle202Paragraph5 : Bool
  paidAsDeterminedByArticlesOfIncorporationOrShareholdersMeeting : Bool
  appointedUnderArticle202Paragraphs6And7 : Bool
  paidAsDeterminedByFsc : Bool
  remunerationPaidByInvestmentCompany : Bool

-- nodes: KR:act:010513:20261209#203-6
def remunerationReceiptPermitted (f : RemunerationFacts) : Bool :=
  BODY

structure LiquidatorApprovedInventoryKeepingFacts where
  propertyInventoryAndBalanceSheetApprovedUnderParagraph1 : Bool
  keptThemAtInvestmentCompanyUntilLiquidationConclusion : Bool
  sentThemToCollectiveInvestmentBusinessEntityAndInvestmentDealerAndInvestmentBroker : Bool
  hadThemKeptAtThoseEntitiesBusinessOffices : Bool

-- nodes: KR:act:010513:20261209#203-7
def approvedInventoryKeepingDutySatisfied (f : LiquidatorApprovedInventoryKeepingFacts) : Bool :=
  BODY

end KR.Act_010513.Art_203
