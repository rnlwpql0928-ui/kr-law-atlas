import LawSlice.KR.Act_010513.Art_187
import LawSlice.KR.Act_010513.Alt.Art_187

namespace KR.Act_010513.Art_187.Cmp
open KR.Act_010513.Art_187

local instance : Monad List where
  pure x := [x]
  bind xs f := xs.flatMap f

private def allBool : List Bool := [true, false]

private def allRecordKind : List RecordKind :=
  [.fundPropertyStatement, .fundSecurityBasePriceLedger, .fundPropertyManagementRecord, .fundInvestorMeetingMinutes, .boardMinutes, .otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw, .other]

private def renderRecordKind (x : RecordKind) : String :=
  match x with
  | .fundPropertyStatement => "fundPropertyStatement"
  | .fundSecurityBasePriceLedger => "fundSecurityBasePriceLedger"
  | .fundPropertyManagementRecord => "fundPropertyManagementRecord"
  | .fundInvestorMeetingMinutes => "fundInvestorMeetingMinutes"
  | .boardMinutes => "boardMinutes"
  | .otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw => "otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw"
  | .other => "other"

private def allRetentionFacts : List RetentionFacts := do
  let v0 ← allRecordKind
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  let v7 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6, v7⟩

private def renderRetentionFacts (x : RetentionFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentCompanyEtcBusinessRelatedRecordKind=" ++ renderRecordKind x.investmentCompanyEtcBusinessRelatedRecordKind,
    "recordedAndMaintained=" ++ toString x.recordedAndMaintained,
    "retainedForTenYears=" ++ toString x.retainedForTenYears,
    "applicableRecordLegislationSpecifiesPeriod=" ++ toString x.applicableRecordLegislationSpecifiesPeriod,
    "retainedForPeriodSpecifiedByApplicableRecordLegislation=" ++ toString x.retainedForPeriodSpecifiedByApplicableRecordLegislation,
    "retainedForFallbackPeriodNotifiedByFsc=" ++ toString x.retainedForFallbackPeriodNotifiedByFsc,
    "fscNotifiedApplicableShortenedPeriod=" ++ toString x.fscNotifiedApplicableShortenedPeriod,
    "retainedForFscNotifiedShortenedPeriod=" ++ toString x.retainedForFscNotifiedShortenedPeriod
  ] ++ "}"

private def allPreservationFacts : List PreservationFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  pure ⟨v0, v1, v2, v3, v4⟩

private def renderPreservationFacts (x : PreservationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentCompanyEtc=" ++ toString x.investmentCompanyEtc,
    "materialRequiredToBeRecordedAndMaintainedUnderPara1=" ++ toString x.materialRequiredToBeRecordedAndMaintainedUnderPara1,
    "measuresAgainstLossOrForgeryOrAlterationEstablished=" ++ toString x.measuresAgainstLossOrForgeryOrAlterationEstablished,
    "measuresAgainstLossOrForgeryOrAlterationImplemented=" ++ toString x.measuresAgainstLossOrForgeryOrAlterationImplemented,
    "measuresAppropriateToPreventLossForgeryAndAlteration=" ++ toString x.measuresAppropriateToPreventLossForgeryAndAlteration
  ] ++ "}"

private abbrev Row := Bool × Bool × String

private def differences (rows : List Row) : List Row :=
  rows.filter (fun r => r.1 != r.2.1)

private def report (name : String) (exhaustive : Bool) (rows : List Row) : IO Unit := do
  let ds := differences rows
  IO.println s!"CMP {name} inputs={rows.length} diff={ds.length} exhaustive={exhaustive}"
  for r in ds.take 5 do
    IO.println s!"DIFF {name} A={r.1} B={r.2.1} input={r.2.2}"

private def rowstenYearTermSatisfied : List Row := do
  let x0 ← ([0, 1, 2, 3, 4, 5, 9, 10, 11] : List Nat)
  let a := KR.Act_010513.Art_187.tenYearTermSatisfied x0
  let b := KR.Act_010513.Art_187.Alt.tenYearTermSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "retainedCalendarYears=" ++ toString x0
  ] else ""
  pure (a, b, input)

#eval report "tenYearTermSatisfied" false rowstenYearTermSatisfied

private def rowstenYearRecordKind : List Row := do
  let x0 ← allRecordKind
  let a := KR.Act_010513.Art_187.tenYearRecordKind x0
  let b := KR.Act_010513.Art_187.Alt.tenYearRecordKind x0
  let input := if a != b then String.intercalate "; " [
    "k=" ++ renderRecordKind x0
  ] else ""
  pure (a, b, input)

#eval report "tenYearRecordKind" true rowstenYearRecordKind

private def rowsotherRecordPeriodSatisfied : List Row := do
  let x0 ← allRetentionFacts
  let a := KR.Act_010513.Art_187.otherRecordPeriodSatisfied x0
  let b := KR.Act_010513.Art_187.Alt.otherRecordPeriodSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderRetentionFacts x0
  ] else ""
  pure (a, b, input)

#eval report "otherRecordPeriodSatisfied" true rowsotherRecordPeriodSatisfied

private def rowsdecreeRecordRetentionSatisfied : List Row := do
  let x0 ← allRetentionFacts
  let a := KR.Act_010513.Art_187.decreeRecordRetentionSatisfied x0
  let b := KR.Act_010513.Art_187.Alt.decreeRecordRetentionSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderRetentionFacts x0
  ] else ""
  pure (a, b, input)

#eval report "decreeRecordRetentionSatisfied" true rowsdecreeRecordRetentionSatisfied

private def rowsrecordRetentionDutySatisfied : List Row := do
  let x0 ← allBool
  let x1 ← allBool
  let x2 ← allRetentionFacts
  let a := KR.Act_010513.Art_187.recordRetentionDutySatisfied x0 x1 x2
  let b := KR.Act_010513.Art_187.Alt.recordRetentionDutySatisfied x0 x1 x2
  let input := if a != b then String.intercalate "; " [
    "investmentCompanyEtc=" ++ toString x0,
    "materialRelatedToItsBusiness=" ++ toString x1,
    "f=" ++ renderRetentionFacts x2
  ] else ""
  pure (a, b, input)

#eval report "recordRetentionDutySatisfied" true rowsrecordRetentionDutySatisfied

private def rowspreservationDutySatisfied : List Row := do
  let x0 ← allPreservationFacts
  let a := KR.Act_010513.Art_187.preservationDutySatisfied x0
  let b := KR.Act_010513.Art_187.Alt.preservationDutySatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderPreservationFacts x0
  ] else ""
  pure (a, b, input)

#eval report "preservationDutySatisfied" true rowspreservationDutySatisfied

private def allResults : List (List Row) :=
  [rowstenYearTermSatisfied, rowstenYearRecordKind, rowsotherRecordPeriodSatisfied, rowsdecreeRecordRetentionSatisfied, rowsrecordRetentionDutySatisfied, rowspreservationDutySatisfied]

#eval IO.println s!"CMP_TOTAL functions=6 compared=6 skipped=0 with_diff={(allResults.filter (fun rs => !(differences rs).isEmpty)).length}"

end KR.Act_010513.Art_187.Cmp
