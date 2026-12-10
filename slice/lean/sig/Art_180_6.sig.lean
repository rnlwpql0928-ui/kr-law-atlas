import LawSlice.Basic

namespace KR.Act_010513.Art_180_6

-- nodes: KR:decree:010817:20261209#208_7-1
def decreeListedSecurity (listedShareCertificate : Bool) : Bool :=
  BODY

structure CorporationSubjectFacts where
  isCorporation : Bool
  intendsBorrowedShortSale : Bool
  listedShareCertificate : Bool

-- nodes: KR:act:010513:20261209#180_6-1 KR:decree:010817:20261209#208_7-1
def corporateMeasuresRequired (f : CorporationSubjectFacts) : Bool :=
  BODY

structure CategoryFacts where
  netPositionReportingCorporation : Bool
  doesDecree208_2Para1Item2Trade : Bool
  doesDecree208_2Para1Item3Trade : Bool
  listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeBorrowedShortSale : Bool
  listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeEntrustingBorrowedShortSale : Bool

-- nodes: KR:decree:010817:20261209#208_7-2-1
def corporateCategoryOne (f : CategoryFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2-1
def preTransferExemption (f : CategoryFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2-1-1
def shortSaleRecordTermAtLeastFiveYears (calendarYears : Nat) : Bool :=
  BODY

structure ProcedureFacts where
  personnelStandardsAndProceduresEstablished : Bool
  rolesAndResponsibilitiesCovered : Bool
  balancesByIssueManagementCovered : Bool
  shortSaleTransactionsRecordingAndRetentionCovered : Bool
  lendingInfoRecordingAndRetentionCovered : Bool
  otherFscNotifiedMattersRecordingAndRetentionCovered : Bool
  shortSaleRecordTermAtLeastFiveYears : Bool
  systemEstablishmentAndOperationCovered : Bool

-- nodes: KR:decree:010817:20261209#208_7-2-1-1 KR:decree:010817:20261209#208_7-2-2
def basicProcedures (f : ProcedureFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2-1-1
def fullProcedures (f : ProcedureFacts) : Bool :=
  BODY

structure SystemFacts where
  computerSystemEstablished : Bool
  computerSystemOperated : Bool
  managesBalancesByIssue : Bool
  canBlockNakedShortSales : Bool

-- nodes: KR:decree:010817:20261209#208_7-2-1-2
def systemRequirements (f : SystemFacts) : Bool :=
  BODY

structure VerificationRequestFacts where
  investmentBrokerEntrustedWithBorrowedShortSaleRequestedForParagraphThreeVerification : Bool
  requestedMaterialsSubmitted : Bool

-- nodes: KR:decree:010817:20261209#208_7-2-1-3
def verificationRequestSatisfied (f : VerificationRequestFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2-1-4
def withinNextTwoBusinessDays (elapsedBusinessDays : Nat) : Bool :=
  BODY

structure DailySubmissionFacts where
  balancesByIssueInfoSubmitted : Bool
  lendingInfoSubmitted : Bool
  otherKrxRequestedInfoSubmitted : Bool
  submittedToKrx : Bool
  bySecondNextBusinessDay : Bool

-- nodes: KR:decree:010817:20261209#208_7-2-1-4
def dailySubmissionRequirements (f : DailySubmissionFacts) : Bool :=
  BODY

structure ReporterNotificationFacts where
  becameNetPositionReportingCorporation : Bool
  investmentBrokerNotifiedOfBecomingNetPositionReportingCorporation : Bool

-- nodes: KR:decree:010817:20261209#208_7-2-1-5
def reporterNotificationSatisfied (f : ReporterNotificationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2-1 KR:decree:010817:20261209#208_7-2-1-1 KR:decree:010817:20261209#208_7-2-1-2 KR:decree:010817:20261209#208_7-2-1-3 KR:decree:010817:20261209#208_7-2-1-4 KR:decree:010817:20261209#208_7-2-1-5
def categoryOneMeasures (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2-2 KR:decree:010817:20261209#208_7-2-1-1 KR:decree:010817:20261209#208_7-2-1-3
def categoryTwoMeasures (f : CategoryFacts) (p : ProcedureFacts) (request : VerificationRequestFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-2 KR:decree:010817:20261209#208_7-2-1 KR:decree:010817:20261209#208_7-2-2
def decreeCorporateMeasures (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_6-1 KR:act:010513:20261209#180_6-3 KR:decree:010817:20261209#208_7-1 KR:decree:010817:20261209#208_7-2
def corporateDecreeMeasuresDutySatisfied (subject : CorporationSubjectFacts) (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  BODY

structure BrokerSubjectFacts where
  isInvestmentBroker : Bool
  entrustedShortSaleByCorporation : Bool
  entrustedBorrowedShortSaleByCorporation : Bool

-- nodes: KR:act:010513:20261209#180_6-2
def brokerMeasuresRequired (f : BrokerSubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_6-2 KR:decree:010817:20261209#208_7-3
def brokerVerificationRequired (f : BrokerSubjectFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-3
def verificationCycleIsTwelveMonths (calendarMonths : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_7-3
def resultSubmissionWithinOneMonth (calendarMonthsRoundedUp : Nat) : Bool :=
  BODY

structure BrokerVerificationFacts where
  checkedWhetherCorporationImplementedDecreeMeasures : Bool
  verifiedEveryTwelveMonths : Bool
  verificationResultSubmittedToFssGovernor : Bool
  resultSubmittedWithinOneMonthAfterVerification : Bool

-- nodes: KR:decree:010817:20261209#208_7-3
def brokerVerificationRequirements (f : BrokerVerificationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_6-2 KR:decree:010817:20261209#208_7-3
def brokerDecreeVerificationDutySatisfied (subject : BrokerSubjectFacts) (f : BrokerVerificationFacts) : Bool :=
  BODY

end KR.Act_010513.Art_180_6
