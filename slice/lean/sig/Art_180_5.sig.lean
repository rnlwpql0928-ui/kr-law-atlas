import LawSlice.Basic

namespace KR.Act_010513.Art_180_5

structure LendingInfoFacts where
  contractTimeRetained : Bool
  counterpartyIsCorporation : Bool
  individualNameRetained : Bool
  corporateNameRetained : Bool
  contractedSecurityRetained : Bool
  contractedQuantityRetained : Bool
  settlementDateRetained : Bool
  lendingPeriodRetained : Bool
  lendingFeeRateRetained : Bool
  fscNotifiedAnalogousInfoRetained : Bool

-- nodes: KR:decree:010817:20261209#208_5-1 KR:decree:010817:20261209#208_5-1-1 KR:decree:010817:20261209#208_5-1-2 KR:decree:010817:20261209#208_5-1-3 KR:decree:010817:20261209#208_5-1-4 KR:decree:010817:20261209#208_5-1-5 KR:decree:010817:20261209#208_5-1-6
def lendingInfoComplete (f : LendingInfoFacts) : Bool :=
  BODY

structure RetentionMethodFacts where
  electronicRetentionThroughInformationProcessingDevice : Bool
  facilitiesOrSystemPreventingForgeryAlterationOrDamage : Bool
  proceduresAndStandardsPreventingIllegalAccess : Bool
  fscNotifiedAnalogousEfficientRetentionRequirementsMet : Bool

-- nodes: KR:decree:010817:20261209#208_5-2 KR:decree:010817:20261209#208_5-2-1 KR:decree:010817:20261209#208_5-2-2 KR:decree:010817:20261209#208_5-2-3 KR:decree:010817:20261209#208_5-2-4
def retentionMethod (f : RetentionMethodFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_5-1
def retentionTermAtLeastFiveYears (calendarYears : Nat) : Bool :=
  BODY

structure RetentionSubjectFacts where
  enteredListedSecuritiesLendingContract : Bool
  borrowedShortSalePurpose : Bool

-- nodes: KR:act:010513:20261209#180_5-1
def retentionRequired (f : RetentionSubjectFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_5-1 KR:decree:010817:20261209#208_5-1 KR:decree:010817:20261209#208_5-2
def retentionDutySatisfied (f : RetentionSubjectFacts) (info : LendingInfoFacts) (method : RetentionMethodFacts) (retainedForRequiredFiveYears : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_5-2 KR:act:010513:20261209#180_5-1
def submissionRequired (f : RetentionSubjectFacts) (fscAndExchangeRequest : Bool) : Bool :=
  BODY

structure SubmissionFacts where
  fscAndExchangeRequest : Bool
  requestedMaterialsSubmitted : Bool
  submittedWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#180_5-2 KR:act:010513:20261209#180_5-1
def submissionDutySatisfied (f : RetentionSubjectFacts) (s : SubmissionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_6-1
def decreeListedSecurity (listedShareCertificate : Bool) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_6-2-1
def repaymentPeriodWithinNinetyDays (calendarDays : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_6-2-1
def totalRepaymentWithinTwelveMonths (calendarMonthsRoundedUp : Nat) : Bool :=
  BODY

structure OrdinaryRepaymentFacts where
  agreedRepaymentPeriodWithinNinetyDays : Bool
  periodExtended : Bool
  totalRepaymentWithinTwelveMonths : Bool

-- nodes: KR:decree:010817:20261209#208_6-2-1
def ordinaryRepaymentStandard (f : OrdinaryRepaymentFacts) : Bool :=
  BODY

structure ExceptionalRepaymentFacts where
  repayableListedShareTradingSuspendedOnScheduledEndDay : Bool
  repayableListedShareDelistedOnScheduledEndDay : Bool
  unableToBuyOnMarketBecauseOfSuspensionOrDelisting : Bool
  unableToTransferBetweenAccountsBecauseOfSuspensionOrDelisting : Bool
  adjustedEndIsThirdBusinessDayAfterCauseEnds : Bool

-- nodes: KR:decree:010817:20261209#208_6-2-2
def exceptionalRepaymentCase (f : ExceptionalRepaymentFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_6-2-2
def endOnThirdBusinessDay (endIsBusinessDay : Bool) (businessDayOrdinalAfterCauseEnds : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_6-2 KR:decree:010817:20261209#208_6-2-1 KR:decree:010817:20261209#208_6-2-2
def repaymentStandard (normal : OrdinaryRepaymentFacts) (exceptional : ExceptionalRepaymentFacts) : Bool :=
  BODY

structure RepaymentContractFacts where
  intendsLendingContract : Bool
  borrowedShortSalePurpose : Bool
  listedShareCertificate : Bool
  repaymentPeriodSetInContract : Bool

-- nodes: KR:act:010513:20261209#180_5-3 KR:decree:010817:20261209#208_6-1
def repaymentPeriodRequired (f : RepaymentContractFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_5-3 KR:decree:010817:20261209#208_6-1 KR:decree:010817:20261209#208_6-2
def repaymentContractDutySatisfied (f : RepaymentContractFacts) (normal : OrdinaryRepaymentFacts) (exceptional : ExceptionalRepaymentFacts) : Bool :=
  BODY

structure ContractManagementFacts where
  intendsSecuritiesLendingBrokerageOrArrangementOrAgency : Bool
  borrowerEnteredContractForBorrowedShortSale : Bool
  separatelyManagedSoParagraphThreeRepaymentPeriodApplies : Bool

-- nodes: KR:act:010513:20261209#180_5-4
def separateManagementRequired (f : ContractManagementFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_5-4
def separateManagementDutySatisfied (f : ContractManagementFacts) : Bool :=
  BODY

end KR.Act_010513.Art_180_5
