import LawSlice.KR.Act_010513.Art_205
import LawSlice.KR.Act_010513.Alt.Art_205

namespace KR.Act_010513.Art_205.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
def allBits : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [true, false].flatMap (fun b => (allBits n).map (fun bs => b :: bs))

def sampleBits (n : Nat) : List (List Bool) :=
  let indices := List.range n
  let singles := indices.map (fun i => [i])
  let pairs := indices.flatMap (fun i =>
    (indices.filter (fun j => decide (i < j))).map (fun j => [i, j]))
  [true, false].flatMap (fun base =>
    ([] :: (singles ++ pairs)).map (fun flips =>
      indices.map (fun i => if flips.contains i then !base else base)))

structure Report where
  name : String
  inputs : Nat
  different : Nat
  isExhaustive : Bool
  examples : List String

def compareRows (name : String) (rows : List α) (evaluate : α → Bool × Bool)
    (render : α → String) (isExhaustive : Bool) : Report := Id.run do
  let mut diff := 0
  let mut examples : List String := []
  for x in rows do
    let (a, b) := evaluate x
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := examples ++ [s!"DIFF {name} A={a} B={b} input={render x}"]
  return ⟨name, rows.length, diff, isExhaustive, examples⟩

def emitReport (r : Report) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.different} exhaustive={r.isExhaustive}"
  for line in r.examples do
    IO.println line

def emitTotal (rs : List Report) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter (fun r => r.different != 0)).length}"

def fromBitsPart3Chapter3ApplicationFacts (row : List Bool) : Part3Chapter3ApplicationFacts :=
  ⟨row[0]!⟩

def allPart3Chapter3ApplicationFacts : List Part3Chapter3ApplicationFacts :=
  (allBits 1).map fromBitsPart3Chapter3ApplicationFacts

def renderPart3Chapter3ApplicationFacts (x : Part3Chapter3ApplicationFacts) : String :=
  String.intercalate ", " [s!"targetIsInvestmentCompany={x.targetIsInvestmentCompany}"]

def cmp_part3Chapter3ApplicationExcluded : Report :=
  compareRows (α := Part3Chapter3ApplicationFacts) "part3Chapter3ApplicationExcluded"
    (allPart3Chapter3ApplicationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_205.part3Chapter3ApplicationExcluded f, KR.Act_010513.Art_205.Alt.part3Chapter3ApplicationExcluded f))
    (fun f => String.intercalate ", " [("f={" ++ renderPart3Chapter3ApplicationFacts f ++ "}")]) true

#eval emitReport cmp_part3Chapter3ApplicationExcluded

#eval emitTotal [cmp_part3Chapter3ApplicationExcluded]

end KR.Act_010513.Art_205.Cmp
