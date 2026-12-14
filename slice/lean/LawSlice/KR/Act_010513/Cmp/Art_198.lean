import LawSlice.KR.Act_010513.Art_198
import LawSlice.KR.Act_010513.Alt.Art_198

namespace KR.Act_010513.Art_198.Cmp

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

def fromBitsRepresentationFacts (row : List Bool) : RepresentationFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allRepresentationFacts : List RepresentationFacts :=
  (allBits 3).map fromBitsRepresentationFacts

def renderRepresentationFacts (x : RepresentationFacts) : String :=
  String.intercalate ", " [s!"isCorporateDirector={x.isCorporateDirector}",
    s!"representsInvestmentCompany={x.representsInvestmentCompany}",
    s!"executesInvestmentCompanyBusiness={x.executesInvestmentCompanyBusiness}"]

def fromBitsBoardResolutionBusinessFacts (row : List Bool) : BoardResolutionBusinessFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allBoardResolutionBusinessFacts : List BoardResolutionBusinessFacts :=
  (allBits 4).map fromBitsBoardResolutionBusinessFacts

def renderBoardResolutionBusinessFacts (x : BoardResolutionBusinessFacts) : String :=
  String.intercalate ", " [s!"conclusionOfBusinessConsignmentContractIncludingAmendmentWithManagerTrusteeDealerBrokerAndGeneralAdministrator={x.conclusionOfBusinessConsignmentContractIncludingAmendmentWithManagerTrusteeDealerBrokerAndGeneralAdministrator}",
    s!"paymentOfFeesArisingFromAssetManagementOrCustodyEtc={x.paymentOfFeesArisingFromAssetManagementOrCustodyEtc}",
    s!"matterConcerningDistributionOfMoneyAndDividendOfShares={x.matterConcerningDistributionOfMoneyAndDividendOfShares}",
    s!"matterImportantToInvestmentCompanyOperationSetByArticlesOfIncorporation={x.matterImportantToInvestmentCompanyOperationSetByArticlesOfIncorporation}"]

def fromBitsBoardResolutionDutyFacts (row : List Bool) : BoardResolutionDutyFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allBoardResolutionDutyFacts : List BoardResolutionDutyFacts :=
  (allBits 3).map fromBitsBoardResolutionDutyFacts

def renderBoardResolutionDutyFacts (x : BoardResolutionDutyFacts) : String :=
  String.intercalate ", " [s!"isCorporateDirector={x.isCorporateDirector}",
    s!"intendsToExecuteThatBusiness={x.intendsToExecuteThatBusiness}",
    s!"wentThroughBoardResolution={x.wentThroughBoardResolution}"]

def fromBitsPeriodicBoardReportFacts (row : List Bool) : PeriodicBoardReportFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allPeriodicBoardReportFacts : List PeriodicBoardReportFacts :=
  (allBits 3).map fromBitsPeriodicBoardReportFacts

def renderPeriodicBoardReportFacts (x : PeriodicBoardReportFacts) : String :=
  String.intercalate ", " [s!"isCorporateDirector={x.isCorporateDirector}",
    s!"reportedToBoardAtLeastOnceEveryThreeMonths={x.reportedToBoardAtLeastOnceEveryThreeMonths}",
    s!"reportCoversItsBusinessExecutionStatusAndAssetManagementDetails={x.reportCoversItsBusinessExecutionStatusAndAssetManagementDetails}"]

def fromBitsDutyPerformerFacts (row : List Bool) : DutyPerformerFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allDutyPerformerFacts : List DutyPerformerFacts :=
  (allBits 5).map fromBitsDutyPerformerFacts

def renderDutyPerformerFacts (x : DutyPerformerFacts) : String :=
  String.intercalate ", " [s!"isCorporateDirector={x.isCorporateDirector}",
    s!"specifiedCorporateDirectorDuties={x.specifiedCorporateDirectorDuties}",
    s!"personToPerformThoseDutiesIsAmongItsOfficersAndEmployees={x.personToPerformThoseDutiesIsAmongItsOfficersAndEmployees}",
    s!"appointedPersonFromItsOfficersAndEmployeesToPerformThoseDuties={x.appointedPersonFromItsOfficersAndEmployeesToPerformThoseDuties}",
    s!"collectiveInvestmentBusinessEntityNotifiedInvestmentCompanyInWritingOfThatAppointment={x.collectiveInvestmentBusinessEntityNotifiedInvestmentCompanyInWritingOfThatAppointment}"]

def fromBitsDeemedActFacts (row : List Bool) : DeemedActFacts :=
  ⟨row[0]!, row[1]!⟩

def allDeemedActFacts : List DeemedActFacts :=
  (allBits 2).map fromBitsDeemedActFacts

def renderDeemedActFacts (x : DeemedActFacts) : String :=
  String.intercalate ", " [s!"personNotifiedToInvestmentCompanyUnderParagraph4={x.personNotifiedToInvestmentCompanyUnderParagraph4}",
    s!"actDoneWithinScopeOfThoseDuties={x.actDoneWithinScopeOfThoseDuties}"]

def cmp_representationAndExecutionSatisfied : Report :=
  compareRows (α := RepresentationFacts) "representationAndExecutionSatisfied"
    (allRepresentationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_198.representationAndExecutionSatisfied f, KR.Act_010513.Art_198.Alt.representationAndExecutionSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderRepresentationFacts f ++ "}")]) true

#eval emitReport cmp_representationAndExecutionSatisfied

def cmp_boardResolutionRequiredBusiness : Report :=
  compareRows (α := BoardResolutionBusinessFacts) "boardResolutionRequiredBusiness"
    (allBoardResolutionBusinessFacts.map (fun b => b))
    (fun b => (KR.Act_010513.Art_198.boardResolutionRequiredBusiness b, KR.Act_010513.Art_198.Alt.boardResolutionRequiredBusiness b))
    (fun b => String.intercalate ", " [("b={" ++ renderBoardResolutionBusinessFacts b ++ "}")]) true

#eval emitReport cmp_boardResolutionRequiredBusiness

def cmp_boardResolutionDutySatisfied : Report :=
  compareRows (α := BoardResolutionDutyFacts × BoardResolutionBusinessFacts) "boardResolutionDutySatisfied"
    (allBoardResolutionDutyFacts.flatMap (fun f => allBoardResolutionBusinessFacts.map (fun b => (f, b))))
    (fun (f, b) => (KR.Act_010513.Art_198.boardResolutionDutySatisfied f b, KR.Act_010513.Art_198.Alt.boardResolutionDutySatisfied f b))
    (fun (f, b) => String.intercalate ", " [("f={" ++ renderBoardResolutionDutyFacts f ++ "}"), ("b={" ++ renderBoardResolutionBusinessFacts b ++ "}")]) true

#eval emitReport cmp_boardResolutionDutySatisfied

def cmp_atLeastOnceEveryThreeMonths : Report :=
  compareRows (α := Nat) "atLeastOnceEveryThreeMonths"
    (([0, 1, 2, 3, 4] : List Nat).map (fun corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod => corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod))
    (fun corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod => (KR.Act_010513.Art_198.atLeastOnceEveryThreeMonths corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod, KR.Act_010513.Art_198.Alt.atLeastOnceEveryThreeMonths corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod))
    (fun corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod => String.intercalate ", " [s!"corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod={corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod}"]) false

#eval emitReport cmp_atLeastOnceEveryThreeMonths

def cmp_periodicBoardReportDutySatisfied : Report :=
  compareRows (α := PeriodicBoardReportFacts) "periodicBoardReportDutySatisfied"
    (allPeriodicBoardReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_198.periodicBoardReportDutySatisfied f, KR.Act_010513.Art_198.Alt.periodicBoardReportDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderPeriodicBoardReportFacts f ++ "}")]) true

#eval emitReport cmp_periodicBoardReportDutySatisfied

def cmp_dutyPerformerAppointmentPermitted : Report :=
  compareRows (α := DutyPerformerFacts) "dutyPerformerAppointmentPermitted"
    (allDutyPerformerFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_198.dutyPerformerAppointmentPermitted f, KR.Act_010513.Art_198.Alt.dutyPerformerAppointmentPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderDutyPerformerFacts f ++ "}")]) true

#eval emitReport cmp_dutyPerformerAppointmentPermitted

def cmp_dutyPerformerNoticeDutySatisfied : Report :=
  compareRows (α := DutyPerformerFacts) "dutyPerformerNoticeDutySatisfied"
    (allDutyPerformerFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_198.dutyPerformerNoticeDutySatisfied f, KR.Act_010513.Art_198.Alt.dutyPerformerNoticeDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderDutyPerformerFacts f ++ "}")]) true

#eval emitReport cmp_dutyPerformerNoticeDutySatisfied

def cmp_deemedCorporateDirectorAct : Report :=
  compareRows (α := DeemedActFacts) "deemedCorporateDirectorAct"
    (allDeemedActFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_198.deemedCorporateDirectorAct f, KR.Act_010513.Art_198.Alt.deemedCorporateDirectorAct f))
    (fun f => String.intercalate ", " [("f={" ++ renderDeemedActFacts f ++ "}")]) true

#eval emitReport cmp_deemedCorporateDirectorAct

#eval emitTotal [cmp_representationAndExecutionSatisfied,
  cmp_boardResolutionRequiredBusiness,
  cmp_boardResolutionDutySatisfied,
  cmp_atLeastOnceEveryThreeMonths,
  cmp_periodicBoardReportDutySatisfied,
  cmp_dutyPerformerAppointmentPermitted,
  cmp_dutyPerformerNoticeDutySatisfied,
  cmp_deemedCorporateDirectorAct]

end KR.Act_010513.Art_198.Cmp
