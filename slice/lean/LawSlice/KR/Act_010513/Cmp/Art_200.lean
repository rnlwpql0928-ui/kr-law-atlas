import LawSlice.KR.Act_010513.Art_200
import LawSlice.KR.Act_010513.Alt.Art_200

namespace KR.Act_010513.Art_200.Cmp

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

def fromBitsBoardConvenerFacts (row : List Bool) : BoardConvenerFacts :=
  ⟨row[0]!⟩

def allBoardConvenerFacts : List BoardConvenerFacts :=
  (allBits 1).map fromBitsBoardConvenerFacts

def renderBoardConvenerFacts (x : BoardConvenerFacts) : String :=
  String.intercalate ", " [s!"convenerIsDirector={x.convenerIsDirector}"]

def fromBitsConveningNoticeFacts (row : List Bool) : ConveningNoticeFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!⟩

def allConveningNoticeFacts : List ConveningNoticeFacts :=
  (allBits 6).map fromBitsConveningNoticeFacts

def renderConveningNoticeFacts (x : ConveningNoticeFacts) : String :=
  String.intercalate ", " [s!"isDirector={x.isDirector}",
    s!"intendsToConveneBoard={x.intendsToConveneBoard}",
    s!"notifiedEachDirectorOfConvening={x.notifiedEachDirectorOfConvening}",
    s!"noticeGivenByThreeDaysBeforeMeetingDate={x.noticeGivenByThreeDaysBeforeMeetingDate}",
    s!"articlesOfIncorporationProvideShortenedNoticePeriod={x.articlesOfIncorporationProvideShortenedNoticePeriod}",
    s!"noticeGivenWithinPeriodShortenedAsArticlesProvide={x.noticeGivenWithinPeriodShortenedAsArticlesProvide}"]

def fromBitsBoardResolutionScopeFacts (row : List Bool) : BoardResolutionScopeFacts :=
  ⟨row[0]!, row[1]!⟩

def allBoardResolutionScopeFacts : List BoardResolutionScopeFacts :=
  (allBits 2).map fromBitsBoardResolutionScopeFacts

def renderBoardResolutionScopeFacts (x : BoardResolutionScopeFacts) : String :=
  String.intercalate ", " [s!"boardResolvesOnThatMatter={x.boardResolvesOnThatMatter}",
    s!"matterPrescribedByThisActAndArticlesOfIncorporation={x.matterPrescribedByThisActAndArticlesOfIncorporation}"]

def fromBitsVacancyMeetingFacts (row : List Bool) : VacancyMeetingFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allVacancyMeetingFacts : List VacancyMeetingFacts :=
  (allBits 3).map fromBitsVacancyMeetingFacts

def renderVacancyMeetingFacts (x : VacancyMeetingFacts) : String :=
  String.intercalate ", " [s!"directorVacancyOccurred={x.directorVacancyOccurred}",
    s!"boardConvenedShareholdersMeetingToElectDirector={x.boardConvenedShareholdersMeetingToElectDirector}",
    s!"conveningOfThatMeetingWasImmediate={x.conveningOfThatMeetingWasImmediate}"]

def fromBitsBoardResolutionFacts (row : List Bool) : BoardResolutionFacts :=
  ⟨row[0]!, row[1]!⟩

def allBoardResolutionFacts : List BoardResolutionFacts :=
  (allBits 2).map fromBitsBoardResolutionFacts

def renderBoardResolutionFacts (x : BoardResolutionFacts) : String :=
  String.intercalate ", " [s!"majorityOfDirectorsAttended={x.majorityOfDirectorsAttended}",
    s!"majorityOfAttendingDirectorsApproved={x.majorityOfAttendingDirectorsApproved}"]

def cmp_boardConvenerEligible : Report :=
  compareRows (α := BoardConvenerFacts) "boardConvenerEligible"
    (allBoardConvenerFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_200.boardConvenerEligible f, KR.Act_010513.Art_200.Alt.boardConvenerEligible f))
    (fun f => String.intercalate ", " [("f={" ++ renderBoardConvenerFacts f ++ "}")]) true

#eval emitReport cmp_boardConvenerEligible

def cmp_noticeByThreeDaysBeforeMeetingDate : Report :=
  compareRows (α := Nat) "noticeByThreeDaysBeforeMeetingDate"
    (([0, 2, 3, 4] : List Nat).map (fun daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate => daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate))
    (fun daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate => (KR.Act_010513.Art_200.noticeByThreeDaysBeforeMeetingDate daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate, KR.Act_010513.Art_200.Alt.noticeByThreeDaysBeforeMeetingDate daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate))
    (fun daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate => String.intercalate ", " [s!"daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate={daysFromBoardConveningNoticeByDirectorToEachDirectorUntilMeetingDate}"]) false

#eval emitReport cmp_noticeByThreeDaysBeforeMeetingDate

def cmp_conveningNoticeDutySatisfied : Report :=
  compareRows (α := ConveningNoticeFacts) "conveningNoticeDutySatisfied"
    (allConveningNoticeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_200.conveningNoticeDutySatisfied f, KR.Act_010513.Art_200.Alt.conveningNoticeDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderConveningNoticeFacts f ++ "}")]) true

#eval emitReport cmp_conveningNoticeDutySatisfied

def cmp_boardResolutionScopeSatisfied : Report :=
  compareRows (α := BoardResolutionScopeFacts) "boardResolutionScopeSatisfied"
    (allBoardResolutionScopeFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_200.boardResolutionScopeSatisfied f, KR.Act_010513.Art_200.Alt.boardResolutionScopeSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderBoardResolutionScopeFacts f ++ "}")]) true

#eval emitReport cmp_boardResolutionScopeSatisfied

def cmp_vacancyMeetingDutySatisfied : Report :=
  compareRows (α := VacancyMeetingFacts) "vacancyMeetingDutySatisfied"
    (allVacancyMeetingFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_200.vacancyMeetingDutySatisfied f, KR.Act_010513.Art_200.Alt.vacancyMeetingDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderVacancyMeetingFacts f ++ "}")]) true

#eval emitReport cmp_vacancyMeetingDutySatisfied

def cmp_directorMajorityAttendanceThreshold : Report :=
  compareRows (α := Nat × Nat) "directorMajorityAttendanceThreshold"
    ((List.range 7).flatMap (fun attendingDirectors => (List.range 7).map (fun totalDirectors => (attendingDirectors, totalDirectors))))
    (fun (attendingDirectors, totalDirectors) => (KR.Act_010513.Art_200.directorMajorityAttendanceThreshold attendingDirectors totalDirectors, KR.Act_010513.Art_200.Alt.directorMajorityAttendanceThreshold attendingDirectors totalDirectors))
    (fun (attendingDirectors, totalDirectors) => String.intercalate ", " [s!"attendingDirectors={attendingDirectors}", s!"totalDirectors={totalDirectors}"]) false

#eval emitReport cmp_directorMajorityAttendanceThreshold

def cmp_attendingDirectorMajorityApprovalThreshold : Report :=
  compareRows (α := Nat × Nat) "attendingDirectorMajorityApprovalThreshold"
    ((List.range 7).flatMap (fun approvingDirectors => (List.range 7).map (fun attendingDirectors => (approvingDirectors, attendingDirectors))))
    (fun (approvingDirectors, attendingDirectors) => (KR.Act_010513.Art_200.attendingDirectorMajorityApprovalThreshold approvingDirectors attendingDirectors, KR.Act_010513.Art_200.Alt.attendingDirectorMajorityApprovalThreshold approvingDirectors attendingDirectors))
    (fun (approvingDirectors, attendingDirectors) => String.intercalate ", " [s!"approvingDirectors={approvingDirectors}", s!"attendingDirectors={attendingDirectors}"]) false

#eval emitReport cmp_attendingDirectorMajorityApprovalThreshold

def cmp_boardResolutionAdopted : Report :=
  compareRows (α := BoardResolutionFacts) "boardResolutionAdopted"
    (allBoardResolutionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_200.boardResolutionAdopted f, KR.Act_010513.Art_200.Alt.boardResolutionAdopted f))
    (fun f => String.intercalate ", " [("f={" ++ renderBoardResolutionFacts f ++ "}")]) true

#eval emitReport cmp_boardResolutionAdopted

#eval emitTotal [cmp_boardConvenerEligible,
  cmp_noticeByThreeDaysBeforeMeetingDate,
  cmp_conveningNoticeDutySatisfied,
  cmp_boardResolutionScopeSatisfied,
  cmp_vacancyMeetingDutySatisfied,
  cmp_directorMajorityAttendanceThreshold,
  cmp_attendingDirectorMajorityApprovalThreshold,
  cmp_boardResolutionAdopted]

end KR.Act_010513.Art_200.Cmp
