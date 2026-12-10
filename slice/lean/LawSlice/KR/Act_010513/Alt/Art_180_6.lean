-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 6묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 6묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_180_6

namespace KR.Act_010513.Art_180_6.Alt

open LawSlice
open KR.Act_010513.Art_180_6

def decreeListedSecurity (listedShareCertificate : Bool) : Bool :=
  listedShareCertificate

def corporateMeasuresRequired (f : CorporationSubjectFacts) : Bool :=
  f.isCorporation &&
    f.intendsBorrowedShortSale &&
    decreeListedSecurity f.listedShareCertificate

def corporateCategoryOne (f : CategoryFacts) : Bool :=
  f.netPositionReportingCorporation ||
    f.doesDecree208_2Para1Item2Trade ||
    f.doesDecree208_2Para1Item3Trade

def preTransferExemption (f : CategoryFacts) : Bool :=
  f.listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeBorrowedShortSale ||
    f.listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeEntrustingBorrowedShortSale

def shortSaleRecordTermAtLeastFiveYears (calendarYears : Nat) : Bool :=
  decide (5 ≤ calendarYears)

def basicProcedures (f : ProcedureFacts) : Bool :=
  f.personnelStandardsAndProceduresEstablished &&
  f.rolesAndResponsibilitiesCovered &&
  f.balancesByIssueManagementCovered &&
  f.shortSaleTransactionsRecordingAndRetentionCovered &&
  f.lendingInfoRecordingAndRetentionCovered &&
  f.otherFscNotifiedMattersRecordingAndRetentionCovered &&
  f.shortSaleRecordTermAtLeastFiveYears

def fullProcedures (f : ProcedureFacts) : Bool :=
  f.personnelStandardsAndProceduresEstablished &&
  f.rolesAndResponsibilitiesCovered &&
  f.balancesByIssueManagementCovered &&
  f.shortSaleTransactionsRecordingAndRetentionCovered &&
  f.lendingInfoRecordingAndRetentionCovered &&
  f.otherFscNotifiedMattersRecordingAndRetentionCovered &&
  f.shortSaleRecordTermAtLeastFiveYears &&
  f.systemEstablishmentAndOperationCovered

def systemRequirements (f : SystemFacts) : Bool :=
  f.computerSystemEstablished &&
  f.computerSystemOperated &&
  f.managesBalancesByIssue &&
  f.canBlockNakedShortSales

def verificationRequestSatisfied (f : VerificationRequestFacts) : Bool :=
  if f.investmentBrokerEntrustedWithBorrowedShortSaleRequestedForParagraphThreeVerification then
    f.requestedMaterialsSubmitted
  else
    true

def withinNextTwoBusinessDays (elapsedBusinessDays : Nat) : Bool :=
  decide (elapsedBusinessDays ≤ 2)

def dailySubmissionRequirements (f : DailySubmissionFacts) : Bool :=
  f.balancesByIssueInfoSubmitted &&
  f.lendingInfoSubmitted &&
  f.otherKrxRequestedInfoSubmitted &&
  f.submittedToKrx &&
  f.bySecondNextBusinessDay

def reporterNotificationSatisfied (f : ReporterNotificationFacts) : Bool :=
  if f.becameNetPositionReportingCorporation then
    f.investmentBrokerNotifiedOfBecomingNetPositionReportingCorporation
  else
    true

def categoryOneMeasures (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  corporateCategoryOne f &&
  (if preTransferExemption f then
    basicProcedures p &&
    verificationRequestSatisfied request &&
    reporterNotificationSatisfied reporter
  else
    fullProcedures p &&
    systemRequirements sys &&
    verificationRequestSatisfied request &&
    dailySubmissionRequirements daily &&
    reporterNotificationSatisfied reporter)

def categoryTwoMeasures (f : CategoryFacts) (p : ProcedureFacts) (request : VerificationRequestFacts) : Bool :=
  !corporateCategoryOne f &&
  basicProcedures p &&
  verificationRequestSatisfied request

def decreeCorporateMeasures (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  if corporateCategoryOne f then
    categoryOneMeasures f p sys request daily reporter
  else
    categoryTwoMeasures f p request

def corporateDecreeMeasuresDutySatisfied (subject : CorporationSubjectFacts) (f : CategoryFacts) (p : ProcedureFacts) (sys : SystemFacts) (request : VerificationRequestFacts) (daily : DailySubmissionFacts) (reporter : ReporterNotificationFacts) : Bool :=
  if corporateMeasuresRequired subject then
    decreeCorporateMeasures f p sys request daily reporter
  else
    true

def brokerMeasuresRequired (f : BrokerSubjectFacts) : Bool :=
  f.isInvestmentBroker && f.entrustedShortSaleByCorporation

def brokerVerificationRequired (f : BrokerSubjectFacts) : Bool :=
  f.isInvestmentBroker && f.entrustedBorrowedShortSaleByCorporation

def verificationCycleIsTwelveMonths (calendarMonths : Nat) : Bool :=
  decide (calendarMonths = 12)

def resultSubmissionWithinOneMonth (calendarMonthsRoundedUp : Nat) : Bool :=
  decide (calendarMonthsRoundedUp ≤ 1)

def brokerVerificationRequirements (f : BrokerVerificationFacts) : Bool :=
  f.checkedWhetherCorporationImplementedDecreeMeasures &&
    f.verifiedEveryTwelveMonths &&
    f.verificationResultSubmittedToFssGovernor &&
    f.resultSubmittedWithinOneMonthAfterVerification

def brokerDecreeVerificationDutySatisfied (subject : BrokerSubjectFacts) (f : BrokerVerificationFacts) : Bool :=
  if brokerVerificationRequired subject then
    brokerVerificationRequirements f
  else
    true

end KR.Act_010513.Art_180_6.Alt
