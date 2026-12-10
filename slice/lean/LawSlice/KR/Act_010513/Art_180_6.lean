/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=180_6 block_sha256=53d72270edc8e978f2bfe2dae6ebc5be388e62f96cf3936580c1d37e9a045313
@source law_id=010817 mst=292487 ef_yd=20261209 article=208_7 block_sha256=c777505e1745e40e1057beff8ab407c6f0bdce447e4f983814d9dd647fd8a50f
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_180_6

def decreeListedSecurity (listedShareCertificate : Bool) : Bool :=
  listedShareCertificate

example : decreeListedSecurity true = true := by decide
example : decreeListedSecurity false = false := by decide

structure CorporationSubjectFacts where
  isCorporation : Bool
  intendsBorrowedShortSale : Bool
  listedShareCertificate : Bool

def corporateMeasuresRequired (f : CorporationSubjectFacts) : Bool :=
  f.isCorporation && f.intendsBorrowedShortSale && decreeListedSecurity f.listedShareCertificate

example : corporateMeasuresRequired ⟨true, true, true⟩ = true := by decide
example : corporateMeasuresRequired ⟨true, true, false⟩ = false := by decide
example : corporateMeasuresRequired ⟨false, true, true⟩ = false := by decide
example : corporateMeasuresRequired ⟨true, false, true⟩ = false := by decide

structure CategoryFacts where
  netPositionReportingCorporation : Bool
  doesDecree208_2Para1Item2Trade : Bool
  doesDecree208_2Para1Item3Trade : Bool
  listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeBorrowedShortSale : Bool
  listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeEntrustingBorrowedShortSale : Bool

def corporateCategoryOne (f : CategoryFacts) : Bool :=
  f.netPositionReportingCorporation || f.doesDecree208_2Para1Item2Trade || f.doesDecree208_2Para1Item3Trade

example : corporateCategoryOne ⟨true, false, false, false, false⟩ = true := by decide
example : corporateCategoryOne ⟨false, false, false, false, false⟩ = false := by decide
example : corporateCategoryOne ⟨false, true, false, false, false⟩ = true := by decide
example : corporateCategoryOne ⟨false, false, true, false, false⟩ = true := by decide

def preTransferExemption (f : CategoryFacts) : Bool :=
  corporateCategoryOne f && (f.listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeBorrowedShortSale || f.listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeEntrustingBorrowedShortSale)

example : preTransferExemption ⟨true, false, false, true, false⟩ = true := by decide
example : preTransferExemption ⟨true, false, false, false, false⟩ = false := by decide
example : preTransferExemption ⟨false, true, false, false, true⟩ = true := by decide
example : preTransferExemption ⟨false, false, false, true, true⟩ = false := by decide

def shortSaleRecordTermAtLeastFiveYears (calendarYears : Nat) : Bool :=
  decide (5 <= calendarYears)

example : shortSaleRecordTermAtLeastFiveYears 5 = true := by decide
example : shortSaleRecordTermAtLeastFiveYears 4 = false := by decide
example : shortSaleRecordTermAtLeastFiveYears 6 = true := by decide

structure ProcedureFacts where
  personnelStandardsAndProceduresEstablished : Bool
  rolesAndResponsibilitiesCovered : Bool
  balancesByIssueManagementCovered : Bool
  shortSaleTransactionsRecordingAndRetentionCovered : Bool
  lendingInfoRecordingAndRetentionCovered : Bool
  otherFscNotifiedMattersRecordingAndRetentionCovered : Bool
  shortSaleRecordTermAtLeastFiveYears : Bool
  systemEstablishmentAndOperationCovered : Bool

def basicProcedures (f : ProcedureFacts) : Bool :=
  f.personnelStandardsAndProceduresEstablished && f.rolesAndResponsibilitiesCovered &&
    f.balancesByIssueManagementCovered && f.shortSaleTransactionsRecordingAndRetentionCovered &&
    f.lendingInfoRecordingAndRetentionCovered && f.otherFscNotifiedMattersRecordingAndRetentionCovered &&
    f.shortSaleRecordTermAtLeastFiveYears

example : basicProcedures ⟨true, true, true, true, true, true, true, false⟩ = true := by decide
example : basicProcedures ⟨true, true, true, true, true, true, false, true⟩ = false := by decide
example : basicProcedures ⟨true, true, true, true, false, true, true, true⟩ = false := by decide

def fullProcedures (f : ProcedureFacts) : Bool :=
  basicProcedures f && f.systemEstablishmentAndOperationCovered

example : fullProcedures ⟨true, true, true, true, true, true, true, true⟩ = true := by decide
example : fullProcedures ⟨true, true, true, true, true, true, true, false⟩ = false := by decide

structure SystemFacts where
  computerSystemEstablished : Bool
  computerSystemOperated : Bool
  managesBalancesByIssue : Bool
  canBlockNakedShortSales : Bool

def systemRequirements (f : SystemFacts) : Bool :=
  f.computerSystemEstablished && f.computerSystemOperated && f.managesBalancesByIssue && f.canBlockNakedShortSales

example : systemRequirements ⟨true, true, true, true⟩ = true := by decide
example : systemRequirements ⟨true, true, true, false⟩ = false := by decide
example : systemRequirements ⟨true, false, true, true⟩ = false := by decide

structure VerificationRequestFacts where
  investmentBrokerEntrustedWithBorrowedShortSaleRequestedForParagraphThreeVerification : Bool
  requestedMaterialsSubmitted : Bool

def verificationRequestSatisfied (f : VerificationRequestFacts) : Bool :=
  !f.investmentBrokerEntrustedWithBorrowedShortSaleRequestedForParagraphThreeVerification || f.requestedMaterialsSubmitted

example : verificationRequestSatisfied ⟨true, true⟩ = true := by decide
example : verificationRequestSatisfied ⟨true, false⟩ = false := by decide
example : verificationRequestSatisfied ⟨false, false⟩ = true := by decide

def withinNextTwoBusinessDays (elapsedBusinessDays : Nat) : Bool :=
  decide (elapsedBusinessDays <= 2)

example : withinNextTwoBusinessDays 2 = true := by decide
example : withinNextTwoBusinessDays 3 = false := by decide
example : withinNextTwoBusinessDays 0 = true := by decide

structure DailySubmissionFacts where
  balancesByIssueInfoSubmitted : Bool
  lendingInfoSubmitted : Bool
  otherKrxRequestedInfoSubmitted : Bool
  submittedToKrx : Bool
  bySecondNextBusinessDay : Bool

def dailySubmissionRequirements (f : DailySubmissionFacts) : Bool :=
  f.balancesByIssueInfoSubmitted && f.lendingInfoSubmitted && f.otherKrxRequestedInfoSubmitted &&
    f.submittedToKrx && f.bySecondNextBusinessDay

example : dailySubmissionRequirements ⟨true, true, true, true, true⟩ = true := by decide
example : dailySubmissionRequirements ⟨true, true, true, true, false⟩ = false := by decide
example : dailySubmissionRequirements ⟨true, true, true, false, true⟩ = false := by decide

structure ReporterNotificationFacts where
  becameNetPositionReportingCorporation : Bool
  investmentBrokerNotifiedOfBecomingNetPositionReportingCorporation : Bool

def reporterNotificationSatisfied (f : ReporterNotificationFacts) : Bool :=
  !f.becameNetPositionReportingCorporation || f.investmentBrokerNotifiedOfBecomingNetPositionReportingCorporation

example : reporterNotificationSatisfied ⟨true, true⟩ = true := by decide
example : reporterNotificationSatisfied ⟨true, false⟩ = false := by decide
example : reporterNotificationSatisfied ⟨false, false⟩ = true := by decide

def categoryOneMeasures (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  corporateCategoryOne f && basicProcedures p && verificationRequestSatisfied request && reporterNotificationSatisfied reporter &&
    (preTransferExemption f || (fullProcedures p && systemRequirements sys && dailySubmissionRequirements daily))

example : categoryOneMeasures ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true⟩ ⟨true, true⟩ ⟨true, true, true, true, true⟩ ⟨true, true⟩ = true := by decide
example : categoryOneMeasures ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨true, true, true, true⟩ ⟨true, true⟩ ⟨true, true, true, true, true⟩ ⟨true, true⟩ = false := by decide
example : categoryOneMeasures ⟨true, false, false, true, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨true, true⟩ = true := by decide
example : categoryOneMeasures ⟨true, false, false, true, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, false⟩ ⟨false, false, false, false, false⟩ ⟨true, true⟩ = false := by decide
example : categoryOneMeasures ⟨true, false, false, true, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨true, false⟩ = false := by decide
example : categoryOneMeasures ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, true⟩ ⟨false, false, false, false⟩ ⟨false, false⟩ ⟨true, true, true, true, true⟩ ⟨false, false⟩ = false := by decide
example : categoryOneMeasures ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true⟩ ⟨false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false⟩ = false := by decide

def categoryTwoMeasures (f : CategoryFacts) (p : ProcedureFacts) (request : VerificationRequestFacts) : Bool :=
  !corporateCategoryOne f && basicProcedures p && verificationRequestSatisfied request

example : categoryTwoMeasures ⟨false, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨true, true⟩ = true := by decide
example : categoryTwoMeasures ⟨false, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨true, false⟩ = false := by decide
example : categoryTwoMeasures ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, true⟩ ⟨true, true⟩ = false := by decide

def decreeCorporateMeasures (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  categoryOneMeasures f p sys request daily reporter || categoryTwoMeasures f p request

example : decreeCorporateMeasures ⟨false, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨false, false⟩ = true := by decide
example : decreeCorporateMeasures ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨false, false⟩ = false := by decide
example : decreeCorporateMeasures ⟨true, false, false, true, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false⟩ = true := by decide

def corporateDecreeMeasuresDutySatisfied (subject : CorporationSubjectFacts) (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  !corporateMeasuresRequired subject || decreeCorporateMeasures f p sys request daily reporter

example : corporateDecreeMeasuresDutySatisfied ⟨true, true, true⟩ ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, true⟩ ⟨true, true, true, true⟩ ⟨true, true⟩ ⟨true, true, true, true, true⟩ ⟨true, true⟩ = true := by decide
example : corporateDecreeMeasuresDutySatisfied ⟨true, true, true⟩ ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨true, true⟩ = false := by decide
example : corporateDecreeMeasuresDutySatisfied ⟨true, true, false⟩ ⟨true, false, false, false, false⟩ ⟨true, true, true, true, true, true, true, false⟩ ⟨false, false, false, false⟩ ⟨true, true⟩ ⟨false, false, false, false, false⟩ ⟨true, true⟩ = true := by decide

structure BrokerSubjectFacts where
  isInvestmentBroker : Bool
  entrustedShortSaleByCorporation : Bool
  entrustedBorrowedShortSaleByCorporation : Bool

def brokerMeasuresRequired (f : BrokerSubjectFacts) : Bool :=
  f.isInvestmentBroker && f.entrustedShortSaleByCorporation

example : brokerMeasuresRequired ⟨true, true, false⟩ = true := by decide
example : brokerMeasuresRequired ⟨true, false, false⟩ = false := by decide
example : brokerMeasuresRequired ⟨false, true, true⟩ = false := by decide

def brokerVerificationRequired (f : BrokerSubjectFacts) : Bool :=
  brokerMeasuresRequired f && f.entrustedBorrowedShortSaleByCorporation

example : brokerVerificationRequired ⟨true, true, true⟩ = true := by decide
example : brokerVerificationRequired ⟨true, true, false⟩ = false := by decide

def verificationCycleIsTwelveMonths (calendarMonths : Nat) : Bool :=
  decide (calendarMonths = 12)

example : verificationCycleIsTwelveMonths 12 = true := by decide
example : verificationCycleIsTwelveMonths 13 = false := by decide
example : verificationCycleIsTwelveMonths 11 = false := by decide

def resultSubmissionWithinOneMonth (calendarMonthsRoundedUp : Nat) : Bool :=
  decide (calendarMonthsRoundedUp <= 1)

example : resultSubmissionWithinOneMonth 1 = true := by decide
example : resultSubmissionWithinOneMonth 2 = false := by decide
example : resultSubmissionWithinOneMonth 0 = true := by decide

structure BrokerVerificationFacts where
  checkedWhetherCorporationImplementedDecreeMeasures : Bool
  verifiedEveryTwelveMonths : Bool
  verificationResultSubmittedToFssGovernor : Bool
  resultSubmittedWithinOneMonthAfterVerification : Bool

def brokerVerificationRequirements (f : BrokerVerificationFacts) : Bool :=
  f.checkedWhetherCorporationImplementedDecreeMeasures && f.verifiedEveryTwelveMonths &&
    f.verificationResultSubmittedToFssGovernor && f.resultSubmittedWithinOneMonthAfterVerification

example : brokerVerificationRequirements ⟨true, true, true, true⟩ = true := by decide
example : brokerVerificationRequirements ⟨true, true, true, false⟩ = false := by decide
example : brokerVerificationRequirements ⟨false, true, true, true⟩ = false := by decide
example : brokerVerificationRequirements ⟨true, false, true, true⟩ = false := by decide

def brokerDecreeVerificationDutySatisfied (subject : BrokerSubjectFacts) (f : BrokerVerificationFacts) : Bool :=
  !brokerVerificationRequired subject || brokerVerificationRequirements f

example : brokerDecreeVerificationDutySatisfied ⟨true, true, true⟩ ⟨true, true, true, true⟩ = true := by decide
example : brokerDecreeVerificationDutySatisfied ⟨true, true, true⟩ ⟨true, true, false, true⟩ = false := by decide
example : brokerDecreeVerificationDutySatisfied ⟨true, true, false⟩ ⟨false, false, false, false⟩ = true := by decide

end KR.Act_010513.Art_180_6
