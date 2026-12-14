import LawSlice.KR.Act_010513.Art_210
import LawSlice.KR.Act_010513.Alt.Art_210

namespace KR.Act_010513.Art_210.Cmp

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

def fromBitsMeetingConveningFacts (row : List Bool) : MeetingConveningFacts :=
  ⟨row[0]!, row[1]!⟩

def allMeetingConveningFacts : List MeetingConveningFacts :=
  (allBits 2).map fromBitsMeetingConveningFacts

def renderMeetingConveningFacts (x : MeetingConveningFacts) : String :=
  String.intercalate ", " [s!"generalMeetingOfMembersOfInvestmentLlcConvened={x.generalMeetingOfMembersOfInvestmentLlcConvened}",
    s!"convenedByCorporateDirector={x.convenedByCorporateDirector}"]

def fromBitsResolutionFacts (row : List Bool) : ResolutionFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allResolutionFacts : List ResolutionFacts :=
  (allBits 4).map fromBitsResolutionFacts

def renderResolutionFacts (x : ResolutionFacts) : String :=
  String.intercalate ", " [s!"matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct={x.matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct}",
    s!"affirmativeMajorityOfVotingRightsOfAttendingMembers={x.affirmativeMajorityOfVotingRightsOfAttendingMembers}",
    s!"affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities={x.affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities}",
    s!"affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities={x.affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities}"]

def fromBitsIncorporatedArticle190Facts (row : List Bool) : IncorporatedArticle190Facts :=
  ⟨row[0]!, row[1]!⟩

def allIncorporatedArticle190Facts : List IncorporatedArticle190Facts :=
  (allBits 2).map fromBitsIncorporatedArticle190Facts

def renderIncorporatedArticle190Facts (x : IncorporatedArticle190Facts) : String :=
  String.intercalate ", " [s!"generalMeetingOfMembersOfInvestmentLlc={x.generalMeetingOfMembersOfInvestmentLlc}",
    s!"article190Paras1And3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLlcWithSubstitutedTerms={x.article190Paras1And3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLlcWithSubstitutedTerms}"]

def cmp_meetingConveningSatisfied : Report :=
  compareRows (α := MeetingConveningFacts) "meetingConveningSatisfied"
    (allMeetingConveningFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_210.meetingConveningSatisfied f, KR.Act_010513.Art_210.Alt.meetingConveningSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderMeetingConveningFacts f ++ "}")]) true

#eval emitReport cmp_meetingConveningSatisfied

def cmp_majorityOfVotingRightsOfAttendingMembers : Report :=
  compareRows (α := Nat × Nat) "majorityOfVotingRightsOfAttendingMembers"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).flatMap (fun affirmativeVotingRights => ([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).map (fun votingRightsOfAttendingMembers => (affirmativeVotingRights, votingRightsOfAttendingMembers))))
    (fun (affirmativeVotingRights, votingRightsOfAttendingMembers) => (KR.Act_010513.Art_210.majorityOfVotingRightsOfAttendingMembers affirmativeVotingRights votingRightsOfAttendingMembers, KR.Act_010513.Art_210.Alt.majorityOfVotingRightsOfAttendingMembers affirmativeVotingRights votingRightsOfAttendingMembers))
    (fun (affirmativeVotingRights, votingRightsOfAttendingMembers) => String.intercalate ", " [s!"affirmativeVotingRights={affirmativeVotingRights}", s!"votingRightsOfAttendingMembers={votingRightsOfAttendingMembers}"]) false

#eval emitReport cmp_majorityOfVotingRightsOfAttendingMembers

def cmp_atLeastOneQuarterOfTotalIssuedEquitySecurities : Report :=
  compareRows (α := Nat × Nat) "atLeastOneQuarterOfTotalIssuedEquitySecurities"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).flatMap (fun affirmativeNumber => ([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).map (fun totalIssuedEquitySecurities => (affirmativeNumber, totalIssuedEquitySecurities))))
    (fun (affirmativeNumber, totalIssuedEquitySecurities) => (KR.Act_010513.Art_210.atLeastOneQuarterOfTotalIssuedEquitySecurities affirmativeNumber totalIssuedEquitySecurities, KR.Act_010513.Art_210.Alt.atLeastOneQuarterOfTotalIssuedEquitySecurities affirmativeNumber totalIssuedEquitySecurities))
    (fun (affirmativeNumber, totalIssuedEquitySecurities) => String.intercalate ", " [s!"affirmativeNumber={affirmativeNumber}", s!"totalIssuedEquitySecurities={totalIssuedEquitySecurities}"]) false

#eval emitReport cmp_atLeastOneQuarterOfTotalIssuedEquitySecurities

def cmp_atLeastOneFifthOfTotalIssuedEquitySecurities : Report :=
  compareRows (α := Nat × Nat) "atLeastOneFifthOfTotalIssuedEquitySecurities"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).flatMap (fun affirmativeNumber => ([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 2012, 2013, 2014] : List Nat).map (fun totalIssuedEquitySecurities => (affirmativeNumber, totalIssuedEquitySecurities))))
    (fun (affirmativeNumber, totalIssuedEquitySecurities) => (KR.Act_010513.Art_210.atLeastOneFifthOfTotalIssuedEquitySecurities affirmativeNumber totalIssuedEquitySecurities, KR.Act_010513.Art_210.Alt.atLeastOneFifthOfTotalIssuedEquitySecurities affirmativeNumber totalIssuedEquitySecurities))
    (fun (affirmativeNumber, totalIssuedEquitySecurities) => String.intercalate ", " [s!"affirmativeNumber={affirmativeNumber}", s!"totalIssuedEquitySecurities={totalIssuedEquitySecurities}"]) false

#eval emitReport cmp_atLeastOneFifthOfTotalIssuedEquitySecurities

def cmp_statutoryMatterResolutionAdopted : Report :=
  compareRows (α := ResolutionFacts) "statutoryMatterResolutionAdopted"
    (allResolutionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_210.statutoryMatterResolutionAdopted f, KR.Act_010513.Art_210.Alt.statutoryMatterResolutionAdopted f))
    (fun f => String.intercalate ", " [("f={" ++ renderResolutionFacts f ++ "}")]) true

#eval emitReport cmp_statutoryMatterResolutionAdopted

def cmp_articlesMatterResolutionPermitted : Report :=
  compareRows (α := ResolutionFacts) "articlesMatterResolutionPermitted"
    (allResolutionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_210.articlesMatterResolutionPermitted f, KR.Act_010513.Art_210.Alt.articlesMatterResolutionPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderResolutionFacts f ++ "}")]) true

#eval emitReport cmp_articlesMatterResolutionPermitted

def cmp_resolutionAdopted : Report :=
  compareRows (α := ResolutionFacts) "resolutionAdopted"
    (allResolutionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_210.resolutionAdopted f, KR.Act_010513.Art_210.Alt.resolutionAdopted f))
    (fun f => String.intercalate ", " [("f={" ++ renderResolutionFacts f ++ "}")]) true

#eval emitReport cmp_resolutionAdopted

def cmp_incorporatedArticle190Satisfied : Report :=
  compareRows (α := IncorporatedArticle190Facts) "incorporatedArticle190Satisfied"
    (allIncorporatedArticle190Facts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_210.incorporatedArticle190Satisfied f, KR.Act_010513.Art_210.Alt.incorporatedArticle190Satisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderIncorporatedArticle190Facts f ++ "}")]) true

#eval emitReport cmp_incorporatedArticle190Satisfied

#eval emitTotal [cmp_meetingConveningSatisfied,
  cmp_majorityOfVotingRightsOfAttendingMembers,
  cmp_atLeastOneQuarterOfTotalIssuedEquitySecurities,
  cmp_atLeastOneFifthOfTotalIssuedEquitySecurities,
  cmp_statutoryMatterResolutionAdopted,
  cmp_articlesMatterResolutionPermitted,
  cmp_resolutionAdopted,
  cmp_incorporatedArticle190Satisfied]

end KR.Act_010513.Art_210.Cmp
