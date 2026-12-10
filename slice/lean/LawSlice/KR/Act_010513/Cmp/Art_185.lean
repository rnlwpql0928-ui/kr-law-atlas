import LawSlice.KR.Act_010513.Art_185
import LawSlice.KR.Act_010513.Alt.Art_185

namespace KR.Act_010513.Art_185.Cmp
open KR.Act_010513.Art_185

local instance : Monad List where
  pure x := [x]
  bind xs f := xs.flatMap f

private def allBool : List Bool := [true, false]

private def allSubject : List Subject :=
  [.fundManager, .trustee, .investmentDealer, .investmentBroker, .generalAdministrationCompany, .fundEvaluationCompany true, .fundEvaluationCompany false, .bondEvaluationCompany true, .bondEvaluationCompany false, .other]

private def renderSubject (x : Subject) : String :=
  match x with
  | .fundManager => "fundManager"
  | .trustee => "trustee"
  | .investmentDealer => "investmentDealer"
  | .investmentBroker => "investmentBroker"
  | .generalAdministrationCompany => "generalAdministrationCompany"
  | .fundEvaluationCompany b => "fundEvaluationCompany(underArticle258=" ++ toString b ++ ")"
  | .bondEvaluationCompany b => "bondEvaluationCompany(underArticle263=" ++ toString b ++ ")"
  | .other => "other"

private def allLiabilityFacts : List LiabilityFacts := do
  let v0 ← allSubject
  let v1 ← allBool
  let v2 ← allBool
  pure ⟨v0, v1, v2⟩

private def renderLiabilityFacts (x : LiabilityFacts) : String :=
  "{" ++ String.intercalate ", " [
    "subject=" ++ renderSubject x.subject,
    "liableUnderThisActForDamagesToInvestor=" ++ toString x.liableUnderThisActForDamagesToInvestor,
    "attributableFault=" ++ toString x.attributableFault
  ] ++ "}"

private abbrev Row := Bool × Bool × String

private def differences (rows : List Row) : List Row :=
  rows.filter (fun r => r.1 != r.2.1)

private def report (name : String) (exhaustive : Bool) (rows : List Row) : IO Unit := do
  let ds := differences rows
  IO.println s!"CMP {name} inputs={rows.length} diff={ds.length} exhaustive={exhaustive}"
  for r in ds.take 5 do
    IO.println s!"DIFF {name} A={r.1} B={r.2.1} input={r.2.2}"

private def rowsjointLiabilitySubject : List Row := do
  let x0 ← allSubject
  let a := KR.Act_010513.Art_185.jointLiabilitySubject x0
  let b := KR.Act_010513.Art_185.Alt.jointLiabilitySubject x0
  let input := if a != b then String.intercalate "; " [
    "s=" ++ renderSubject x0
  ] else ""
  pure (a, b, input)

#eval report "jointLiabilitySubject" true rowsjointLiabilitySubject

private def rowsjointLiabilityRequired : List Row := do
  let x0 ← allLiabilityFacts
  let a := KR.Act_010513.Art_185.jointLiabilityRequired x0
  let b := KR.Act_010513.Art_185.Alt.jointLiabilityRequired x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderLiabilityFacts x0
  ] else ""
  pure (a, b, input)

#eval report "jointLiabilityRequired" true rowsjointLiabilityRequired

private def allResults : List (List Row) :=
  [rowsjointLiabilitySubject, rowsjointLiabilityRequired]

#eval IO.println s!"CMP_TOTAL functions=2 compared=2 skipped=0 with_diff={(allResults.filter (fun rs => !(differences rs).isEmpty)).length}"

end KR.Act_010513.Art_185.Cmp
