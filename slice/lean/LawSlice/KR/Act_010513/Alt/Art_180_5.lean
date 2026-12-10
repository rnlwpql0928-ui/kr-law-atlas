-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 4묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 5묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_180_5

namespace KR.Act_010513.Art_180_5.Alt

open LawSlice
open KR.Act_010513.Art_180_5

def lendingInfoComplete (f : LendingInfoFacts) : Bool :=
  f.contractTimeRetained &&
  (if f.counterpartyIsCorporation then f.corporateNameRetained else f.individualNameRetained) &&
  f.contractedSecurityRetained &&
  f.contractedQuantityRetained &&
  f.settlementDateRetained &&
  f.lendingPeriodRetained &&
  f.lendingFeeRateRetained &&
  f.fscNotifiedAnalogousInfoRetained

def retentionMethod (f : RetentionMethodFacts) : Bool :=
  f.electronicRetentionThroughInformationProcessingDevice &&
  f.facilitiesOrSystemPreventingForgeryAlterationOrDamage &&
  f.proceduresAndStandardsPreventingIllegalAccess &&
  f.fscNotifiedAnalogousEfficientRetentionRequirementsMet

def retentionTermAtLeastFiveYears (calendarYears : Nat) : Bool :=
  decide (5 ≤ calendarYears)

def retentionRequired (f : RetentionSubjectFacts) : Bool :=
  f.enteredListedSecuritiesLendingContract &&
  f.borrowedShortSalePurpose

def retentionDutySatisfied (f : RetentionSubjectFacts) (info : LendingInfoFacts) (method : RetentionMethodFacts) (retainedForRequiredFiveYears : Bool) : Bool :=
  if retentionRequired f then
    lendingInfoComplete info && retentionMethod method && retainedForRequiredFiveYears
  else
    true

def submissionRequired (f : RetentionSubjectFacts) (fscAndExchangeRequest : Bool) : Bool :=
  retentionRequired f && fscAndExchangeRequest

def submissionDutySatisfied (f : RetentionSubjectFacts) (s : SubmissionFacts) : Bool :=
  if submissionRequired f s.fscAndExchangeRequest then
    s.requestedMaterialsSubmitted && s.submittedWithoutDelay
  else
    true

def decreeListedSecurity (listedShareCertificate : Bool) : Bool :=
  listedShareCertificate

def repaymentPeriodWithinNinetyDays (calendarDays : Nat) : Bool :=
  decide (calendarDays ≤ 90)

def totalRepaymentWithinTwelveMonths (calendarMonthsRoundedUp : Nat) : Bool :=
  decide (calendarMonthsRoundedUp ≤ 12)

def ordinaryRepaymentStandard (f : OrdinaryRepaymentFacts) : Bool :=
  f.agreedRepaymentPeriodWithinNinetyDays &&
    (!f.periodExtended || f.totalRepaymentWithinTwelveMonths)

def exceptionalRepaymentCase (f : ExceptionalRepaymentFacts) : Bool :=
  (f.repayableListedShareTradingSuspendedOnScheduledEndDay ||
    f.repayableListedShareDelistedOnScheduledEndDay) &&
  (f.unableToBuyOnMarketBecauseOfSuspensionOrDelisting ||
    f.unableToTransferBetweenAccountsBecauseOfSuspensionOrDelisting)

def endOnThirdBusinessDay (endIsBusinessDay : Bool) (businessDayOrdinalAfterCauseEnds : Nat) : Bool :=
  endIsBusinessDay && decide (businessDayOrdinalAfterCauseEnds = 3)

def repaymentStandard (normal : OrdinaryRepaymentFacts) (exceptional : ExceptionalRepaymentFacts) : Bool :=
  if exceptionalRepaymentCase exceptional then
    exceptional.adjustedEndIsThirdBusinessDayAfterCauseEnds
  else
    ordinaryRepaymentStandard normal

def repaymentPeriodRequired (f : RepaymentContractFacts) : Bool :=
  f.intendsLendingContract &&
    f.borrowedShortSalePurpose &&
    decreeListedSecurity f.listedShareCertificate

def repaymentContractDutySatisfied (f : RepaymentContractFacts) (normal : OrdinaryRepaymentFacts) (exceptional : ExceptionalRepaymentFacts) : Bool :=
  if repaymentPeriodRequired f then
    f.repaymentPeriodSetInContract && repaymentStandard normal exceptional
  else
    true

def separateManagementRequired (f : ContractManagementFacts) : Bool :=
  f.intendsSecuritiesLendingBrokerageOrArrangementOrAgency &&
  f.borrowerEnteredContractForBorrowedShortSale

def separateManagementDutySatisfied (f : ContractManagementFacts) : Bool :=
  !(separateManagementRequired f) ||
  f.separatelyManagedSoParagraphThreeRepaymentPeriodApplies

end KR.Act_010513.Art_180_5.Alt
