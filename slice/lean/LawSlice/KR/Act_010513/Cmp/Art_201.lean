import LawSlice.KR.Act_010513.Art_201
import LawSlice.KR.Act_010513.Alt.Art_201

namespace KR.Act_010513.Art_201.Cmp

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

def fromBitsShareholdersMeetingConveningFacts (row : List Bool) : ShareholdersMeetingConveningFacts :=
  ⟨row[0]!, row[1]!⟩

def allShareholdersMeetingConveningFacts : List ShareholdersMeetingConveningFacts :=
  (allBits 2).map fromBitsShareholdersMeetingConveningFacts

def renderShareholdersMeetingConveningFacts (x : ShareholdersMeetingConveningFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyShareholdersMeetingConvened={x.investmentCompanyShareholdersMeetingConvened}",
    s!"convenedByBoardOfDirectors={x.convenedByBoardOfDirectors}"]

def fromBitsShareholdersMeetingResolutionFacts (row : List Bool) : ShareholdersMeetingResolutionFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allShareholdersMeetingResolutionFacts : List ShareholdersMeetingResolutionFacts :=
  (allBits 5).map fromBitsShareholdersMeetingResolutionFacts

def renderShareholdersMeetingResolutionFacts (x : ShareholdersMeetingResolutionFacts) : String :=
  String.intercalate ", " [s!"resolutionMatterPrescribedInThisAct={x.resolutionMatterPrescribedInThisAct}",
    s!"resolutionMatterPrescribedInCollectiveInvestmentRules={x.resolutionMatterPrescribedInCollectiveInvestmentRules}",
    s!"affirmativeVotesMajorityOfAttendingShareholdersVotingRights={x.affirmativeVotesMajorityOfAttendingShareholdersVotingRights}",
    s!"affirmativeSharesAtLeastQuarterOfTotalIssuedShares={x.affirmativeSharesAtLeastQuarterOfTotalIssuedShares}",
    s!"affirmativeSharesAtLeastFifthOfTotalIssuedShares={x.affirmativeSharesAtLeastFifthOfTotalIssuedShares}"]

def fromBitsIncorporatedArticle190Facts (row : List Bool) : IncorporatedArticle190Facts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allIncorporatedArticle190Facts : List IncorporatedArticle190Facts :=
  (allBits 4).map fromBitsIncorporatedArticle190Facts

def renderIncorporatedArticle190Facts (x : IncorporatedArticle190Facts) : String :=
  String.intercalate ", " [s!"investmentCompanyShareholdersMeeting={x.investmentCompanyShareholdersMeeting}",
    s!"article190Para1SatisfiedWithSubstitutedTerms={x.article190Para1SatisfiedWithSubstitutedTerms}",
    s!"article190Para3SatisfiedWithSubstitutedTerms={x.article190Para3SatisfiedWithSubstitutedTerms}",
    s!"article190Para6To9SatisfiedWithSubstitutedTermsAndPara8Para5ReadAsPara2={x.article190Para6To9SatisfiedWithSubstitutedTermsAndPara8Para5ReadAsPara2}"]

def fromBitsIncorporatedArticle191Facts (row : List Bool) : IncorporatedArticle191Facts :=
  ⟨row[0]!, row[1]!⟩

def allIncorporatedArticle191Facts : List IncorporatedArticle191Facts :=
  (allBits 2).map fromBitsIncorporatedArticle191Facts

def renderIncorporatedArticle191Facts (x : IncorporatedArticle191Facts) : String :=
  String.intercalate ", " [s!"shareholderOpposingInvestmentCompanyArticlesAmendmentUnderArticle195Para1ProvisoOrMergerUnderArticle204Para2={x.shareholderOpposingInvestmentCompanyArticlesAmendmentUnderArticle195Para1ProvisoOrMergerUnderArticle204Para2}",
    s!"article191SatisfiedWithSubstitutedTerms={x.article191SatisfiedWithSubstitutedTerms}"]

def cmp_shareholdersMeetingConvenerSatisfied : Report :=
  compareRows (α := ShareholdersMeetingConveningFacts) "shareholdersMeetingConvenerSatisfied"
    (allShareholdersMeetingConveningFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_201.shareholdersMeetingConvenerSatisfied f, KR.Act_010513.Art_201.Alt.shareholdersMeetingConvenerSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderShareholdersMeetingConveningFacts f ++ "}")]) true

#eval emitReport cmp_shareholdersMeetingConvenerSatisfied

def cmp_majorityOfAttendingShareholdersVotingRightsThreshold : Report :=
  compareRows (α := Nat × Nat) "majorityOfAttendingShareholdersVotingRightsThreshold"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).flatMap (fun affirmativeVotingRights => ([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).map (fun attendingShareholdersVotingRights => (affirmativeVotingRights, attendingShareholdersVotingRights))))
    (fun (affirmativeVotingRights, attendingShareholdersVotingRights) => (KR.Act_010513.Art_201.majorityOfAttendingShareholdersVotingRightsThreshold affirmativeVotingRights attendingShareholdersVotingRights, KR.Act_010513.Art_201.Alt.majorityOfAttendingShareholdersVotingRightsThreshold affirmativeVotingRights attendingShareholdersVotingRights))
    (fun (affirmativeVotingRights, attendingShareholdersVotingRights) => String.intercalate ", " [s!"affirmativeVotingRights={affirmativeVotingRights}", s!"attendingShareholdersVotingRights={attendingShareholdersVotingRights}"]) false

#eval emitReport cmp_majorityOfAttendingShareholdersVotingRightsThreshold

def cmp_quarterOfTotalIssuedSharesThreshold : Report :=
  compareRows (α := Nat × Nat) "quarterOfTotalIssuedSharesThreshold"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).flatMap (fun affirmativeShares => ([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).map (fun totalIssuedShares => (affirmativeShares, totalIssuedShares))))
    (fun (affirmativeShares, totalIssuedShares) => (KR.Act_010513.Art_201.quarterOfTotalIssuedSharesThreshold affirmativeShares totalIssuedShares, KR.Act_010513.Art_201.Alt.quarterOfTotalIssuedSharesThreshold affirmativeShares totalIssuedShares))
    (fun (affirmativeShares, totalIssuedShares) => String.intercalate ", " [s!"affirmativeShares={affirmativeShares}", s!"totalIssuedShares={totalIssuedShares}"]) false

#eval emitReport cmp_quarterOfTotalIssuedSharesThreshold

def cmp_fifthOfTotalIssuedSharesThreshold : Report :=
  compareRows (α := Nat × Nat) "fifthOfTotalIssuedSharesThreshold"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).flatMap (fun affirmativeShares => ([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).map (fun totalIssuedShares => (affirmativeShares, totalIssuedShares))))
    (fun (affirmativeShares, totalIssuedShares) => (KR.Act_010513.Art_201.fifthOfTotalIssuedSharesThreshold affirmativeShares totalIssuedShares, KR.Act_010513.Art_201.Alt.fifthOfTotalIssuedSharesThreshold affirmativeShares totalIssuedShares))
    (fun (affirmativeShares, totalIssuedShares) => String.intercalate ", " [s!"affirmativeShares={affirmativeShares}", s!"totalIssuedShares={totalIssuedShares}"]) false

#eval emitReport cmp_fifthOfTotalIssuedSharesThreshold

def cmp_shareholdersMeetingResolutionAdopted : Report :=
  compareRows (α := ShareholdersMeetingResolutionFacts) "shareholdersMeetingResolutionAdopted"
    (allShareholdersMeetingResolutionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_201.shareholdersMeetingResolutionAdopted f, KR.Act_010513.Art_201.Alt.shareholdersMeetingResolutionAdopted f))
    (fun f => String.intercalate ", " [("f={" ++ renderShareholdersMeetingResolutionFacts f ++ "}")]) true

#eval emitReport cmp_shareholdersMeetingResolutionAdopted

def cmp_incorporatedArticle190Satisfied : Report :=
  compareRows (α := IncorporatedArticle190Facts) "incorporatedArticle190Satisfied"
    (allIncorporatedArticle190Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_201.incorporatedArticle190Satisfied f, KR.Act_010513.Art_201.Alt.incorporatedArticle190Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticle190Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticle190Satisfied

def cmp_incorporatedArticle191Satisfied : Report :=
  compareRows (α := IncorporatedArticle191Facts) "incorporatedArticle191Satisfied"
    (allIncorporatedArticle191Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_201.incorporatedArticle191Satisfied f, KR.Act_010513.Art_201.Alt.incorporatedArticle191Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticle191Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticle191Satisfied

#eval emitTotal [cmp_shareholdersMeetingConvenerSatisfied,
  cmp_majorityOfAttendingShareholdersVotingRightsThreshold,
  cmp_quarterOfTotalIssuedSharesThreshold,
  cmp_fifthOfTotalIssuedSharesThreshold,
  cmp_shareholdersMeetingResolutionAdopted,
  cmp_incorporatedArticle190Satisfied,
  cmp_incorporatedArticle191Satisfied]

end KR.Act_010513.Art_201.Cmp
