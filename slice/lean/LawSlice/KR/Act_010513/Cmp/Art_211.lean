import LawSlice.KR.Act_010513.Art_211
import LawSlice.KR.Act_010513.Alt.Art_211

namespace KR.Act_010513.Art_211.Cmp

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

def fromBitsIncorporatedArticle195Facts (row : List Bool) : IncorporatedArticle195Facts :=
  ⟨row[0]!, row[1]!⟩

def allIncorporatedArticle195Facts : List IncorporatedArticle195Facts :=
  (allBits 2).map fromBitsIncorporatedArticle195Facts

def renderIncorporatedArticle195Facts (x : IncorporatedArticle195Facts) : String :=
  String.intercalate ", " [s!"amendmentOfArticlesOfIncorporationOfInvestmentLlc={x.amendmentOfArticlesOfIncorporationOfInvestmentLlc}",
    s!"article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLlcWithSubstitutedTerms={x.article195SatisfiedForAmendmentOfArticlesOfIncorporationOfInvestmentLlcWithSubstitutedTerms}"]

def fromBitsIncorporatedArticles202To204Facts (row : List Bool) : IncorporatedArticles202To204Facts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allIncorporatedArticles202To204Facts : List IncorporatedArticles202To204Facts :=
  (allBits 4).map fromBitsIncorporatedArticles202To204Facts

def renderIncorporatedArticles202To204Facts (x : IncorporatedArticles202To204Facts) : String :=
  String.intercalate ", " [s!"dissolutionLiquidationOrMergerOfInvestmentLlc={x.dissolutionLiquidationOrMergerOfInvestmentLlc}",
    s!"article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms={x.article202ExceptParas3And4SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms}",
    s!"article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms={x.article203ExceptPara2SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms}",
    s!"article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms={x.article204SatisfiedForDissolutionLiquidationAndMergerOfInvestmentLlcWithSubstitutedTerms}"]

def cmp_incorporatedArticle195Satisfied : Report :=
  compareRows (α := IncorporatedArticle195Facts) "incorporatedArticle195Satisfied"
    (allIncorporatedArticle195Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_211.incorporatedArticle195Satisfied f, KR.Act_010513.Art_211.Alt.incorporatedArticle195Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticle195Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticle195Satisfied

def cmp_incorporatedArticles202To204Satisfied : Report :=
  compareRows (α := IncorporatedArticles202To204Facts) "incorporatedArticles202To204Satisfied"
    (allIncorporatedArticles202To204Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_211.incorporatedArticles202To204Satisfied f, KR.Act_010513.Art_211.Alt.incorporatedArticles202To204Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticles202To204Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticles202To204Satisfied

#eval emitTotal [cmp_incorporatedArticle195Satisfied,
  cmp_incorporatedArticles202To204Satisfied]

end KR.Act_010513.Art_211.Cmp
