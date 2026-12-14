import LawSlice.KR.Act_010513.Art_209
import LawSlice.KR.Act_010513.Alt.Art_209

namespace KR.Act_010513.Art_209.Cmp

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

def fromBitsCorporateDirectorFacts (row : List Bool) : CorporateDirectorFacts :=
  ⟨row[0]!, row[1]!⟩

def allCorporateDirectorFacts : List CorporateDirectorFacts :=
  (allBits 2).map fromBitsCorporateDirectorFacts

def renderCorporateDirectorFacts (x : CorporateDirectorFacts) : String :=
  String.intercalate ", " [s!"investmentLlc={x.investmentLlc}",
    s!"oneDirectorThatIsCollectiveInvestmentBusinessEntityPlaced={x.oneDirectorThatIsCollectiveInvestmentBusinessEntityPlaced}"]

def fromBitsIncorporatedArticle198Facts (row : List Bool) : IncorporatedArticle198Facts :=
  ⟨row[0]!, row[1]!⟩

def allIncorporatedArticle198Facts : List IncorporatedArticle198Facts :=
  (allBits 2).map fromBitsIncorporatedArticle198Facts

def renderIncorporatedArticle198Facts (x : IncorporatedArticle198Facts) : String :=
  String.intercalate ", " [s!"corporateDirectorOfInvestmentLlc={x.corporateDirectorOfInvestmentLlc}",
    s!"article198Paras1And4And5SatisfiedForCorporateDirectorOfInvestmentLlcWithSubstitutedTerms={x.article198Paras1And4And5SatisfiedForCorporateDirectorOfInvestmentLlcWithSubstitutedTerms}"]

def cmp_directorThatIsCollectiveInvestmentBusinessEntityCountMet : Report :=
  compareRows (α := Nat) "directorThatIsCollectiveInvestmentBusinessEntityCountMet"
    (([0, 1, 2] : List Nat).map (fun numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities => numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities))
    (fun numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities => (KR.Act_010513.Art_209.directorThatIsCollectiveInvestmentBusinessEntityCountMet numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities, KR.Act_010513.Art_209.Alt.directorThatIsCollectiveInvestmentBusinessEntityCountMet numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities))
    (fun numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities => String.intercalate ", " [s!"numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities={numberOfDirectorsThatAreCollectiveInvestmentBusinessEntities}"]) false

#eval emitReport cmp_directorThatIsCollectiveInvestmentBusinessEntityCountMet

def cmp_corporateDirectorPlacementSatisfied : Report :=
  compareRows (α := CorporateDirectorFacts) "corporateDirectorPlacementSatisfied"
    (allCorporateDirectorFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_209.corporateDirectorPlacementSatisfied f, KR.Act_010513.Art_209.Alt.corporateDirectorPlacementSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderCorporateDirectorFacts f ++ "}")]) true

#eval emitReport cmp_corporateDirectorPlacementSatisfied

def cmp_incorporatedArticle198Satisfied : Report :=
  compareRows (α := IncorporatedArticle198Facts) "incorporatedArticle198Satisfied"
    (allIncorporatedArticle198Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_209.incorporatedArticle198Satisfied f, KR.Act_010513.Art_209.Alt.incorporatedArticle198Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticle198Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticle198Satisfied

#eval emitTotal [cmp_directorThatIsCollectiveInvestmentBusinessEntityCountMet,
  cmp_corporateDirectorPlacementSatisfied,
  cmp_incorporatedArticle198Satisfied]

end KR.Act_010513.Art_209.Cmp
