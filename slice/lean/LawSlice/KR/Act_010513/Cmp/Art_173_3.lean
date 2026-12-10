import LawSlice.KR.Act_010513.Art_173_3
import LawSlice.KR.Act_010513.Alt.Art_173_3

namespace KR.Act_010513.Art_173_3.Cmp

open KR.Act_010513.Art_173_3

def allBools : List Bool := [true, false]

def allBits : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => allBools.flatMap fun b => (allBits n).map fun rest => b :: rest

-- For products above 65,536, use both uniform baselines and all single/pair flips.
def flips (n : Nat) (baseline : Bool) : List (List Bool) :=
  let indices := List.range n
  let make := fun (positions : List Nat) =>
    indices.map fun i => if positions.contains i then !baseline else baseline
  [make []] ++ (indices.map fun i => make [i]) ++
    (indices.flatMap fun i =>
      (indices.filter fun j => decide (i < j)).map fun j => make [i, j])

def sampleBits (n : Nat) : List (List Bool) :=
  flips n true ++ flips n false

def product (xs : List α) (ys : List β) : List (α × β) :=
  xs.flatMap fun x => ys.map fun y => (x, y)

structure Result where
  name : String
  inputs : Nat
  diffs : List String
  exhaustive : Bool
  skipReason : Option String

def compareInputs (name : String) (inputs : List α) (a b : α → Bool)
    (render : α → String) (exhaustive : Bool) : Result :=
  let diffs := inputs.filterMap fun x =>
    let av := a x
    let bv := b x
    if av == bv then none
    else some (s!"DIFF {name} A={av} B={bv} input={render x}")
  ⟨name, inputs.length, diffs, exhaustive, none⟩

def skip (name reason : String) : Result :=
  ⟨name, 0, [], false, some reason⟩

def emit (r : Result) : IO Unit := do
  match r.skipReason with
  | some reason => IO.println s!"SKIP {r.name} {reason}"
  | none =>
    IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diffs.length} exhaustive={r.exhaustive}"
    for line in r.diffs.take 5 do
      IO.println line

def emitTotal (rs : List Result) : IO Unit := do
  let compared := rs.filter fun r => r.skipReason.isNone
  let withDiff := compared.filter fun r => !r.diffs.isEmpty
  IO.println s!"CMP_TOTAL functions={rs.length} compared={compared.length} skipped={rs.length - compared.length} with_diff={withDiff.length}"

def decodeExcludedPersonFacts (bits : List Bool) (offset : Nat) : ExcludedPersonFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!, bits[offset + 5]!, bits[offset + 6]!, bits[offset + 7]!, bits[offset + 8]!⟩

def allExcludedPersonFacts : List ExcludedPersonFacts :=
  (allBits 9).map fun bits => decodeExcludedPersonFacts bits 0

def showExcludedPersonFacts (fieldPrefix : String) (f : ExcludedPersonFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.underDecree10Para1Items1Through3={f.underDecree10Para1Items1Through3}",
    s!"{fieldPrefix}.underDecree10Para3Items1Through14={f.underDecree10Para3Items1Through14}",
    s!"{fieldPrefix}.moneyEtcPoolingManagementAndDistributionOperatorUnderAct6Para5Item1={f.moneyEtcPoolingManagementAndDistributionOperatorUnderAct6Para5Item1}",
    s!"{fieldPrefix}.poolingVehicle={f.poolingVehicle}",
    s!"{fieldPrefix}.individualInvestmentAssociation={f.individualInvestmentAssociation}",
    s!"{fieldPrefix}.investmentPurposeCompany={f.investmentPurposeCompany}",
    s!"{fieldPrefix}.smeAgency={f.smeAgency}",
    s!"{fieldPrefix}.foreignPerson={f.foreignPerson}",
    s!"{fieldPrefix}.equivalentToListedPersons={f.equivalentToListedPersons}"]

def decodeRelatedTransferFacts (bits : List Bool) (offset : Nat) : RelatedTransferFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!⟩

def allRelatedTransferFacts : List RelatedTransferFacts :=
  (allBits 3).map fun bits => decodeRelatedTransferFacts bits 0

def showRelatedTransferFacts (fieldPrefix : String) (f : RelatedTransferFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.specificSecurityTransferUnderShareAcquisitionOrTransferContract={f.specificSecurityTransferUnderShareAcquisitionOrTransferContract}",
    s!"{fieldPrefix}.relatedToLargestShareholderChangeShareTransferContract={f.relatedToLargestShareholderChangeShareTransferContract}",
    s!"{fieldPrefix}.specialRelatedPartyOfLargestShareholderChangeShareTransferContractTransferorAndItsTransferee={f.specialRelatedPartyOfLargestShareholderChangeShareTransferContractTransferorAndItsTransferee}"]

def decodeReorganizationFacts (bits : List Bool) (offset : Nat) : ReorganizationFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!⟩

def allReorganizationFacts : List ReorganizationFacts :=
  (allBits 5).map fun bits => decodeReorganizationFacts bits 0

def showReorganizationFacts (fieldPrefix : String) (f : ReorganizationFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.specificSecurityAcquisitionTransferOrDisposal={f.specificSecurityAcquisitionTransferOrDisposal}",
    s!"{fieldPrefix}.merger={f.merger}",
    s!"{fieldPrefix}.splitOrSplitMerger={f.splitOrSplitMerger}",
    s!"{fieldPrefix}.comprehensiveShareExchangeOrTransfer={f.comprehensiveShareExchangeOrTransfer}",
    s!"{fieldPrefix}.underDecree171Para2={f.underDecree171Para2}"]

def decodeExcludedTradeFacts (bits : List Bool) (offset : Nat) : ExcludedTradeFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!, bits[offset + 5]!, bits[offset + 6]!, bits[offset + 7]!, bits[offset + 8]!, bits[offset + 9]!⟩

def allExcludedTradeFacts : List ExcludedTradeFacts :=
  (allBits 10).map fun bits => decodeExcludedTradeFacts bits 0

def showExcludedTradeFacts (fieldPrefix : String) (f : ExcludedTradeFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.underDecree198Items1Through12={f.underDecree198Items1Through12}",
    s!"{fieldPrefix}.acquisitionByInheritance={f.acquisitionByInheritance}",
    s!"{fieldPrefix}.acquisitionByStockDividend={f.acquisitionByStockDividend}",
    s!"{fieldPrefix}.acquisitionOfNewIssue={f.acquisitionOfNewIssue}",
    s!"{fieldPrefix}.acquisitionByTenderOffer={f.acquisitionByTenderOffer}",
    s!"{fieldPrefix}.specificSecurityTransferUnderLargestShareholderChangeShareTransferContract={f.specificSecurityTransferUnderLargestShareholderChangeShareTransferContract}",
    s!"{fieldPrefix}.specificSecurityDisposalByCreditorSecurityInterestEnforcement={f.specificSecurityDisposalByCreditorSecurityInterestEnforcement}",
    s!"{fieldPrefix}.saleToFundAuthorizedInheritanceTaxInstallments={f.saleToFundAuthorizedInheritanceTaxInstallments}",
    s!"{fieldPrefix}.noRiskOfUndisclosedMaterialInfoUse={f.noRiskOfUndisclosedMaterialInfoUse}",
    s!"{fieldPrefix}.noticeDesignatedTradeReason={f.noticeDesignatedTradeReason}"]

def decodePlanFields (bits : List Bool) (offset : Nat) : PlanFields :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!, bits[offset + 5]!, bits[offset + 6]!, bits[offset + 7]!, bits[offset + 8]!⟩

def allPlanFields : List PlanFields :=
  (allBits 9).map fun bits => decodePlanFields bits 0

def showPlanFields (fieldPrefix : String) (f : PlanFields) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.purposePresent={f.purposePresent}",
    s!"{fieldPrefix}.pricePresent={f.pricePresent}",
    s!"{fieldPrefix}.quantityPresent={f.quantityPresent}",
    s!"{fieldPrefix}.periodPresent={f.periodPresent}",
    s!"{fieldPrefix}.periodWithinLimit={f.periodWithinLimit}",
    s!"{fieldPrefix}.securityTypePresent={f.securityTypePresent}",
    s!"{fieldPrefix}.securityIssuePresent={f.securityIssuePresent}",
    s!"{fieldPrefix}.reporterDetailsPresent={f.reporterDetailsPresent}",
    s!"{fieldPrefix}.noticeFieldsComplete={f.noticeFieldsComplete}"]

def decodeWithdrawalReasons (bits : List Bool) (offset : Nat) : WithdrawalReasons :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!, bits[offset + 5]!, bits[offset + 6]!, bits[offset + 7]!⟩

def allWithdrawalReasons : List WithdrawalReasons :=
  (allBits 8).map fun bits => decodeWithdrawalReasons bits 0

def showWithdrawalReasons (fieldPrefix : String) (f : WithdrawalReasons) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.death={f.death}",
    s!"{fieldPrefix}.rehabilitationOpened={f.rehabilitationOpened}",
    s!"{fieldPrefix}.bankruptcyOpened={f.bankruptcyOpened}",
    s!"{fieldPrefix}.jointManagementOpened={f.jointManagementOpened}",
    s!"{fieldPrefix}.mainCreditorBankManagementOpened={f.mainCreditorBankManagementOpened}",
    s!"{fieldPrefix}.specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange={f.specificSecurityPriceMovedFromLastClosingPriceBeforePlanReportDateAtLeastSfcNotifiedRange}",
    s!"{fieldPrefix}.recognizedDifficultyForTradePlanReporterToComplyWithPlan={f.recognizedDifficultyForTradePlanReporterToComplyWithPlan}",
    s!"{fieldPrefix}.noticeDesignatedDifficulty={f.noticeDesignatedDifficulty}"]

def decodeWithdrawalTimingFacts (bits : List Bool) (offset : Nat) : WithdrawalTimingFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!⟩

def allWithdrawalTimingFacts : List WithdrawalTimingFacts :=
  (allBits 4).map fun bits => decodeWithdrawalTimingFacts bits 0

def showWithdrawalTimingFacts (fieldPrefix : String) (f : WithdrawalTimingFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.atLeastFiveBusinessDaysFromReasonToTradePeriodStart={f.atLeastFiveBusinessDaysFromReasonToTradePeriodStart}",
    s!"{fieldPrefix}.byNextBusinessDayAfterReason={f.byNextBusinessDayAfterReason}",
    s!"{fieldPrefix}.byFifthBusinessDayFromReason={f.byFifthBusinessDayFromReason}",
    s!"{fieldPrefix}.byThirdBusinessDayBeforeStart={f.byThirdBusinessDayBeforeStart}"]

def decodeWithdrawalReportFacts (bits : List Bool) (offset : Nat) : WithdrawalReportFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!⟩

def allWithdrawalReportFacts : List WithdrawalReportFacts :=
  (allBits 5).map fun bits => decodeWithdrawalReportFacts bits 0

def showWithdrawalReportFacts (fieldPrefix : String) (f : WithdrawalReportFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.submittedToSfc={f.submittedToSfc}",
    s!"{fieldPrefix}.submittedToExchange={f.submittedToExchange}",
    s!"{fieldPrefix}.planPresent={f.planPresent}",
    s!"{fieldPrefix}.reasonPresent={f.reasonPresent}",
    s!"{fieldPrefix}.noticeFieldsComplete={f.noticeFieldsComplete}"]

def decodeReportTriggerFacts (bits : List Bool) (offset : Nat) : ReportTriggerFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!, bits[offset + 5]!⟩

def allReportTriggerFacts : List ReportTriggerFacts :=
  (allBits 6).map fun bits => decodeReportTriggerFacts bits 0

def showReportTriggerFacts (fieldPrefix : String) (f : ReportTriggerFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.stockListedCorporation={f.stockListedCorporation}",
    s!"{fieldPrefix}.officer={f.officer}",
    s!"{fieldPrefix}.majorShareholder={f.majorShareholder}",
    s!"{fieldPrefix}.intendsSpecificSecurityTrade={f.intendsSpecificSecurityTrade}",
    s!"{fieldPrefix}.combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities={f.combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities}",
    s!"{fieldPrefix}.combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon={f.combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon}"]

def r_decreeExcludedPerson : Result :=
  compareInputs "decreeExcludedPerson" allExcludedPersonFacts
    (fun f => KR.Act_010513.Art_173_3.decreeExcludedPerson f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreeExcludedPerson f)
    (fun f => String.intercalate " " [showExcludedPersonFacts "f" f]) true
#eval emit r_decreeExcludedPerson

def r_decreeRelatedTransfer : Result :=
  compareInputs "decreeRelatedTransfer" allRelatedTransferFacts
    (fun f => KR.Act_010513.Art_173_3.decreeRelatedTransfer f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreeRelatedTransfer f)
    (fun f => String.intercalate " " [showRelatedTransferFacts "f" f]) true
#eval emit r_decreeRelatedTransfer

def r_decreeReorganizationTrade : Result :=
  compareInputs "decreeReorganizationTrade" allReorganizationFacts
    (fun f => KR.Act_010513.Art_173_3.decreeReorganizationTrade f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreeReorganizationTrade f)
    (fun f => String.intercalate " " [showReorganizationFacts "f" f]) true
#eval emit r_decreeReorganizationTrade

def inputs_decreeExcludedTrade : List (Bool × ExcludedTradeFacts × RelatedTransferFacts × ReorganizationFacts) :=
  (sampleBits 19).map fun bits =>
    (bits[0]!, decodeExcludedTradeFacts bits 1, decodeRelatedTransferFacts bits 11, decodeReorganizationFacts bits 14)

def r_decreeExcludedTrade : Result :=
  compareInputs "decreeExcludedTrade" inputs_decreeExcludedTrade
    (fun (majorShareholder, f, related, reorg) => KR.Act_010513.Art_173_3.decreeExcludedTrade majorShareholder f related reorg)
    (fun (majorShareholder, f, related, reorg) => KR.Act_010513.Art_173_3.Alt.decreeExcludedTrade majorShareholder f related reorg)
    (fun (majorShareholder, f, related, reorg) => String.intercalate " " [s!"majorShareholder={majorShareholder}", showExcludedTradeFacts "f" f, showRelatedTransferFacts "related" related, showReorganizationFacts "reorg" reorg]) false
#eval emit r_decreeExcludedTrade

-- Source numbers: 4, 30; monetary values also use the argument's won unit.
def samples_decreeTradePeriodWithinLimit : List Nat := [0, 3, 4, 5, 29, 30, 31]
def r_decreeTradePeriodWithinLimit : Result :=
  compareInputs "decreeTradePeriodWithinLimit" samples_decreeTradePeriodWithinLimit
    (fun periodDays => KR.Act_010513.Art_173_3.decreeTradePeriodWithinLimit periodDays)
    (fun periodDays => KR.Act_010513.Art_173_3.Alt.decreeTradePeriodWithinLimit periodDays)
    (fun periodDays => String.intercalate " " [s!"periodDays={periodDays}"]) false
#eval emit r_decreeTradePeriodWithinLimit

def r_decreePlanFieldsComplete : Result :=
  compareInputs "decreePlanFieldsComplete" allPlanFields
    (fun f => KR.Act_010513.Art_173_3.decreePlanFieldsComplete f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreePlanFieldsComplete f)
    (fun f => String.intercalate " " [showPlanFields "f" f]) true
#eval emit r_decreePlanFieldsComplete

-- Source numbers: 173, 3, 1, 30; monetary values also use the argument's won unit.
def samples_decreeReportTimely : List Int := [0, 1, 2, 3, 4, 29, 30, 31, 172, 173, 174]
def r_decreeReportTimely : Result :=
  compareInputs "decreeReportTimely" samples_decreeReportTimely
    (fun daysBeforeStart => KR.Act_010513.Art_173_3.decreeReportTimely daysBeforeStart)
    (fun daysBeforeStart => KR.Act_010513.Art_173_3.Alt.decreeReportTimely daysBeforeStart)
    (fun daysBeforeStart => String.intercalate " " [s!"daysBeforeStart={daysBeforeStart}"]) false
#eval emit r_decreeReportTimely

-- Source numbers: 1, 100; monetary values also use the argument's won unit.
def samples_decreeQuantityBelowThreshold : List Nat := [0, 1, 2, 99, 100, 101]
def r_decreeQuantityBelowThreshold : Result :=
  compareInputs "decreeQuantityBelowThreshold" (product samples_decreeQuantityBelowThreshold samples_decreeQuantityBelowThreshold)
    (fun (combinedQuantity, totalQuantity) => KR.Act_010513.Art_173_3.decreeQuantityBelowThreshold combinedQuantity totalQuantity)
    (fun (combinedQuantity, totalQuantity) => KR.Act_010513.Art_173_3.Alt.decreeQuantityBelowThreshold combinedQuantity totalQuantity)
    (fun (combinedQuantity, totalQuantity) => String.intercalate " " [s!"combinedQuantity={combinedQuantity}", s!"totalQuantity={totalQuantity}"]) false
#eval emit r_decreeQuantityBelowThreshold

-- Source numbers: 2, 50, 5000000000; monetary values also use the argument's won unit.
def samples_decreeAmountBelowThreshold : List Nat := [0, 1, 2, 3, 49, 50, 51, 4999999999, 5000000000, 5000000001]
def r_decreeAmountBelowThreshold : Result :=
  compareInputs "decreeAmountBelowThreshold" samples_decreeAmountBelowThreshold
    (fun combinedAmountWon => KR.Act_010513.Art_173_3.decreeAmountBelowThreshold combinedAmountWon)
    (fun combinedAmountWon => KR.Act_010513.Art_173_3.Alt.decreeAmountBelowThreshold combinedAmountWon)
    (fun combinedAmountWon => String.intercalate " " [s!"combinedAmountWon={combinedAmountWon}"]) false
#eval emit r_decreeAmountBelowThreshold

def r_decreeSmallScale : Result :=
  compareInputs "decreeSmallScale" (product allBools allBools)
    (fun (combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities, combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon) => KR.Act_010513.Art_173_3.decreeSmallScale combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon)
    (fun (combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities, combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon) => KR.Act_010513.Art_173_3.Alt.decreeSmallScale combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon)
    (fun (combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities, combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon) => String.intercalate " " [s!"combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities={combinedPlanAndPriorSixMonthsFromPlanStartQuantityBelowOnePercentOfTotalSpecificSecurities}", s!"combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon={combinedPlanAndPriorSixMonthsFromPlanStartAmountBelowFiveBillionWon}"]) true
#eval emit r_decreeSmallScale

-- Source numbers: 173, 3, 1, 100, 30; monetary values also use the argument's won unit.
def samples_decreeDeviationWithinLimit : List Nat := [0, 1, 2, 3, 4, 29, 30, 31, 99, 100, 101, 172, 173, 174]
def r_decreeDeviationWithinLimit : Result :=
  compareInputs "decreeDeviationWithinLimit" (product samples_decreeDeviationWithinLimit samples_decreeDeviationWithinLimit)
    (fun (referenceTradeAmount, differenceAmount) => KR.Act_010513.Art_173_3.decreeDeviationWithinLimit referenceTradeAmount differenceAmount)
    (fun (referenceTradeAmount, differenceAmount) => KR.Act_010513.Art_173_3.Alt.decreeDeviationWithinLimit referenceTradeAmount differenceAmount)
    (fun (referenceTradeAmount, differenceAmount) => String.intercalate " " [s!"referenceTradeAmount={referenceTradeAmount}", s!"differenceAmount={differenceAmount}"]) false
#eval emit r_decreeDeviationWithinLimit

def r_decreeDeviationPermitted : Result :=
  compareInputs "decreeDeviationPermitted" (product allBools allBools)
    (fun (reportedPlan, withinAmountLimit) => KR.Act_010513.Art_173_3.decreeDeviationPermitted reportedPlan withinAmountLimit)
    (fun (reportedPlan, withinAmountLimit) => KR.Act_010513.Art_173_3.Alt.decreeDeviationPermitted reportedPlan withinAmountLimit)
    (fun (reportedPlan, withinAmountLimit) => String.intercalate " " [s!"reportedPlan={reportedPlan}", s!"withinAmountLimit={withinAmountLimit}"]) true
#eval emit r_decreeDeviationPermitted

def r_decreeDetailedWithdrawalReason : Result :=
  compareInputs "decreeDetailedWithdrawalReason" allWithdrawalReasons
    (fun f => KR.Act_010513.Art_173_3.decreeDetailedWithdrawalReason f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreeDetailedWithdrawalReason f)
    (fun f => String.intercalate " " [showWithdrawalReasons "f" f]) true
#eval emit r_decreeDetailedWithdrawalReason

def r_decreeWithdrawalReason : Result :=
  compareInputs "decreeWithdrawalReason" allWithdrawalReasons
    (fun f => KR.Act_010513.Art_173_3.decreeWithdrawalReason f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreeWithdrawalReason f)
    (fun f => String.intercalate " " [showWithdrawalReasons "f" f]) true
#eval emit r_decreeWithdrawalReason

-- Source numbers: 7, 2, 5, 173, 3, 4, 1; monetary values also use the argument's won unit.
def samples_withdrawalLongLead : List Int := [0, 1, 2, 3, 4, 5, 6, 7, 8, 172, 173, 174]
def r_withdrawalLongLead : Result :=
  compareInputs "withdrawalLongLead" samples_withdrawalLongLead
    (fun businessDaysUntilStart => KR.Act_010513.Art_173_3.withdrawalLongLead businessDaysUntilStart)
    (fun businessDaysUntilStart => KR.Act_010513.Art_173_3.Alt.withdrawalLongLead businessDaysUntilStart)
    (fun businessDaysUntilStart => String.intercalate " " [s!"businessDaysUntilStart={businessDaysUntilStart}"]) false
#eval emit r_withdrawalLongLead

def r_decreeWithdrawalDeadlineMet : Result :=
  compareInputs "decreeWithdrawalDeadlineMet" allWithdrawalTimingFacts
    (fun f => KR.Act_010513.Art_173_3.decreeWithdrawalDeadlineMet f)
    (fun f => KR.Act_010513.Art_173_3.Alt.decreeWithdrawalDeadlineMet f)
    (fun f => String.intercalate " " [showWithdrawalTimingFacts "f" f]) true
#eval emit r_decreeWithdrawalDeadlineMet

def r_decreeWithdrawalReportComplete : Result :=
  compareInputs "decreeWithdrawalReportComplete" (product allWithdrawalReportFacts allWithdrawalTimingFacts)
    (fun (f, timing) => KR.Act_010513.Art_173_3.decreeWithdrawalReportComplete f timing)
    (fun (f, timing) => KR.Act_010513.Art_173_3.Alt.decreeWithdrawalReportComplete f timing)
    (fun (f, timing) => String.intercalate " " [showWithdrawalReportFacts "f" f, showWithdrawalTimingFacts "timing" timing]) true
#eval emit r_decreeWithdrawalReportComplete

-- Source numbers: 429, 30, 90, 6; monetary values also use the argument's won unit.
def samples_statutoryDelegationLeadWithinRange : List Nat := [0, 5, 6, 7, 29, 30, 31, 89, 90, 91, 428, 429, 430]
def r_statutoryDelegationLeadWithinRange : Result :=
  compareInputs "statutoryDelegationLeadWithinRange" samples_statutoryDelegationLeadWithinRange
    (fun leadDays => KR.Act_010513.Art_173_3.statutoryDelegationLeadWithinRange leadDays)
    (fun leadDays => KR.Act_010513.Art_173_3.Alt.statutoryDelegationLeadWithinRange leadDays)
    (fun leadDays => String.intercalate " " [s!"leadDays={leadDays}"]) false
#eval emit r_statutoryDelegationLeadWithinRange

-- Source numbers: 429, 30, 90, 6, 173, 3, 1; monetary values also use the argument's won unit.
def samples_reportDeadlineMet : List Int := [0, 1, 2, 3, 4, 5, 6, 7, 29, 30, 31, 89, 90, 91, 172, 173, 174, 428, 429, 430]
def r_reportDeadlineMet : Result :=
  compareInputs "reportDeadlineMet" samples_reportDeadlineMet
    (fun daysBeforeStart => KR.Act_010513.Art_173_3.reportDeadlineMet daysBeforeStart)
    (fun daysBeforeStart => KR.Act_010513.Art_173_3.Alt.reportDeadlineMet daysBeforeStart)
    (fun daysBeforeStart => String.intercalate " " [s!"daysBeforeStart={daysBeforeStart}"]) false
#eval emit r_reportDeadlineMet

def inputs_reportRequired : List (ReportTriggerFacts × ExcludedPersonFacts × ExcludedTradeFacts × RelatedTransferFacts × ReorganizationFacts) :=
  (sampleBits 33).map fun bits =>
    (decodeReportTriggerFacts bits 0, decodeExcludedPersonFacts bits 6, decodeExcludedTradeFacts bits 15, decodeRelatedTransferFacts bits 25, decodeReorganizationFacts bits 28)

def r_reportRequired : Result :=
  compareInputs "reportRequired" inputs_reportRequired
    (fun (f, person, trade, related, reorg) => KR.Act_010513.Art_173_3.reportRequired f person trade related reorg)
    (fun (f, person, trade, related, reorg) => KR.Act_010513.Art_173_3.Alt.reportRequired f person trade related reorg)
    (fun (f, person, trade, related, reorg) => String.intercalate " " [showReportTriggerFacts "f" f, showExcludedPersonFacts "person" person, showExcludedTradeFacts "trade" trade, showRelatedTransferFacts "related" related, showReorganizationFacts "reorg" reorg]) false
#eval emit r_reportRequired

-- The five functions below were skipped in the first comparison (missing in Alt) and are compared here.
def decodeReportSubmissionFacts (bits : List Bool) (offset : Nat) : ReportSubmissionFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!⟩

def showReportSubmissionFacts (fieldPrefix : String) (f : ReportSubmissionFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.reportedToSfc={f.reportedToSfc}",
    s!"{fieldPrefix}.reportedToExchange={f.reportedToExchange}",
    s!"{fieldPrefix}.deadlineMet={f.deadlineMet}"]

def decodeNewPlanFacts (bits : List Bool) (offset : Nat) : NewPlanFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!⟩

def showNewPlanFacts (fieldPrefix : String) (f : NewPlanFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.reportedUnderFirstParagraph={f.reportedUnderFirstParagraph}",
    s!"{fieldPrefix}.withinReportThroughTradeEnd={f.withinReportThroughTradeEnd}",
    s!"{fieldPrefix}.newPlanReport={f.newPlanReport}"]

def decodePlanExecutionFacts (bits : List Bool) (offset : Nat) : PlanExecutionFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!⟩

def showPlanExecutionFacts (fieldPrefix : String) (f : PlanExecutionFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.reportedPlan={f.reportedPlan}",
    s!"{fieldPrefix}.followsPlan={f.followsPlan}",
    s!"{fieldPrefix}.necessaryReflectingMarketConditionsAtTradeTime={f.necessaryReflectingMarketConditionsAtTradeTime}",
    s!"{fieldPrefix}.withinDecreeAmountLimit={f.withinDecreeAmountLimit}"]

def decodeWithdrawalFacts (bits : List Bool) (offset : Nat) : WithdrawalFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!⟩

def showWithdrawalFacts (fieldPrefix : String) (f : WithdrawalFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.reportedPlan={f.reportedPlan}",
    s!"{fieldPrefix}.reportedToSfcBeforeWithdrawal={f.reportedToSfcBeforeWithdrawal}",
    s!"{fieldPrefix}.reportedToExchangeBeforeWithdrawal={f.reportedToExchangeBeforeWithdrawal}"]

def decodeDisclosureFacts (bits : List Bool) (offset : Nat) : DisclosureFacts :=
  ⟨bits[offset + 0]!, bits[offset + 1]!, bits[offset + 2]!, bits[offset + 3]!, bits[offset + 4]!⟩

def showDisclosureFacts (fieldPrefix : String) (f : DisclosureFacts) : String :=
  String.intercalate " " [
    s!"{fieldPrefix}.reportedUnderFirstParagraph={f.reportedUnderFirstParagraph}",
    s!"{fieldPrefix}.sfcKeptThroughoutRequiredPeriod={f.sfcKeptThroughoutRequiredPeriod}",
    s!"{fieldPrefix}.exchangeKeptThroughoutRequiredPeriod={f.exchangeKeptThroughoutRequiredPeriod}",
    s!"{fieldPrefix}.sfcPublishedViaWebsiteOrOther={f.sfcPublishedViaWebsiteOrOther}",
    s!"{fieldPrefix}.exchangePublishedViaWebsiteOrOther={f.exchangePublishedViaWebsiteOrOther}"]

-- 3 + 9 Bool fields: 4,096 inputs, all run.
def inputs_reportSubmissionComplete : List (ReportSubmissionFacts × PlanFields) :=
  (allBits 12).map fun bits => (decodeReportSubmissionFacts bits 0, decodePlanFields bits 3)

def r_reportSubmissionComplete : Result :=
  compareInputs "reportSubmissionComplete" inputs_reportSubmissionComplete
    (fun (f, plan) => KR.Act_010513.Art_173_3.reportSubmissionComplete f plan)
    (fun (f, plan) => KR.Act_010513.Art_173_3.Alt.reportSubmissionComplete f plan)
    (fun (f, plan) => String.intercalate " " [showReportSubmissionFacts "f" f, showPlanFields "plan" plan]) true
#eval emit r_reportSubmissionComplete

def r_newPlanReportProhibited : Result :=
  compareInputs "newPlanReportProhibited" ((allBits 3).map fun bits => decodeNewPlanFacts bits 0)
    (fun f => KR.Act_010513.Art_173_3.newPlanReportProhibited f)
    (fun f => KR.Act_010513.Art_173_3.Alt.newPlanReportProhibited f)
    (fun f => String.intercalate " " [showNewPlanFacts "f" f]) true
#eval emit r_newPlanReportProhibited

def r_planExecutionPermitted : Result :=
  compareInputs "planExecutionPermitted" ((allBits 4).map fun bits => decodePlanExecutionFacts bits 0)
    (fun f => KR.Act_010513.Art_173_3.planExecutionPermitted f)
    (fun f => KR.Act_010513.Art_173_3.Alt.planExecutionPermitted f)
    (fun f => String.intercalate " " [showPlanExecutionFacts "f" f]) true
#eval emit r_planExecutionPermitted

-- 3 + 8 + 5 + 4 Bool fields: 1,048,576 combinations, above 65,536, so baselines with single and pair flips.
def inputs_withdrawalPermitted : List (WithdrawalFacts × WithdrawalReasons × WithdrawalReportFacts × WithdrawalTimingFacts) :=
  (sampleBits 20).map fun bits =>
    (decodeWithdrawalFacts bits 0, decodeWithdrawalReasons bits 3, decodeWithdrawalReportFacts bits 11, decodeWithdrawalTimingFacts bits 16)

def r_withdrawalPermitted : Result :=
  compareInputs "withdrawalPermitted" inputs_withdrawalPermitted
    (fun (f, reasons, report, timing) => KR.Act_010513.Art_173_3.withdrawalPermitted f reasons report timing)
    (fun (f, reasons, report, timing) => KR.Act_010513.Art_173_3.Alt.withdrawalPermitted f reasons report timing)
    (fun (f, reasons, report, timing) => String.intercalate " " [showWithdrawalFacts "f" f, showWithdrawalReasons "reasons" reasons, showWithdrawalReportFacts "report" report, showWithdrawalTimingFacts "timing" timing]) false
#eval emit r_withdrawalPermitted

def r_retentionAndDisclosureSatisfied : Result :=
  compareInputs "retentionAndDisclosureSatisfied" ((allBits 5).map fun bits => decodeDisclosureFacts bits 0)
    (fun f => KR.Act_010513.Art_173_3.retentionAndDisclosureSatisfied f)
    (fun f => KR.Act_010513.Art_173_3.Alt.retentionAndDisclosureSatisfied f)
    (fun f => String.intercalate " " [showDisclosureFacts "f" f]) true
#eval emit r_retentionAndDisclosureSatisfied

#eval emitTotal [
  r_decreeExcludedPerson,
  r_decreeRelatedTransfer,
  r_decreeReorganizationTrade,
  r_decreeExcludedTrade,
  r_decreeTradePeriodWithinLimit,
  r_decreePlanFieldsComplete,
  r_decreeReportTimely,
  r_decreeQuantityBelowThreshold,
  r_decreeAmountBelowThreshold,
  r_decreeSmallScale,
  r_decreeDeviationWithinLimit,
  r_decreeDeviationPermitted,
  r_decreeDetailedWithdrawalReason,
  r_decreeWithdrawalReason,
  r_withdrawalLongLead,
  r_decreeWithdrawalDeadlineMet,
  r_decreeWithdrawalReportComplete,
  r_statutoryDelegationLeadWithinRange,
  r_reportDeadlineMet,
  r_reportRequired,
  r_reportSubmissionComplete,
  r_newPlanReportProhibited,
  r_planExecutionPermitted,
  r_withdrawalPermitted,
  r_retentionAndDisclosureSatisfied]

end KR.Act_010513.Art_173_3.Cmp
