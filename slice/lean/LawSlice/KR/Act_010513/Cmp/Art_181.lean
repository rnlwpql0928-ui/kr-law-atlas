import LawSlice.KR.Act_010513.Art_181
import LawSlice.KR.Act_010513.Alt.Art_181

namespace KR.Act_010513.Art_181.Cmp

-- Enumerate finite domains; sample only the functions whose input product exceeds the limit
-- or whose input type has no finite domain.
set_option maxRecDepth 4096
set_option maxHeartbeats 0

private def allBool : List Bool := [true, false]

private structure Stats where
  inputs : Nat := 0
  diff : Nat := 0
  samples : List String := []

private def addCase (s : Stats) (a b : Bool) (describe : Unit → String) : Stats :=
  if a == b then { s with inputs := s.inputs + 1 }
  else
    { inputs := s.inputs + 1
      diff := s.diff + 1
      samples := if s.diff < 5 then s.samples ++ [s!"A={a} B={b} input={describe ()}"] else s.samples }

private def printCase (name : String) (exhaustive : Bool) (s : Stats) : IO Unit := do
  IO.println s!"CMP {name} inputs={s.inputs} diff={s.diff} exhaustive={exhaustive}"
  for sample in s.samples do
    IO.println s!"DIFF {name} {sample}"

private def result1 : Stats := Id.run do
  let mut s : Stats := {}
  for isCollectiveInvestmentScheme in allBool do
    for speciallyProvidedInThisAct in allBool do
      let aResult := KR.Act_010513.Art_181.commercialAndCivilActsApply isCollectiveInvestmentScheme speciallyProvidedInThisAct
      let bResult := KR.Act_010513.Art_181.Alt.commercialAndCivilActsApply isCollectiveInvestmentScheme speciallyProvidedInThisAct
      s := addCase s aResult bResult (fun _ =>
        "isCollectiveInvestmentScheme=" ++ toString isCollectiveInvestmentScheme ++
        ", speciallyProvidedInThisAct=" ++ toString speciallyProvidedInThisAct)
  return s
#eval printCase "commercialAndCivilActsApply" true result1

#eval IO.println s!"CMP_TOTAL functions=1 compared=1 skipped=0 with_diff={([result1].filter (fun s => s.diff > 0)).length}"

end KR.Act_010513.Art_181.Cmp

