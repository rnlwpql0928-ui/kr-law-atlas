import LawSlice.KR.Act_010513.Art_197
import LawSlice.KR.Act_010513.Alt.Art_197

namespace KR.Act_010513.Art_197.Cmp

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

def fromBitsDirectorClassificationFacts (row : List Bool) : DirectorClassificationFacts :=
  ⟨row[0]!, row[1]!⟩

def allDirectorClassificationFacts : List DirectorClassificationFacts :=
  (allBits 2).map fromBitsDirectorClassificationFacts

def renderDirectorClassificationFacts (x : DirectorClassificationFacts) : String :=
  String.intercalate ", " [s!"isDirectorOfInvestmentCompany={x.isDirectorOfInvestmentCompany}",
    s!"directorIsCollectiveInvestmentBusinessEntity={x.directorIsCollectiveInvestmentBusinessEntity}"]

def fromBitsDirectorAppointmentFacts (row : List Bool) : DirectorAppointmentFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allDirectorAppointmentFacts : List DirectorAppointmentFacts :=
  (allBits 3).map fromBitsDirectorAppointmentFacts

def renderDirectorAppointmentFacts (x : DirectorAppointmentFacts) : String :=
  String.intercalate ", " [s!"isInvestmentCompany={x.isInvestmentCompany}",
    s!"appointedOneCorporateDirector={x.appointedOneCorporateDirector}",
    s!"appointedTwoOrMoreSupervisoryDirectors={x.appointedTwoOrMoreSupervisoryDirectors}"]

def cmp_isCorporateDirector : Report :=
  compareRows (α := DirectorClassificationFacts) "isCorporateDirector"
    (allDirectorClassificationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_197.isCorporateDirector f, KR.Act_010513.Art_197.Alt.isCorporateDirector f))
    (fun f => String.intercalate ", " [("f={" ++ renderDirectorClassificationFacts f ++ "}")]) true

#eval emitReport cmp_isCorporateDirector

def cmp_corporateDirectorCountRequirement : Report :=
  compareRows (α := Nat) "corporateDirectorCountRequirement"
    (([0, 1, 2, 3] : List Nat).map (fun appointedCorporateDirectorCount => appointedCorporateDirectorCount))
    (fun appointedCorporateDirectorCount => (KR.Act_010513.Art_197.corporateDirectorCountRequirement appointedCorporateDirectorCount, KR.Act_010513.Art_197.Alt.corporateDirectorCountRequirement appointedCorporateDirectorCount))
    (fun appointedCorporateDirectorCount => String.intercalate ", " [s!"appointedCorporateDirectorCount={appointedCorporateDirectorCount}"]) false

#eval emitReport cmp_corporateDirectorCountRequirement

def cmp_supervisoryDirectorCountRequirement : Report :=
  compareRows (α := Nat) "supervisoryDirectorCountRequirement"
    (([0, 1, 2, 3] : List Nat).map (fun appointedSupervisoryDirectorCount => appointedSupervisoryDirectorCount))
    (fun appointedSupervisoryDirectorCount => (KR.Act_010513.Art_197.supervisoryDirectorCountRequirement appointedSupervisoryDirectorCount, KR.Act_010513.Art_197.Alt.supervisoryDirectorCountRequirement appointedSupervisoryDirectorCount))
    (fun appointedSupervisoryDirectorCount => String.intercalate ", " [s!"appointedSupervisoryDirectorCount={appointedSupervisoryDirectorCount}"]) false

#eval emitReport cmp_supervisoryDirectorCountRequirement

def cmp_directorAppointmentDutySatisfied : Report :=
  compareRows (α := DirectorAppointmentFacts) "directorAppointmentDutySatisfied"
    (allDirectorAppointmentFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_197.directorAppointmentDutySatisfied f, KR.Act_010513.Art_197.Alt.directorAppointmentDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderDirectorAppointmentFacts f ++ "}")]) true

#eval emitReport cmp_directorAppointmentDutySatisfied

#eval emitTotal [cmp_isCorporateDirector,
  cmp_corporateDirectorCountRequirement,
  cmp_supervisoryDirectorCountRequirement,
  cmp_directorAppointmentDutySatisfied]

end KR.Act_010513.Art_197.Cmp
