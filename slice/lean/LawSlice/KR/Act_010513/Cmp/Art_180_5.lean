import LawSlice.KR.Act_010513.Art_180_5
import LawSlice.KR.Act_010513.Alt.Art_180_5

namespace KR.Act_010513.Art_180_5.Cmp

-- Generated from the BODY signatures and their SCOPE nodes.
-- Finite products up to 65536 inputs are exhaustive; larger Boolean products
-- use both uniform bases with zero, one, or two distinct field flips.
-- Numeric arguments use 0 and the neighbors of every decimal integer in the
-- linked text (including references and amendment metadata); Nat drops negatives.
private def boolValues : List Bool := [true, false]

private def flipped (n : Nat) (base : Bool) (flips : List Nat) : List Bool :=
  (List.range n).map fun i => if flips.contains i then !base else base

private def flipVectors (n : Nat) : List (List Bool) :=
  boolValues.flatMap fun base =>
    let positions := List.range n
    [flipped n base []] ++
      positions.map (fun i => flipped n base [i]) ++
      positions.flatMap (fun i =>
        (positions.filter fun j => decide (i < j)).map fun j => flipped n base [i, j])

private structure Comparison where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : List String

private def compareInputs {Input : Type} (name : String) (exhaustive : Bool)
    (inputs : List Input) (a b : Input → Bool) (showInput : Input → String) : Comparison := Id.run do
  let mut diff := 0
  let mut witnesses : List String := []
  for input in inputs do
    let av := a input
    let bv := b input
    if av != bv then
      diff := diff + 1
      if diff <= 5 then
        witnesses := witnesses ++ [s!"DIFF {name} A={av} B={bv} input={showInput input}"]
  return ⟨name, inputs.length, diff, exhaustive, witnesses⟩

private def reportComparison (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for witness in r.witnesses do
    IO.println witness

private def allLendingInfoFacts : List LendingInfoFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.flatMap fun b4 =>
            boolValues.flatMap fun b5 =>
              boolValues.flatMap fun b6 =>
                boolValues.flatMap fun b7 =>
                  boolValues.flatMap fun b8 =>
                    boolValues.map fun b9 =>
                      ⟨b0, b1, b2, b3, b4, b5, b6, b7, b8, b9⟩

private def renderLendingInfoFacts (x : LendingInfoFacts) : String :=
  s!"contractTimeRetained={x.contractTimeRetained}, counterpartyIsCorporation={x.counterpartyIsCorporation}, individualNameRetained={x.individualNameRetained}, corporateNameRetained={x.corporateNameRetained}, contractedSecurityRetained={x.contractedSecurityRetained}, contractedQuantityRetained={x.contractedQuantityRetained}, settlementDateRetained={x.settlementDateRetained}, lendingPeriodRetained={x.lendingPeriodRetained}, lendingFeeRateRetained={x.lendingFeeRateRetained}, fscNotifiedAnalogousInfoRetained={x.fscNotifiedAnalogousInfoRetained}"

private def allRetentionMethodFacts : List RetentionMethodFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.map fun b3 =>
          ⟨b0, b1, b2, b3⟩

private def renderRetentionMethodFacts (x : RetentionMethodFacts) : String :=
  s!"electronicRetentionThroughInformationProcessingDevice={x.electronicRetentionThroughInformationProcessingDevice}, facilitiesOrSystemPreventingForgeryAlterationOrDamage={x.facilitiesOrSystemPreventingForgeryAlterationOrDamage}, proceduresAndStandardsPreventingIllegalAccess={x.proceduresAndStandardsPreventingIllegalAccess}, fscNotifiedAnalogousEfficientRetentionRequirementsMet={x.fscNotifiedAnalogousEfficientRetentionRequirementsMet}"

private def allRetentionSubjectFacts : List RetentionSubjectFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.map fun b1 =>
      ⟨b0, b1⟩

private def renderRetentionSubjectFacts (x : RetentionSubjectFacts) : String :=
  s!"enteredListedSecuritiesLendingContract={x.enteredListedSecuritiesLendingContract}, borrowedShortSalePurpose={x.borrowedShortSalePurpose}"

private def allSubmissionFacts : List SubmissionFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.map fun b2 =>
        ⟨b0, b1, b2⟩

private def renderSubmissionFacts (x : SubmissionFacts) : String :=
  s!"fscAndExchangeRequest={x.fscAndExchangeRequest}, requestedMaterialsSubmitted={x.requestedMaterialsSubmitted}, submittedWithoutDelay={x.submittedWithoutDelay}"

private def allOrdinaryRepaymentFacts : List OrdinaryRepaymentFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.map fun b2 =>
        ⟨b0, b1, b2⟩

private def renderOrdinaryRepaymentFacts (x : OrdinaryRepaymentFacts) : String :=
  s!"agreedRepaymentPeriodWithinNinetyDays={x.agreedRepaymentPeriodWithinNinetyDays}, periodExtended={x.periodExtended}, totalRepaymentWithinTwelveMonths={x.totalRepaymentWithinTwelveMonths}"

private def allExceptionalRepaymentFacts : List ExceptionalRepaymentFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.map fun b4 =>
            ⟨b0, b1, b2, b3, b4⟩

private def renderExceptionalRepaymentFacts (x : ExceptionalRepaymentFacts) : String :=
  s!"repayableListedShareTradingSuspendedOnScheduledEndDay={x.repayableListedShareTradingSuspendedOnScheduledEndDay}, repayableListedShareDelistedOnScheduledEndDay={x.repayableListedShareDelistedOnScheduledEndDay}, unableToBuyOnMarketBecauseOfSuspensionOrDelisting={x.unableToBuyOnMarketBecauseOfSuspensionOrDelisting}, unableToTransferBetweenAccountsBecauseOfSuspensionOrDelisting={x.unableToTransferBetweenAccountsBecauseOfSuspensionOrDelisting}, adjustedEndIsThirdBusinessDayAfterCauseEnds={x.adjustedEndIsThirdBusinessDayAfterCauseEnds}"

private def allRepaymentContractFacts : List RepaymentContractFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.map fun b3 =>
          ⟨b0, b1, b2, b3⟩

private def renderRepaymentContractFacts (x : RepaymentContractFacts) : String :=
  s!"intendsLendingContract={x.intendsLendingContract}, borrowedShortSalePurpose={x.borrowedShortSalePurpose}, listedShareCertificate={x.listedShareCertificate}, repaymentPeriodSetInContract={x.repaymentPeriodSetInContract}"

private def allContractManagementFacts : List ContractManagementFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.map fun b2 =>
        ⟨b0, b1, b2⟩

private def renderContractManagementFacts (x : ContractManagementFacts) : String :=
  s!"intendsSecuritiesLendingBrokerageOrArrangementOrAgency={x.intendsSecuritiesLendingBrokerageOrArrangementOrAgency}, borrowerEnteredContractForBorrowedShortSale={x.borrowerEnteredContractForBorrowedShortSale}, separatelyManagedSoParagraphThreeRepaymentPeriodApplies={x.separatelyManagedSoParagraphThreeRepaymentPeriodApplies}"

private def cases_lendingInfoComplete : List (LendingInfoFacts) :=
  allLendingInfoFacts.map fun f =>
    f

private def cmp_lendingInfoComplete : Comparison :=
  compareInputs "lendingInfoComplete" true cases_lendingInfoComplete
    (fun f => KR.Act_010513.Art_180_5.lendingInfoComplete f)
    (fun f => KR.Act_010513.Art_180_5.Alt.lendingInfoComplete f)
    (fun f => s!"f=({renderLendingInfoFacts f})")

#eval reportComparison cmp_lendingInfoComplete

private def cases_retentionMethod : List (RetentionMethodFacts) :=
  allRetentionMethodFacts.map fun f =>
    f

private def cmp_retentionMethod : Comparison :=
  compareInputs "retentionMethod" true cases_retentionMethod
    (fun f => KR.Act_010513.Art_180_5.retentionMethod f)
    (fun f => KR.Act_010513.Art_180_5.Alt.retentionMethod f)
    (fun f => s!"f=({renderRetentionMethodFacts f})")

#eval reportComparison cmp_retentionMethod

private def cases_retentionTermAtLeastFiveYears : List (Nat) :=
  ([0,4,5,6] : List Nat).map fun calendarYears =>
    calendarYears

private def cmp_retentionTermAtLeastFiveYears : Comparison :=
  compareInputs "retentionTermAtLeastFiveYears" false cases_retentionTermAtLeastFiveYears
    (fun calendarYears => KR.Act_010513.Art_180_5.retentionTermAtLeastFiveYears calendarYears)
    (fun calendarYears => KR.Act_010513.Art_180_5.Alt.retentionTermAtLeastFiveYears calendarYears)
    (fun calendarYears => s!"calendarYears={calendarYears}")

#eval reportComparison cmp_retentionTermAtLeastFiveYears

private def cases_retentionRequired : List (RetentionSubjectFacts) :=
  allRetentionSubjectFacts.map fun f =>
    f

private def cmp_retentionRequired : Comparison :=
  compareInputs "retentionRequired" true cases_retentionRequired
    (fun f => KR.Act_010513.Art_180_5.retentionRequired f)
    (fun f => KR.Act_010513.Art_180_5.Alt.retentionRequired f)
    (fun f => s!"f=({renderRetentionSubjectFacts f})")

#eval reportComparison cmp_retentionRequired

private def cases_retentionDutySatisfied : List (RetentionSubjectFacts × LendingInfoFacts × RetentionMethodFacts × Bool) :=
  (flipVectors 17).map fun v =>
    (⟨v[0]!, v[1]!⟩, ⟨v[2]!, v[3]!, v[4]!, v[5]!, v[6]!, v[7]!, v[8]!, v[9]!, v[10]!, v[11]!⟩, ⟨v[12]!, v[13]!, v[14]!, v[15]!⟩, v[16]!)

private def cmp_retentionDutySatisfied : Comparison :=
  compareInputs "retentionDutySatisfied" false cases_retentionDutySatisfied
    (fun (f, info, method, retainedForRequiredFiveYears) => KR.Act_010513.Art_180_5.retentionDutySatisfied f info method retainedForRequiredFiveYears)
    (fun (f, info, method, retainedForRequiredFiveYears) => KR.Act_010513.Art_180_5.Alt.retentionDutySatisfied f info method retainedForRequiredFiveYears)
    (fun (f, info, method, retainedForRequiredFiveYears) => s!"f=({renderRetentionSubjectFacts f}), info=({renderLendingInfoFacts info}), method=({renderRetentionMethodFacts method}), retainedForRequiredFiveYears={retainedForRequiredFiveYears}")

#eval reportComparison cmp_retentionDutySatisfied

private def cases_submissionRequired : List (RetentionSubjectFacts × Bool) :=
  allRetentionSubjectFacts.flatMap fun f =>
    boolValues.map fun fscAndExchangeRequest =>
      (f, fscAndExchangeRequest)

private def cmp_submissionRequired : Comparison :=
  compareInputs "submissionRequired" true cases_submissionRequired
    (fun (f, fscAndExchangeRequest) => KR.Act_010513.Art_180_5.submissionRequired f fscAndExchangeRequest)
    (fun (f, fscAndExchangeRequest) => KR.Act_010513.Art_180_5.Alt.submissionRequired f fscAndExchangeRequest)
    (fun (f, fscAndExchangeRequest) => s!"f=({renderRetentionSubjectFacts f}), fscAndExchangeRequest={fscAndExchangeRequest}")

#eval reportComparison cmp_submissionRequired

private def cases_submissionDutySatisfied : List (RetentionSubjectFacts × SubmissionFacts) :=
  allRetentionSubjectFacts.flatMap fun f =>
    allSubmissionFacts.map fun s =>
      (f, s)

private def cmp_submissionDutySatisfied : Comparison :=
  compareInputs "submissionDutySatisfied" true cases_submissionDutySatisfied
    (fun (f, s) => KR.Act_010513.Art_180_5.submissionDutySatisfied f s)
    (fun (f, s) => KR.Act_010513.Art_180_5.Alt.submissionDutySatisfied f s)
    (fun (f, s) => s!"f=({renderRetentionSubjectFacts f}), s=({renderSubmissionFacts s})")

#eval reportComparison cmp_submissionDutySatisfied

private def cases_decreeListedSecurity : List (Bool) :=
  boolValues.map fun listedShareCertificate =>
    listedShareCertificate

private def cmp_decreeListedSecurity : Comparison :=
  compareInputs "decreeListedSecurity" true cases_decreeListedSecurity
    (fun listedShareCertificate => KR.Act_010513.Art_180_5.decreeListedSecurity listedShareCertificate)
    (fun listedShareCertificate => KR.Act_010513.Art_180_5.Alt.decreeListedSecurity listedShareCertificate)
    (fun listedShareCertificate => s!"listedShareCertificate={listedShareCertificate}")

#eval reportComparison cmp_decreeListedSecurity

private def cases_repaymentPeriodWithinNinetyDays : List (Nat) :=
  ([0,1,2,11,12,13,89,90,91] : List Nat).map fun calendarDays =>
    calendarDays

private def cmp_repaymentPeriodWithinNinetyDays : Comparison :=
  compareInputs "repaymentPeriodWithinNinetyDays" false cases_repaymentPeriodWithinNinetyDays
    (fun calendarDays => KR.Act_010513.Art_180_5.repaymentPeriodWithinNinetyDays calendarDays)
    (fun calendarDays => KR.Act_010513.Art_180_5.Alt.repaymentPeriodWithinNinetyDays calendarDays)
    (fun calendarDays => s!"calendarDays={calendarDays}")

#eval reportComparison cmp_repaymentPeriodWithinNinetyDays

private def cases_totalRepaymentWithinTwelveMonths : List (Nat) :=
  ([0,1,2,11,12,13,89,90,91] : List Nat).map fun calendarMonthsRoundedUp =>
    calendarMonthsRoundedUp

private def cmp_totalRepaymentWithinTwelveMonths : Comparison :=
  compareInputs "totalRepaymentWithinTwelveMonths" false cases_totalRepaymentWithinTwelveMonths
    (fun calendarMonthsRoundedUp => KR.Act_010513.Art_180_5.totalRepaymentWithinTwelveMonths calendarMonthsRoundedUp)
    (fun calendarMonthsRoundedUp => KR.Act_010513.Art_180_5.Alt.totalRepaymentWithinTwelveMonths calendarMonthsRoundedUp)
    (fun calendarMonthsRoundedUp => s!"calendarMonthsRoundedUp={calendarMonthsRoundedUp}")

#eval reportComparison cmp_totalRepaymentWithinTwelveMonths

private def cases_ordinaryRepaymentStandard : List (OrdinaryRepaymentFacts) :=
  allOrdinaryRepaymentFacts.map fun f =>
    f

private def cmp_ordinaryRepaymentStandard : Comparison :=
  compareInputs "ordinaryRepaymentStandard" true cases_ordinaryRepaymentStandard
    (fun f => KR.Act_010513.Art_180_5.ordinaryRepaymentStandard f)
    (fun f => KR.Act_010513.Art_180_5.Alt.ordinaryRepaymentStandard f)
    (fun f => s!"f=({renderOrdinaryRepaymentFacts f})")

#eval reportComparison cmp_ordinaryRepaymentStandard

private def cases_exceptionalRepaymentCase : List (ExceptionalRepaymentFacts) :=
  allExceptionalRepaymentFacts.map fun f =>
    f

private def cmp_exceptionalRepaymentCase : Comparison :=
  compareInputs "exceptionalRepaymentCase" true cases_exceptionalRepaymentCase
    (fun f => KR.Act_010513.Art_180_5.exceptionalRepaymentCase f)
    (fun f => KR.Act_010513.Art_180_5.Alt.exceptionalRepaymentCase f)
    (fun f => s!"f=({renderExceptionalRepaymentFacts f})")

#eval reportComparison cmp_exceptionalRepaymentCase

private def cases_endOnThirdBusinessDay : List (Bool × Nat) :=
  boolValues.flatMap fun endIsBusinessDay =>
    ([0,1,2,3,4] : List Nat).map fun businessDayOrdinalAfterCauseEnds =>
      (endIsBusinessDay, businessDayOrdinalAfterCauseEnds)

private def cmp_endOnThirdBusinessDay : Comparison :=
  compareInputs "endOnThirdBusinessDay" false cases_endOnThirdBusinessDay
    (fun (endIsBusinessDay, businessDayOrdinalAfterCauseEnds) => KR.Act_010513.Art_180_5.endOnThirdBusinessDay endIsBusinessDay businessDayOrdinalAfterCauseEnds)
    (fun (endIsBusinessDay, businessDayOrdinalAfterCauseEnds) => KR.Act_010513.Art_180_5.Alt.endOnThirdBusinessDay endIsBusinessDay businessDayOrdinalAfterCauseEnds)
    (fun (endIsBusinessDay, businessDayOrdinalAfterCauseEnds) => s!"endIsBusinessDay={endIsBusinessDay}, businessDayOrdinalAfterCauseEnds={businessDayOrdinalAfterCauseEnds}")

#eval reportComparison cmp_endOnThirdBusinessDay

private def cases_repaymentStandard : List (OrdinaryRepaymentFacts × ExceptionalRepaymentFacts) :=
  allOrdinaryRepaymentFacts.flatMap fun normal =>
    allExceptionalRepaymentFacts.map fun exceptional =>
      (normal, exceptional)

private def cmp_repaymentStandard : Comparison :=
  compareInputs "repaymentStandard" true cases_repaymentStandard
    (fun (normal, exceptional) => KR.Act_010513.Art_180_5.repaymentStandard normal exceptional)
    (fun (normal, exceptional) => KR.Act_010513.Art_180_5.Alt.repaymentStandard normal exceptional)
    (fun (normal, exceptional) => s!"normal=({renderOrdinaryRepaymentFacts normal}), exceptional=({renderExceptionalRepaymentFacts exceptional})")

#eval reportComparison cmp_repaymentStandard

private def cases_repaymentPeriodRequired : List (RepaymentContractFacts) :=
  allRepaymentContractFacts.map fun f =>
    f

private def cmp_repaymentPeriodRequired : Comparison :=
  compareInputs "repaymentPeriodRequired" true cases_repaymentPeriodRequired
    (fun f => KR.Act_010513.Art_180_5.repaymentPeriodRequired f)
    (fun f => KR.Act_010513.Art_180_5.Alt.repaymentPeriodRequired f)
    (fun f => s!"f=({renderRepaymentContractFacts f})")

#eval reportComparison cmp_repaymentPeriodRequired

private def cases_repaymentContractDutySatisfied : List (RepaymentContractFacts × OrdinaryRepaymentFacts × ExceptionalRepaymentFacts) :=
  allRepaymentContractFacts.flatMap fun f =>
    allOrdinaryRepaymentFacts.flatMap fun normal =>
      allExceptionalRepaymentFacts.map fun exceptional =>
        (f, normal, exceptional)

private def cmp_repaymentContractDutySatisfied : Comparison :=
  compareInputs "repaymentContractDutySatisfied" true cases_repaymentContractDutySatisfied
    (fun (f, normal, exceptional) => KR.Act_010513.Art_180_5.repaymentContractDutySatisfied f normal exceptional)
    (fun (f, normal, exceptional) => KR.Act_010513.Art_180_5.Alt.repaymentContractDutySatisfied f normal exceptional)
    (fun (f, normal, exceptional) => s!"f=({renderRepaymentContractFacts f}), normal=({renderOrdinaryRepaymentFacts normal}), exceptional=({renderExceptionalRepaymentFacts exceptional})")

#eval reportComparison cmp_repaymentContractDutySatisfied

private def cases_separateManagementRequired : List (ContractManagementFacts) :=
  allContractManagementFacts.map fun f =>
    f

private def cmp_separateManagementRequired : Comparison :=
  compareInputs "separateManagementRequired" true cases_separateManagementRequired
    (fun f => KR.Act_010513.Art_180_5.separateManagementRequired f)
    (fun f => KR.Act_010513.Art_180_5.Alt.separateManagementRequired f)
    (fun f => s!"f=({renderContractManagementFacts f})")

#eval reportComparison cmp_separateManagementRequired

private def cases_separateManagementDutySatisfied : List (ContractManagementFacts) :=
  allContractManagementFacts.map fun f =>
    f

private def cmp_separateManagementDutySatisfied : Comparison :=
  compareInputs "separateManagementDutySatisfied" true cases_separateManagementDutySatisfied
    (fun f => KR.Act_010513.Art_180_5.separateManagementDutySatisfied f)
    (fun f => KR.Act_010513.Art_180_5.Alt.separateManagementDutySatisfied f)
    (fun f => s!"f=({renderContractManagementFacts f})")

#eval reportComparison cmp_separateManagementDutySatisfied

private def comparisons : List Comparison := [cmp_lendingInfoComplete, cmp_retentionMethod, cmp_retentionTermAtLeastFiveYears, cmp_retentionRequired, cmp_retentionDutySatisfied, cmp_submissionRequired, cmp_submissionDutySatisfied, cmp_decreeListedSecurity, cmp_repaymentPeriodWithinNinetyDays, cmp_totalRepaymentWithinTwelveMonths, cmp_ordinaryRepaymentStandard, cmp_exceptionalRepaymentCase, cmp_endOnThirdBusinessDay, cmp_repaymentStandard, cmp_repaymentPeriodRequired, cmp_repaymentContractDutySatisfied, cmp_separateManagementRequired, cmp_separateManagementDutySatisfied]

#eval IO.println s!"CMP_TOTAL functions=18 compared={comparisons.length} skipped=0 with_diff={(comparisons.filter fun r => r.diff != 0).length}"

end KR.Act_010513.Art_180_5.Cmp
