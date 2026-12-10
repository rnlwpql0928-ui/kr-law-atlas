import LawSlice.KR.Act_010513.Art_180_2
import LawSlice.KR.Act_010513.Alt.Art_180_2

namespace KR.Act_010513.Art_180_2.Cmp

open KR.Act_010513.Art_180_2

set_option maxRecDepth 4096
set_option maxHeartbeats 0

private structure CmpResult where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : Array String

private def compareInputs (name : String) (exhaustive : Bool) (xs : List alpha)
    (evalA evalB : alpha -> Bool) (describe : alpha -> String) : CmpResult := Id.run do
  let mut diff := 0
  let mut witnesses : Array String := #[]
  for x in xs do
    let va := evalA x
    let vb := evalB x
    if va != vb then
      diff := diff + 1
      if witnesses.size < 5 then
        witnesses := witnesses.push s!"DIFF {name} A={va} B={vb} input={describe x}"
  return ⟨name, xs.length, diff, exhaustive, witnesses⟩

private def printResult (r : CmpResult) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for w in r.witnesses do
    IO.println w

private def allBits : Nat -> List (Array Bool)
  | 0 => [#[]]
  | n + 1 =>
    let tails := allBits n
    [true, false].flatMap fun b => tails.map fun tail => #[b] ++ tail

private def showBits (names : List String) (exhaustive : Bool) (bits : Array Bool) : String :=
  let fields := names.zip bits.toList
  if exhaustive then
    String.intercalate ", " (fields.map fun (name, value) => s!"{name}={value}")
  else
    -- Sparse assignments have a unique majority base; the remaining fields are overrides.
    let base := decide (bits.toList.count true * 2 >= bits.size)
    let changed := fields.filter fun p => p.2 != base
    String.intercalate ", " (s!"all_other_fields={base}" ::
      (changed.map fun (name, value) => s!"{name}={value}"))

-- Include zero and every boundary n-1, n, n+1 from the linked node texts.
-- Int also samples the corresponding negative values to exercise both signs.
private def natNear (ns : List Nat) : List Nat :=
  (0 :: ns.flatMap (fun n => [n - 1, n, n + 1])).eraseDups

private def intNear (ns : List Nat) : List Int :=
  let vals := natNear ns
  ((vals.map Int.ofNat) ++ (vals.map fun n => -(Int.ofNat n))).eraseDups

private def makeExcludedTradeFacts (bits : Array Bool) (offset : Nat) : ExcludedTradeFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!,
    bits[offset + 5]!,
    bits[offset + 6]!⟩

private def fieldsExcludedTradeFacts (argName : String) : List String :=
  ["nonListedShareSecurityTrade",
    "listedShareTrade",
    "liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules",
    "reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking",
    "unavoidableForSmoothMarketOperation",
    "minorImpactOnSecuritiesMarket",
    "specifiedByFscNotice"].map fun name => argName ++ "." ++ name

private def makeOwnAccountFacts (bits : Array Bool) (offset : Nat) : OwnAccountFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!⟩

private def fieldsOwnAccountFacts (argName : String) : List String :=
  ["ownedForOwnAccountRegardlessOfName",
    "acquisitionOrDisposalAuthorityExercisedByOtherUnderLawOrContract"].map fun name => argName ++ "." ++ name

private def makeBorrowedSecurityFacts (bits : Array Bool) (offset : Nat) : BorrowedSecurityFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!⟩

private def fieldsBorrowedSecurityFacts (argName : String) : List String :=
  ["borrowedBeforeReferenceTime",
    "notRepaidAtReferenceTime"].map fun name => argName ++ "." ++ name

private def makeThresholdFacts (bits : Array Bool) (offset : Nat) : ThresholdFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!⟩

private def fieldsThresholdFacts (argName : String) : List String :=
  ["dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative",
    "absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth",
    "dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion",
    "dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion"].map fun name => argName ++ "." ++ name

private def makeReportDeliveryFacts (bits : Array Bool) (offset : Nat) : ReportDeliveryFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!⟩

private def fieldsReportDeliveryFacts (argName : String) : List String :=
  ["submittedToFsc",
    "submittedToExchangeWhereSecurityListed",
    "includesSellerNetBalance",
    "includesOtherRequiredReportMatters"].map fun name => argName ++ "." ++ name

private def makeCorrectionFacts (bits : Array Bool) (offset : Nat) : CorrectionFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!⟩

private def fieldsCorrectionFacts (argName : String) : List String :=
  ["reportSubmittedUnderParagraphOne",
    "falseEntry",
    "falseDisplay",
    "omittedRequiredEntry",
    "correctionReasonPresented"].map fun name => argName ++ "." ++ name

private def makeRetentionFacts (bits : Array Bool) (offset : Nat) : RetentionFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!,
    bits[offset + 4]!⟩

private def fieldsRetentionFacts (argName : String) : List String :=
  ["professionalInvestor",
    "reportDutyUnderParagraphOne",
    "calculationRecordsRetainedForPrescribedPeriod",
    "fscRequestedCalculationRecords",
    "submittedCalculationRecordsWithoutDelay"].map fun name => argName ++ "." ++ name

private def result_excludedLiquidityMarketMakingTrade : CmpResult :=
  compareInputs "excludedLiquidityMarketMakingTrade" true (allBits 7)
    (fun bits => KR.Act_010513.Art_180_2.excludedLiquidityMarketMakingTrade (makeExcludedTradeFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.excludedLiquidityMarketMakingTrade (makeExcludedTradeFacts bits 0))
    (showBits ((fieldsExcludedTradeFacts "f")) true)

#eval printResult result_excludedLiquidityMarketMakingTrade

private def result_excludedHedgingTrade : CmpResult :=
  compareInputs "excludedHedgingTrade" true (allBits 7)
    (fun bits => KR.Act_010513.Art_180_2.excludedHedgingTrade (makeExcludedTradeFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.excludedHedgingTrade (makeExcludedTradeFacts bits 0))
    (showBits ((fieldsExcludedTradeFacts "f")) true)

#eval printResult result_excludedHedgingTrade

private def result_excludedOtherTrade : CmpResult :=
  compareInputs "excludedOtherTrade" true (allBits 7)
    (fun bits => KR.Act_010513.Art_180_2.excludedOtherTrade (makeExcludedTradeFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.excludedOtherTrade (makeExcludedTradeFacts bits 0))
    (showBits ((fieldsExcludedTradeFacts "f")) true)

#eval printResult result_excludedOtherTrade

private def result_excludedTrade : CmpResult :=
  compareInputs "excludedTrade" true (allBits 7)
    (fun bits => KR.Act_010513.Art_180_2.excludedTrade (makeExcludedTradeFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.excludedTrade (makeExcludedTradeFacts bits 0))
    (showBits ((fieldsExcludedTradeFacts "f")) true)

#eval printResult result_excludedTrade

private def result_sellerEligible : CmpResult :=
  compareInputs "sellerEligible" true (allBits 8)
    (fun bits => KR.Act_010513.Art_180_2.sellerEligible bits[0]! (makeExcludedTradeFacts bits 1))
    (fun bits => KR.Act_010513.Art_180_2.Alt.sellerEligible bits[0]! (makeExcludedTradeFacts bits 1))
    (showBits (["shortSoldListedSecurityUnderArticle180Exception"] ++ (fieldsExcludedTradeFacts "f")) true)

#eval printResult result_sellerEligible

private def result_retentionPeriodMet : CmpResult :=
  compareInputs "retentionPeriodMet" false (natNear [1, 2, 3, 5, 180])
    KR.Act_010513.Art_180_2.retentionPeriodMet KR.Act_010513.Art_180_2.Alt.retentionPeriodMet
    (fun x => s!"completedRetentionYears={x}")

#eval printResult result_retentionPeriodMet

private def result_ownAccountCountable : CmpResult :=
  compareInputs "ownAccountCountable" true (allBits 2)
    (fun bits => KR.Act_010513.Art_180_2.ownAccountCountable (makeOwnAccountFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.ownAccountCountable (makeOwnAccountFacts bits 0))
    (showBits ((fieldsOwnAccountFacts "f")) true)

#eval printResult result_ownAccountCountable

private def result_unrepaidBorrowingCountable : CmpResult :=
  compareInputs "unrepaidBorrowingCountable" true (allBits 2)
    (fun bits => KR.Act_010513.Art_180_2.unrepaidBorrowingCountable (makeBorrowedSecurityFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.unrepaidBorrowingCountable (makeBorrowedSecurityFacts bits 0))
    (showBits ((fieldsBorrowedSecurityFacts "f")) true)

#eval printResult result_unrepaidBorrowingCountable

private def result_negativeRatio : CmpResult :=
  compareInputs "negativeRatio" false
    ((intNear [1, 2, 10, 10000, 100000000, 1000000000]).flatMap fun x => (natNear [1, 2, 10, 10000, 100000000, 1000000000]).map fun y => (x, y))
    (fun x => KR.Act_010513.Art_180_2.negativeRatio x.1 x.2)
    (fun x => KR.Act_010513.Art_180_2.Alt.negativeRatio x.1 x.2)
    (fun x => s!"dailyNetBalance={x.1}, listedIssuedCount={x.2}")

#eval printResult result_negativeRatio

private def result_ratioMagnitudeAtLeastOneTenThousandth : CmpResult :=
  compareInputs "ratioMagnitudeAtLeastOneTenThousandth" false
    ((intNear [1, 10000, 100000000]).flatMap fun x => (natNear [1, 10000, 100000000]).map fun y => (x, y))
    (fun x => KR.Act_010513.Art_180_2.ratioMagnitudeAtLeastOneTenThousandth x.1 x.2)
    (fun x => KR.Act_010513.Art_180_2.Alt.ratioMagnitudeAtLeastOneTenThousandth x.1 x.2)
    (fun x => s!"dailyNetBalance={x.1}, listedIssuedCount={x.2}")

#eval printResult result_ratioMagnitudeAtLeastOneTenThousandth

private def result_valuationAtLeastOneHundredMillion : CmpResult :=
  compareInputs "dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion" false (intNear [1, 10000, 100000000])
    KR.Act_010513.Art_180_2.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion KR.Act_010513.Art_180_2.Alt.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion
    (fun x => s!"dailyValuation={x}")

#eval printResult result_valuationAtLeastOneHundredMillion

private def result_valuationAtLeastOneBillion : CmpResult :=
  compareInputs "dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion" false (intNear [2, 10, 1000000000])
    KR.Act_010513.Art_180_2.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion KR.Act_010513.Art_180_2.Alt.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion
    (fun x => s!"dailyValuation={x}")

#eval printResult result_valuationAtLeastOneBillion

private def result_reportThresholdItemOne : CmpResult :=
  compareInputs "reportThresholdItemOne" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_2.reportThresholdItemOne (makeThresholdFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.reportThresholdItemOne (makeThresholdFacts bits 0))
    (showBits ((fieldsThresholdFacts "f")) true)

#eval printResult result_reportThresholdItemOne

private def result_reportThresholdItemTwo : CmpResult :=
  compareInputs "reportThresholdItemTwo" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_2.reportThresholdItemTwo (makeThresholdFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.reportThresholdItemTwo (makeThresholdFacts bits 0))
    (showBits ((fieldsThresholdFacts "f")) true)

#eval printResult result_reportThresholdItemTwo

private def result_reportThreshold : CmpResult :=
  compareInputs "reportThreshold" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_2.reportThreshold (makeThresholdFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.reportThreshold (makeThresholdFacts bits 0))
    (showBits ((fieldsThresholdFacts "f")) true)

#eval printResult result_reportThreshold

private def result_reportRequired : CmpResult :=
  compareInputs "reportRequired" true (allBits 12)
    (fun bits => KR.Act_010513.Art_180_2.reportRequired bits[0]! (makeExcludedTradeFacts bits 1) (makeThresholdFacts bits 8))
    (fun bits => KR.Act_010513.Art_180_2.Alt.reportRequired bits[0]! (makeExcludedTradeFacts bits 1) (makeThresholdFacts bits 8))
    (showBits (["shortSoldListedSecurityUnderArticle180Exception"] ++ (fieldsExcludedTradeFacts "e") ++ (fieldsThresholdFacts "t")) true)

#eval printResult result_reportRequired

private def result_reportDeliveryComplete : CmpResult :=
  compareInputs "reportDeliveryComplete" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_2.reportDeliveryComplete (makeReportDeliveryFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.reportDeliveryComplete (makeReportDeliveryFacts bits 0))
    (showBits ((fieldsReportDeliveryFacts "f")) true)

#eval printResult result_reportDeliveryComplete

private def result_correctionOrderGrounds : CmpResult :=
  compareInputs "correctionOrderGrounds" true (allBits 5)
    (fun bits => KR.Act_010513.Art_180_2.correctionOrderGrounds (makeCorrectionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.correctionOrderGrounds (makeCorrectionFacts bits 0))
    (showBits ((fieldsCorrectionFacts "f")) true)

#eval printResult result_correctionOrderGrounds

private def result_correctionOrderConditions : CmpResult :=
  compareInputs "correctionOrderConditions" true (allBits 5)
    (fun bits => KR.Act_010513.Art_180_2.correctionOrderConditions (makeCorrectionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.correctionOrderConditions (makeCorrectionFacts bits 0))
    (showBits ((fieldsCorrectionFacts "f")) true)

#eval printResult result_correctionOrderConditions

private def result_retentionRequired : CmpResult :=
  compareInputs "retentionRequired" true (allBits 5)
    (fun bits => KR.Act_010513.Art_180_2.retentionRequired (makeRetentionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.retentionRequired (makeRetentionFacts bits 0))
    (showBits ((fieldsRetentionFacts "f")) true)

#eval printResult result_retentionRequired

private def result_retentionCompleted : CmpResult :=
  compareInputs "retentionCompleted" true (allBits 5)
    (fun bits => KR.Act_010513.Art_180_2.retentionCompleted (makeRetentionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.retentionCompleted (makeRetentionFacts bits 0))
    (showBits ((fieldsRetentionFacts "f")) true)

#eval printResult result_retentionCompleted

private def result_recordSubmissionRequired : CmpResult :=
  compareInputs "recordSubmissionRequired" true (allBits 5)
    (fun bits => KR.Act_010513.Art_180_2.recordSubmissionRequired (makeRetentionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.recordSubmissionRequired (makeRetentionFacts bits 0))
    (showBits ((fieldsRetentionFacts "f")) true)

#eval printResult result_recordSubmissionRequired

private def result_promptRecordSubmission : CmpResult :=
  compareInputs "promptRecordSubmission" true (allBits 5)
    (fun bits => KR.Act_010513.Art_180_2.promptRecordSubmission (makeRetentionFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_2.Alt.promptRecordSubmission (makeRetentionFacts bits 0))
    (showBits ((fieldsRetentionFacts "f")) true)

#eval printResult result_promptRecordSubmission

#eval do
  let results := [result_excludedLiquidityMarketMakingTrade,
    result_excludedHedgingTrade,
    result_excludedOtherTrade,
    result_excludedTrade,
    result_sellerEligible,
    result_retentionPeriodMet,
    result_ownAccountCountable,
    result_unrepaidBorrowingCountable,
    result_negativeRatio,
    result_ratioMagnitudeAtLeastOneTenThousandth,
    result_valuationAtLeastOneHundredMillion,
    result_valuationAtLeastOneBillion,
    result_reportThresholdItemOne,
    result_reportThresholdItemTwo,
    result_reportThreshold,
    result_reportRequired,
    result_reportDeliveryComplete,
    result_correctionOrderGrounds,
    result_correctionOrderConditions,
    result_retentionRequired,
    result_retentionCompleted,
    result_recordSubmissionRequired,
    result_promptRecordSubmission]
  let withDiff := (results.filter fun (r : CmpResult) => r.diff != 0).length
  IO.println s!"CMP_TOTAL functions=23 compared={results.length} skipped=0 with_diff={withDiff}"

end KR.Act_010513.Art_180_2.Cmp
