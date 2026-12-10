/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=180_5 block_sha256=ddcdd54687b402a9e2c794060642621c749de2d7b216cc6d327de31d3e3d71d6
@source law_id=010817 mst=292487 ef_yd=20261209 article=208_5 block_sha256=4aac044ff8966a3fc5df506ce0b4fd0e5c87ffd7c093ab8cea995873f8287358
@source law_id=010817 mst=292487 ef_yd=20261209 article=208_6 block_sha256=c757a8a29bfa00ed0bc4bffd3662b93a05d1faacb6fcd33661d46cb0009f27a7
-/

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

def lendingInfoComplete (f : LendingInfoFacts) : Bool :=
  f.contractTimeRetained && (if f.counterpartyIsCorporation then f.corporateNameRetained else f.individualNameRetained) &&
    f.contractedSecurityRetained && f.contractedQuantityRetained && f.settlementDateRetained &&
    f.lendingPeriodRetained && f.lendingFeeRateRetained && f.fscNotifiedAnalogousInfoRetained

example : lendingInfoComplete ⟨true, false, true, false, true, true, true, true, true, true⟩ = true := by decide
example : lendingInfoComplete ⟨true, true, true, false, true, true, true, true, true, true⟩ = false := by decide
example : lendingInfoComplete ⟨true, true, false, true, true, true, true, true, true, true⟩ = true := by decide
example : lendingInfoComplete ⟨true, false, true, false, true, false, true, true, true, true⟩ = false := by decide
example : lendingInfoComplete ⟨true, false, true, false, true, true, true, true, true, false⟩ = false := by decide

structure RetentionMethodFacts where
  electronicRetentionThroughInformationProcessingDevice : Bool
  facilitiesOrSystemPreventingForgeryAlterationOrDamage : Bool
  proceduresAndStandardsPreventingIllegalAccess : Bool
  fscNotifiedAnalogousEfficientRetentionRequirementsMet : Bool

def retentionMethod (f : RetentionMethodFacts) : Bool :=
  f.electronicRetentionThroughInformationProcessingDevice && f.facilitiesOrSystemPreventingForgeryAlterationOrDamage &&
    f.proceduresAndStandardsPreventingIllegalAccess && f.fscNotifiedAnalogousEfficientRetentionRequirementsMet

example : retentionMethod ⟨true, true, true, true⟩ = true := by decide
example : retentionMethod ⟨true, false, true, true⟩ = false := by decide
example : retentionMethod ⟨false, true, true, true⟩ = false := by decide
example : retentionMethod ⟨true, true, false, true⟩ = false := by decide
example : retentionMethod ⟨true, true, true, false⟩ = false := by decide

def retentionTermAtLeastFiveYears (calendarYears : Nat) : Bool :=
  decide (5 <= calendarYears)

example : retentionTermAtLeastFiveYears 5 = true := by decide
example : retentionTermAtLeastFiveYears 4 = false := by decide
example : retentionTermAtLeastFiveYears 6 = true := by decide

structure RetentionSubjectFacts where
  enteredListedSecuritiesLendingContract : Bool
  borrowedShortSalePurpose : Bool

def retentionRequired (f : RetentionSubjectFacts) : Bool :=
  f.enteredListedSecuritiesLendingContract && f.borrowedShortSalePurpose

example : retentionRequired ⟨true, true⟩ = true := by decide
example : retentionRequired ⟨true, false⟩ = false := by decide

def retentionDutySatisfied (f : RetentionSubjectFacts) (info : LendingInfoFacts) (method : RetentionMethodFacts) (retainedForRequiredFiveYears : Bool) : Bool :=
  !retentionRequired f || (lendingInfoComplete info && retentionMethod method && retainedForRequiredFiveYears)

example : retentionDutySatisfied ⟨true, true⟩ ⟨true, false, true, false, true, true, true, true, true, true⟩ ⟨true, true, true, true⟩ true = true := by decide
example : retentionDutySatisfied ⟨true, true⟩ ⟨true, false, true, false, true, true, true, true, true, true⟩ ⟨true, true, true, true⟩ false = false := by decide
example : retentionDutySatisfied ⟨false, true⟩ ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false⟩ false = true := by decide
example : retentionDutySatisfied ⟨true, true⟩ ⟨true, false, true, false, true, true, false, true, true, true⟩ ⟨true, true, true, true⟩ true = false := by decide

def submissionRequired (f : RetentionSubjectFacts) (fscAndExchangeRequest : Bool) : Bool :=
  retentionRequired f && fscAndExchangeRequest

example : submissionRequired ⟨true, true⟩ true = true := by decide
example : submissionRequired ⟨true, false⟩ true = false := by decide
example : submissionRequired ⟨true, true⟩ false = false := by decide

structure SubmissionFacts where
  fscAndExchangeRequest : Bool
  requestedMaterialsSubmitted : Bool
  submittedWithoutDelay : Bool

def submissionDutySatisfied (f : RetentionSubjectFacts) (s : SubmissionFacts) : Bool :=
  !submissionRequired f s.fscAndExchangeRequest || (s.requestedMaterialsSubmitted && s.submittedWithoutDelay)

example : submissionDutySatisfied ⟨true, true⟩ ⟨true, true, true⟩ = true := by decide
example : submissionDutySatisfied ⟨true, true⟩ ⟨true, true, false⟩ = false := by decide
example : submissionDutySatisfied ⟨true, true⟩ ⟨true, false, true⟩ = false := by decide
example : submissionDutySatisfied ⟨true, false⟩ ⟨true, false, false⟩ = true := by decide

def decreeListedSecurity (listedShareCertificate : Bool) : Bool :=
  listedShareCertificate

example : decreeListedSecurity true = true := by decide
example : decreeListedSecurity false = false := by decide

def repaymentPeriodWithinNinetyDays (calendarDays : Nat) : Bool :=
  decide (calendarDays <= 90)

example : repaymentPeriodWithinNinetyDays 90 = true := by decide
example : repaymentPeriodWithinNinetyDays 91 = false := by decide
example : repaymentPeriodWithinNinetyDays 89 = true := by decide

def totalRepaymentWithinTwelveMonths (calendarMonthsRoundedUp : Nat) : Bool :=
  decide (calendarMonthsRoundedUp <= 12)

example : totalRepaymentWithinTwelveMonths 12 = true := by decide
example : totalRepaymentWithinTwelveMonths 13 = false := by decide

structure OrdinaryRepaymentFacts where
  agreedRepaymentPeriodWithinNinetyDays : Bool
  periodExtended : Bool
  totalRepaymentWithinTwelveMonths : Bool

def ordinaryRepaymentStandard (f : OrdinaryRepaymentFacts) : Bool :=
  f.agreedRepaymentPeriodWithinNinetyDays && (!f.periodExtended || f.totalRepaymentWithinTwelveMonths)

example : ordinaryRepaymentStandard ⟨true, true, true⟩ = true := by decide
example : ordinaryRepaymentStandard ⟨true, true, false⟩ = false := by decide
example : ordinaryRepaymentStandard ⟨false, false, true⟩ = false := by decide
example : ordinaryRepaymentStandard ⟨true, false, false⟩ = true := by decide

structure ExceptionalRepaymentFacts where
  repayableListedShareTradingSuspendedOnScheduledEndDay : Bool
  repayableListedShareDelistedOnScheduledEndDay : Bool
  unableToBuyOnMarketBecauseOfSuspensionOrDelisting : Bool
  unableToTransferBetweenAccountsBecauseOfSuspensionOrDelisting : Bool
  adjustedEndIsThirdBusinessDayAfterCauseEnds : Bool

def exceptionalRepaymentCase (f : ExceptionalRepaymentFacts) : Bool :=
  (f.repayableListedShareTradingSuspendedOnScheduledEndDay || f.repayableListedShareDelistedOnScheduledEndDay) &&
    (f.unableToBuyOnMarketBecauseOfSuspensionOrDelisting || f.unableToTransferBetweenAccountsBecauseOfSuspensionOrDelisting)

example : exceptionalRepaymentCase ⟨true, false, true, false, false⟩ = true := by decide
example : exceptionalRepaymentCase ⟨true, false, false, false, true⟩ = false := by decide
example : exceptionalRepaymentCase ⟨false, true, false, true, false⟩ = true := by decide
example : exceptionalRepaymentCase ⟨false, false, true, true, true⟩ = false := by decide

def endOnThirdBusinessDay (endIsBusinessDay : Bool) (businessDayOrdinalAfterCauseEnds : Nat) : Bool :=
  endIsBusinessDay && decide (businessDayOrdinalAfterCauseEnds = 3)

example : endOnThirdBusinessDay true 3 = true := by decide
example : endOnThirdBusinessDay true 4 = false := by decide
example : endOnThirdBusinessDay true 2 = false := by decide
example : endOnThirdBusinessDay false 3 = false := by decide

def repaymentStandard (normal : OrdinaryRepaymentFacts) (exceptional : ExceptionalRepaymentFacts) : Bool :=
  if exceptionalRepaymentCase exceptional then exceptional.adjustedEndIsThirdBusinessDayAfterCauseEnds
  else ordinaryRepaymentStandard normal

example : repaymentStandard ⟨false, true, false⟩ ⟨true, false, true, false, true⟩ = true := by decide
example : repaymentStandard ⟨true, true, true⟩ ⟨false, true, false, true, false⟩ = false := by decide
example : repaymentStandard ⟨true, false, true⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : repaymentStandard ⟨true, true, false⟩ ⟨false, false, false, false, true⟩ = false := by decide

structure RepaymentContractFacts where
  intendsLendingContract : Bool
  borrowedShortSalePurpose : Bool
  listedShareCertificate : Bool
  repaymentPeriodSetInContract : Bool

def repaymentPeriodRequired (f : RepaymentContractFacts) : Bool :=
  f.intendsLendingContract && f.borrowedShortSalePurpose && decreeListedSecurity f.listedShareCertificate

example : repaymentPeriodRequired ⟨true, true, true, false⟩ = true := by decide
example : repaymentPeriodRequired ⟨true, true, false, true⟩ = false := by decide

def repaymentContractDutySatisfied (f : RepaymentContractFacts) (normal : OrdinaryRepaymentFacts) (exceptional : ExceptionalRepaymentFacts) : Bool :=
  !repaymentPeriodRequired f || (f.repaymentPeriodSetInContract && repaymentStandard normal exceptional)

example : repaymentContractDutySatisfied ⟨true, true, true, true⟩ ⟨true, true, true⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : repaymentContractDutySatisfied ⟨true, true, true, false⟩ ⟨true, true, true⟩ ⟨false, false, false, false, false⟩ = false := by decide
example : repaymentContractDutySatisfied ⟨true, true, true, true⟩ ⟨false, true, false⟩ ⟨false, true, true, false, true⟩ = true := by decide
example : repaymentContractDutySatisfied ⟨true, true, true, true⟩ ⟨true, true, false⟩ ⟨false, false, false, false, false⟩ = false := by decide

structure ContractManagementFacts where
  intendsSecuritiesLendingBrokerageOrArrangementOrAgency : Bool
  borrowerEnteredContractForBorrowedShortSale : Bool
  separatelyManagedSoParagraphThreeRepaymentPeriodApplies : Bool

def separateManagementRequired (f : ContractManagementFacts) : Bool :=
  f.intendsSecuritiesLendingBrokerageOrArrangementOrAgency && f.borrowerEnteredContractForBorrowedShortSale

example : separateManagementRequired ⟨true, true, false⟩ = true := by decide
example : separateManagementRequired ⟨true, false, true⟩ = false := by decide

def separateManagementDutySatisfied (f : ContractManagementFacts) : Bool :=
  !separateManagementRequired f || f.separatelyManagedSoParagraphThreeRepaymentPeriodApplies

example : separateManagementDutySatisfied ⟨true, true, true⟩ = true := by decide
example : separateManagementDutySatisfied ⟨true, true, false⟩ = false := by decide
example : separateManagementDutySatisfied ⟨false, true, false⟩ = true := by decide

end KR.Act_010513.Art_180_5
