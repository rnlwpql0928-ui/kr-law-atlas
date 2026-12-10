import LawSlice.KR.Act_010513.Art_180_3
import LawSlice.KR.Act_010513.Alt.Art_180_3

namespace KR.Act_010513.Art_180_3.Cmp

open KR.Act_010513.Art_180_3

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

private def makeDisclosureFacts (bits : Array Bool) (offset : Nat) : DisclosureFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!,
    bits[offset + 3]!⟩

private def fieldsDisclosureFacts (argName : String) : List String :=
  ["sellerUnderArticle180_2",
    "listedShare",
    "meets208_2Paragraph4Item1",
    "meets208_2Paragraph4Item2"].map fun name => argName ++ "." ++ name

private def makeDisclosureContentFacts (bits : Array Bool) (offset : Nat) : DisclosureContentFacts :=
  ⟨bits[offset + 0]!,
    bits[offset + 1]!,
    bits[offset + 2]!⟩

private def fieldsDisclosureContentFacts (argName : String) : List String :=
  ["sellerMattersDisclosed",
    "netBalanceMattersDisclosed",
    "otherPrescribedMattersIfAnyDisclosed"].map fun name => argName ++ "." ++ name

private def result_prescribedListedSecurity : CmpResult :=
  compareInputs "prescribedListedSecurity" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_3.prescribedListedSecurity (makeDisclosureFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_3.Alt.prescribedListedSecurity (makeDisclosureFacts bits 0))
    (showBits ((fieldsDisclosureFacts "f")) true)

#eval printResult result_prescribedListedSecurity

private def result_prescribedDisclosureCriterion : CmpResult :=
  compareInputs "prescribedDisclosureCriterion" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_3.prescribedDisclosureCriterion (makeDisclosureFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_3.Alt.prescribedDisclosureCriterion (makeDisclosureFacts bits 0))
    (showBits ((fieldsDisclosureFacts "f")) true)

#eval printResult result_prescribedDisclosureCriterion

private def result_disclosureRequired : CmpResult :=
  compareInputs "disclosureRequired" true (allBits 4)
    (fun bits => KR.Act_010513.Art_180_3.disclosureRequired (makeDisclosureFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_3.Alt.disclosureRequired (makeDisclosureFacts bits 0))
    (showBits ((fieldsDisclosureFacts "f")) true)

#eval printResult result_disclosureRequired

private def result_disclosureContentComplete : CmpResult :=
  compareInputs "disclosureContentComplete" true (allBits 3)
    (fun bits => KR.Act_010513.Art_180_3.disclosureContentComplete (makeDisclosureContentFacts bits 0))
    (fun bits => KR.Act_010513.Art_180_3.Alt.disclosureContentComplete (makeDisclosureContentFacts bits 0))
    (showBits ((fieldsDisclosureContentFacts "f")) true)

#eval printResult result_disclosureContentComplete

#eval do
  let results := [result_prescribedListedSecurity,
    result_prescribedDisclosureCriterion,
    result_disclosureRequired,
    result_disclosureContentComplete]
  let withDiff := (results.filter fun (r : CmpResult) => r.diff != 0).length
  IO.println s!"CMP_TOTAL functions=4 compared={results.length} skipped=0 with_diff={withDiff}"

end KR.Act_010513.Art_180_3.Cmp
