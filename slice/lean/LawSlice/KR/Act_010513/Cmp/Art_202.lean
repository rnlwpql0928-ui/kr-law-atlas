import LawSlice.KR.Act_010513.Art_202
import LawSlice.KR.Act_010513.Alt.Art_202

namespace KR.Act_010513.Art_202.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
-- withinTwoWeeks also samples 13, 14, 15 (two weeks counted in days).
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

def fromBitsDecree231_2Facts (row : List Bool) : Decree231_2Facts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!, row[10]!⟩

def allDecree231_2Facts : List Decree231_2Facts :=
  (allBits 11).map fromBitsDecree231_2Facts

def renderDecree231_2Facts (x : Decree231_2Facts) : String :=
  String.intercalate ", " [s!"shareholderIsPersonFallingUnderAnyItemOfActArticle6Para6={x.shareholderIsPersonFallingUnderAnyItemOfActArticle6Para6}",
    s!"shareholderIsSchoolJuridicalPersonUnderPrivateSchoolsActArticle2Item2={x.shareholderIsSchoolJuridicalPersonUnderPrivateSchoolsActArticle2Item2}",
    s!"shareholderIsPublicInterestCorporationUnderPublicInterestCorporationsActArticle2={x.shareholderIsPublicInterestCorporationUnderPublicInterestCorporationsActArticle2}",
    s!"shareholderIsInHouseWelfareFundCorporationUnderFrameworkActOnWorkerWelfareArticle52Para2={x.shareholderIsInHouseWelfareFundCorporationUnderFrameworkActOnWorkerWelfareArticle52Para2}",
    s!"shareholderIsPersonFallingUnderDecreeArticle10Para3Item13={x.shareholderIsPersonFallingUnderDecreeArticle10Para3Item13}",
    s!"shareholderIsOtherPersonDesignatedInFscNotice={x.shareholderIsOtherPersonDesignatedInFscNotice}",
    s!"shareholderInvestsInInvestmentCompanyEstablishedUnderFscNoticeStandardsOnInvestmentStructureAndManagementEntitiesEtc={x.shareholderInvestsInInvestmentCompanyEstablishedUnderFscNoticeStandardsOnInvestmentStructureAndManagementEntitiesEtc}",
    s!"shareholderIsInvestmentCompanyUnderItem1_2={x.shareholderIsInvestmentCompanyUnderItem1_2}",
    s!"shareholderIsInvestmentTrustEstablishedUnderDecreeArticle224_2Item1_2={x.shareholderIsInvestmentTrustEstablishedUnderDecreeArticle224_2Item1_2}",
    s!"oneMonthNotElapsedSinceInvestmentCompanyInitialIncorporationDate={x.oneMonthNotElapsedSinceInvestmentCompanyInitialIncorporationDate}",
    s!"oneMonthNotElapsedSinceDateInvestmentCompanyShareholderTotalBecameOne={x.oneMonthNotElapsedSinceDateInvestmentCompanyShareholderTotalBecameOne}"]

def fromBitsDissolutionGroundFacts (row : List Bool) : DissolutionGroundFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!⟩

def allDissolutionGroundFacts : List DissolutionGroundFacts :=
  (allBits 9).map fromBitsDissolutionGroundFacts

def renderDissolutionGroundFacts (x : DissolutionGroundFacts) : String :=
  String.intercalate ", " [s!"durationPrescribedInArticlesOfIncorporationExpired={x.durationPrescribedInArticlesOfIncorporationExpired}",
    s!"otherDissolutionGroundOccurred={x.otherDissolutionGroundOccurred}",
    s!"dissolutionResolvedAtShareholdersMeeting={x.dissolutionResolvedAtShareholdersMeeting}",
    s!"investmentCompanyAbsorbedInMerger={x.investmentCompanyAbsorbedInMerger}",
    s!"investmentCompanyBankrupt={x.investmentCompanyBankrupt}",
    s!"courtOrderOrJudgment={x.courtOrderOrJudgment}",
    s!"investmentCompanyRegistrationCancelled={x.investmentCompanyRegistrationCancelled}",
    s!"shareholderTotalExcludingShareholdersThatAreCorporateDirectorsBecameOne={x.shareholderTotalExcludingShareholdersThatAreCorporateDirectorsBecameOne}",
    s!"noConcernOfHarmingSoundTradingOrder={x.noConcernOfHarmingSoundTradingOrder}"]

def fromBitsDissolutionReportFacts (row : List Bool) : DissolutionReportFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allDissolutionReportFacts : List DissolutionReportFacts :=
  (allBits 7).map fromBitsDissolutionReportFacts

def renderDissolutionReportFacts (x : DissolutionReportFacts) : String :=
  String.intercalate ", " [s!"liquidatorOfDissolvedInvestmentCompany={x.liquidatorOfDissolvedInvestmentCompany}",
    s!"liquidatorIsCorporateDirector={x.liquidatorIsCorporateDirector}",
    s!"reportedDissolutionReasonAndDateToFsc={x.reportedDissolutionReasonAndDateToFsc}",
    s!"reportedLiquidatorNameAndResidentRegistrationNumberToFsc={x.reportedLiquidatorNameAndResidentRegistrationNumberToFsc}",
    s!"reportedCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumberToFsc={x.reportedCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumberToFsc}",
    s!"reportedLiquidationSupervisorNameAndResidentRegistrationNumberToFsc={x.reportedLiquidationSupervisorNameAndResidentRegistrationNumberToFsc}",
    s!"reportedToFscWithinThirtyDaysFromDissolutionDate={x.reportedToFscWithinThirtyDaysFromDissolutionDate}"]

def fromBitsDecree232LiquidatorDocumentFacts (row : List Bool) : Decree232LiquidatorDocumentFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allDecree232LiquidatorDocumentFacts : List Decree232LiquidatorDocumentFacts :=
  (allBits 7).map fromBitsDecree232LiquidatorDocumentFacts

def renderDecree232LiquidatorDocumentFacts (x : Decree232LiquidatorDocumentFacts) : String :=
  String.intercalate ", " [s!"corporateDirectorBecameLiquidator={x.corporateDirectorBecameLiquidator}",
    s!"personPrescribedInArticlesOfIncorporationBecameLiquidator={x.personPrescribedInArticlesOfIncorporationBecameLiquidator}",
    s!"liquidatorAppointedAtShareholdersMeeting={x.liquidatorAppointedAtShareholdersMeeting}",
    s!"liquidatorAppointedByFsc={x.liquidatorAppointedByFsc}",
    s!"articlesOfIncorporationAttached={x.articlesOfIncorporationAttached}",
    s!"copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached={x.copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached}",
    s!"writtenProofOfFscLiquidatorAppointmentAttached={x.writtenProofOfFscLiquidatorAppointmentAttached}"]

def fromBitsLiquidatorRegistrationFacts (row : List Bool) : LiquidatorRegistrationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!⟩

def allLiquidatorRegistrationFacts : List LiquidatorRegistrationFacts :=
  (allBits 9).map fromBitsLiquidatorRegistrationFacts

def renderLiquidatorRegistrationFacts (x : LiquidatorRegistrationFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyDissolved={x.investmentCompanyDissolved}",
    s!"liquidatorAppointed={x.liquidatorAppointed}",
    s!"registeredWithinTwoWeeksFromDissolutionDate={x.registeredWithinTwoWeeksFromDissolutionDate}",
    s!"registeredWithinTwoWeeksFromLiquidatorAppointmentDate={x.registeredWithinTwoWeeksFromLiquidatorAppointmentDate}",
    s!"liquidatorIsCorporateDirector={x.liquidatorIsCorporateDirector}",
    s!"registeredLiquidatorNameAndResidentRegistrationNumber={x.registeredLiquidatorNameAndResidentRegistrationNumber}",
    s!"registeredCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumber={x.registeredCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumber}",
    s!"representativeLiquidatorAmongLiquidatorsOrJointRepresentationOfInvestmentCompanyByTwoOrMoreLiquidatorsDetermined={x.representativeLiquidatorAmongLiquidatorsOrJointRepresentationOfInvestmentCompanyByTwoOrMoreLiquidatorsDetermined}",
    s!"registeredContentOfRepresentativeLiquidatorOrJointRepresentationDetermination={x.registeredContentOfRepresentativeLiquidatorOrJointRepresentationDetermination}"]

def fromBitsDecree232LiquidationSupervisorDocumentFacts (row : List Bool) : Decree232LiquidationSupervisorDocumentFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!⟩

def allDecree232LiquidationSupervisorDocumentFacts : List Decree232LiquidationSupervisorDocumentFacts :=
  (allBits 7).map fromBitsDecree232LiquidationSupervisorDocumentFacts

def renderDecree232LiquidationSupervisorDocumentFacts (x : Decree232LiquidationSupervisorDocumentFacts) : String :=
  String.intercalate ", " [s!"supervisoryDirectorBecameLiquidationSupervisor={x.supervisoryDirectorBecameLiquidationSupervisor}",
    s!"personPrescribedInArticlesOfIncorporationBecameLiquidationSupervisor={x.personPrescribedInArticlesOfIncorporationBecameLiquidationSupervisor}",
    s!"liquidationSupervisorAppointedAtShareholdersMeeting={x.liquidationSupervisorAppointedAtShareholdersMeeting}",
    s!"liquidationSupervisorAppointedByFsc={x.liquidationSupervisorAppointedByFsc}",
    s!"articlesOfIncorporationAttached={x.articlesOfIncorporationAttached}",
    s!"copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached={x.copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached}",
    s!"writtenProofOfFscLiquidationSupervisorAppointmentAttached={x.writtenProofOfFscLiquidationSupervisorAppointmentAttached}"]

def fromBitsLiquidationSupervisorRegistrationFacts (row : List Bool) : LiquidationSupervisorRegistrationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allLiquidationSupervisorRegistrationFacts : List LiquidationSupervisorRegistrationFacts :=
  (allBits 5).map fromBitsLiquidationSupervisorRegistrationFacts

def renderLiquidationSupervisorRegistrationFacts (x : LiquidationSupervisorRegistrationFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyDissolved={x.investmentCompanyDissolved}",
    s!"liquidationSupervisorAppointed={x.liquidationSupervisorAppointed}",
    s!"registeredWithinTwoWeeksFromDissolutionDate={x.registeredWithinTwoWeeksFromDissolutionDate}",
    s!"registeredWithinTwoWeeksFromLiquidationSupervisorAppointmentDate={x.registeredWithinTwoWeeksFromLiquidationSupervisorAppointmentDate}",
    s!"registeredLiquidationSupervisorNameAndResidentRegistrationNumber={x.registeredLiquidationSupervisorNameAndResidentRegistrationNumber}"]

def fromBitsLiquidationCommitteeFacts (row : List Bool) : LiquidationCommitteeFacts :=
  ⟨row[0]!, row[1]!⟩

def allLiquidationCommitteeFacts : List LiquidationCommitteeFacts :=
  (allBits 2).map fromBitsLiquidationCommitteeFacts

def renderLiquidationCommitteeFacts (x : LiquidationCommitteeFacts) : String :=
  String.intercalate ", " [s!"investmentCompanyDissolved={x.investmentCompanyDissolved}",
    s!"liquidationCommitteeComposedOfLiquidatorsAndLiquidationSupervisorsEstablished={x.liquidationCommitteeComposedOfLiquidatorsAndLiquidationSupervisorsEstablished}"]

def fromBitsDefaultLiquidatorFacts (row : List Bool) : DefaultLiquidatorFacts :=
  ⟨row[0]!⟩

def allDefaultLiquidatorFacts : List DefaultLiquidatorFacts :=
  (allBits 1).map fromBitsDefaultLiquidatorFacts

def renderDefaultLiquidatorFacts (x : DefaultLiquidatorFacts) : String :=
  String.intercalate ", " [s!"otherwiseProvidedInArticlesOfIncorporationOrByShareholdersMeeting={x.otherwiseProvidedInArticlesOfIncorporationOrByShareholdersMeeting}"]

def fromBitsFscAppointmentOnClaimFacts (row : List Bool) : FscAppointmentOnClaimFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allFscAppointmentOnClaimFacts : List FscAppointmentOnClaimFacts :=
  (allBits 4).map fromBitsFscAppointmentOnClaimFacts

def renderFscAppointmentOnClaimFacts (x : FscAppointmentOnClaimFacts) : String :=
  String.intercalate ", " [s!"liquidatorOrLiquidationSupervisorAbsent={x.liquidatorOrLiquidationSupervisorAbsent}",
    s!"liquidatingUnderCommercialActArticle193Para1={x.liquidatingUnderCommercialActArticle193Para1}",
    s!"interestedPartyClaimedAppointmentOfLiquidatorAndLiquidationSupervisor={x.interestedPartyClaimedAppointmentOfLiquidatorAndLiquidationSupervisor}",
    s!"fscAppointedLiquidatorAndLiquidationSupervisor={x.fscAppointedLiquidatorAndLiquidationSupervisor}"]

def fromBitsFscExOfficioAppointmentFacts (row : List Bool) : FscExOfficioAppointmentFacts :=
  ⟨row[0]!⟩

def allFscExOfficioAppointmentFacts : List FscExOfficioAppointmentFacts :=
  (allBits 1).map fromBitsFscExOfficioAppointmentFacts

def renderFscExOfficioAppointmentFacts (x : FscExOfficioAppointmentFacts) : String :=
  String.intercalate ", " [s!"fscAppointedLiquidatorAndLiquidationSupervisorExOfficio={x.fscAppointedLiquidatorAndLiquidationSupervisorExOfficio}"]

def fromBitsDismissalFacts (row : List Bool) : DismissalFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allDismissalFacts : List DismissalFacts :=
  (allBits 5).map fromBitsDismissalFacts

def renderDismissalFacts (x : DismissalFacts) : String :=
  String.intercalate ", " [s!"liquidatorOrLiquidationSupervisorMarkedlyUnfitInExecutingDuties={x.liquidatorOrLiquidationSupervisorMarkedlyUnfitInExecutingDuties}",
    s!"liquidatorOrLiquidationSupervisorHasSeriousViolationOfLawsInExecutingDuties={x.liquidatorOrLiquidationSupervisorHasSeriousViolationOfLawsInExecutingDuties}",
    s!"fscActingExOfficio={x.fscActingExOfficio}",
    s!"interestedPartyClaimedDismissal={x.interestedPartyClaimedDismissal}",
    s!"fscDismissedLiquidatorOrLiquidationSupervisor={x.fscDismissedLiquidatorOrLiquidationSupervisor}"]

def fromBitsFscRegistrationCommissionFacts (row : List Bool) : FscRegistrationCommissionFacts :=
  ⟨row[0]!, row[1]!⟩

def allFscRegistrationCommissionFacts : List FscRegistrationCommissionFacts :=
  (allBits 2).map fromBitsFscRegistrationCommissionFacts

def renderFscRegistrationCommissionFacts (x : FscRegistrationCommissionFacts) : String :=
  String.intercalate ", " [s!"writtenProofOfRegistrationCauseAttached={x.writtenProofOfRegistrationCauseAttached}",
    s!"relevantRegistrationCommissionedToRegistryOfficeWithJurisdictionOverInvestmentCompanyLocation={x.relevantRegistrationCommissionedToRegistryOfficeWithJurisdictionOverInvestmentCompanyLocation}"]

def cmp_decree231_2Item1_2Person : Report :=
  compareRows (α := Decree231_2Facts) "decree231_2Item1_2Person"
    (allDecree231_2Facts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_202.decree231_2Item1_2Person d, KR.Act_010513.Art_202.Alt.decree231_2Item1_2Person d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree231_2Facts d ++ "}")]) true

#eval emitReport cmp_decree231_2Item1_2Person

def cmp_decree231_2Item1_2Case : Report :=
  compareRows (α := Decree231_2Facts) "decree231_2Item1_2Case"
    (allDecree231_2Facts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_202.decree231_2Item1_2Case d, KR.Act_010513.Art_202.Alt.decree231_2Item1_2Case d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree231_2Facts d ++ "}")]) true

#eval emitReport cmp_decree231_2Item1_2Case

def cmp_decree231_2SoleShareholderExceptionCase : Report :=
  compareRows (α := Decree231_2Facts) "decree231_2SoleShareholderExceptionCase"
    (allDecree231_2Facts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_202.decree231_2SoleShareholderExceptionCase d, KR.Act_010513.Art_202.Alt.decree231_2SoleShareholderExceptionCase d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree231_2Facts d ++ "}")]) true

#eval emitReport cmp_decree231_2SoleShareholderExceptionCase

def cmp_shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne : Report :=
  compareRows (α := Nat) "shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne"
    (([0, 1, 2, 6, 7, 8] : List Nat).map (fun shareholderTotalExcludingShareholdersThatAreCorporateDirectors => shareholderTotalExcludingShareholdersThatAreCorporateDirectors))
    (fun shareholderTotalExcludingShareholdersThatAreCorporateDirectors => (KR.Act_010513.Art_202.shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne shareholderTotalExcludingShareholdersThatAreCorporateDirectors, KR.Act_010513.Art_202.Alt.shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne shareholderTotalExcludingShareholdersThatAreCorporateDirectors))
    (fun shareholderTotalExcludingShareholdersThatAreCorporateDirectors => String.intercalate ", " [s!"shareholderTotalExcludingShareholdersThatAreCorporateDirectors={shareholderTotalExcludingShareholdersThatAreCorporateDirectors}"]) false

#eval emitReport cmp_shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne

def cmp_soleShareholderDissolutionGround : Report :=
  compareRows (α := DissolutionGroundFacts × Decree231_2Facts) "soleShareholderDissolutionGround"
    ((sampleBits 20).map (fun row => (fromBitsDissolutionGroundFacts (row.drop 0), fromBitsDecree231_2Facts (row.drop 9))))
    (fun (g, d) => (KR.Act_010513.Art_202.soleShareholderDissolutionGround g d, KR.Act_010513.Art_202.Alt.soleShareholderDissolutionGround g d))
    (fun (g, d) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("d={" ++ renderDecree231_2Facts d ++ "}")]) false

#eval emitReport cmp_soleShareholderDissolutionGround

def cmp_dissolutionGround : Report :=
  compareRows (α := DissolutionGroundFacts × Decree231_2Facts) "dissolutionGround"
    ((sampleBits 20).map (fun row => (fromBitsDissolutionGroundFacts (row.drop 0), fromBitsDecree231_2Facts (row.drop 9))))
    (fun (g, d) => (KR.Act_010513.Art_202.dissolutionGround g d, KR.Act_010513.Art_202.Alt.dissolutionGround g d))
    (fun (g, d) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("d={" ++ renderDecree231_2Facts d ++ "}")]) false

#eval emitReport cmp_dissolutionGround

def cmp_withinThirtyDaysFromDissolutionDate : Report :=
  compareRows (α := Nat) "withinThirtyDaysFromDissolutionDate"
    (([0, 1, 2, 3, 4, 5, 6, 27, 28, 29, 30, 31, 2007, 2008, 2009, 2012, 2013, 2014] : List Nat).map (fun daysFromDissolutionDateToReport => daysFromDissolutionDateToReport))
    (fun daysFromDissolutionDateToReport => (KR.Act_010513.Art_202.withinThirtyDaysFromDissolutionDate daysFromDissolutionDateToReport, KR.Act_010513.Art_202.Alt.withinThirtyDaysFromDissolutionDate daysFromDissolutionDateToReport))
    (fun daysFromDissolutionDateToReport => String.intercalate ", " [s!"daysFromDissolutionDateToReport={daysFromDissolutionDateToReport}"]) false

#eval emitReport cmp_withinThirtyDaysFromDissolutionDate

def cmp_liquidatorDissolutionReportSatisfied : Report :=
  compareRows (α := DissolutionReportFacts) "liquidatorDissolutionReportSatisfied"
    (allDissolutionReportFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_202.liquidatorDissolutionReportSatisfied f, KR.Act_010513.Art_202.Alt.liquidatorDissolutionReportSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderDissolutionReportFacts f ++ "}")]) true

#eval emitReport cmp_liquidatorDissolutionReportSatisfied

def cmp_decree232LiquidatorRegistrationDocumentsAttached : Report :=
  compareRows (α := Decree232LiquidatorDocumentFacts) "decree232LiquidatorRegistrationDocumentsAttached"
    (allDecree232LiquidatorDocumentFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_202.decree232LiquidatorRegistrationDocumentsAttached d, KR.Act_010513.Art_202.Alt.decree232LiquidatorRegistrationDocumentsAttached d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree232LiquidatorDocumentFacts d ++ "}")]) true

#eval emitReport cmp_decree232LiquidatorRegistrationDocumentsAttached

def cmp_withinTwoWeeks : Report :=
  compareRows (α := Nat) "withinTwoWeeks"
    (([0, 1, 2, 3, 13, 14, 15] : List Nat).map (fun daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration => daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration))
    (fun daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration => (KR.Act_010513.Art_202.withinTwoWeeks daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration, KR.Act_010513.Art_202.Alt.withinTwoWeeks daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration))
    (fun daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration => String.intercalate ", " [s!"daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration={daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration}"]) false

#eval emitReport cmp_withinTwoWeeks

def cmp_liquidatorRegistrationRequired : Report :=
  compareRows (α := LiquidatorRegistrationFacts × Decree232LiquidatorDocumentFacts) "liquidatorRegistrationRequired"
    (allLiquidatorRegistrationFacts.flatMap (fun f => allDecree232LiquidatorDocumentFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_202.liquidatorRegistrationRequired f d, KR.Act_010513.Art_202.Alt.liquidatorRegistrationRequired f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderLiquidatorRegistrationFacts f ++ "}"), ("d={" ++ renderDecree232LiquidatorDocumentFacts d ++ "}")]) true

#eval emitReport cmp_liquidatorRegistrationRequired

def cmp_liquidatorRegistrationItemsRegistered : Report :=
  compareRows (α := LiquidatorRegistrationFacts) "liquidatorRegistrationItemsRegistered"
    (allLiquidatorRegistrationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_202.liquidatorRegistrationItemsRegistered f, KR.Act_010513.Art_202.Alt.liquidatorRegistrationItemsRegistered f))
    (fun f => String.intercalate ", " [("f={" ++ renderLiquidatorRegistrationFacts f ++ "}")]) true

#eval emitReport cmp_liquidatorRegistrationItemsRegistered

def cmp_liquidatorRegistrationSatisfied : Report :=
  compareRows (α := LiquidatorRegistrationFacts × Decree232LiquidatorDocumentFacts) "liquidatorRegistrationSatisfied"
    (allLiquidatorRegistrationFacts.flatMap (fun f => allDecree232LiquidatorDocumentFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_202.liquidatorRegistrationSatisfied f d, KR.Act_010513.Art_202.Alt.liquidatorRegistrationSatisfied f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderLiquidatorRegistrationFacts f ++ "}"), ("d={" ++ renderDecree232LiquidatorDocumentFacts d ++ "}")]) true

#eval emitReport cmp_liquidatorRegistrationSatisfied

def cmp_decree232LiquidationSupervisorRegistrationDocumentsAttached : Report :=
  compareRows (α := Decree232LiquidationSupervisorDocumentFacts) "decree232LiquidationSupervisorRegistrationDocumentsAttached"
    (allDecree232LiquidationSupervisorDocumentFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_202.decree232LiquidationSupervisorRegistrationDocumentsAttached d, KR.Act_010513.Art_202.Alt.decree232LiquidationSupervisorRegistrationDocumentsAttached d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecree232LiquidationSupervisorDocumentFacts d ++ "}")]) true

#eval emitReport cmp_decree232LiquidationSupervisorRegistrationDocumentsAttached

def cmp_liquidationSupervisorRegistrationRequired : Report :=
  compareRows (α := LiquidationSupervisorRegistrationFacts × Decree232LiquidationSupervisorDocumentFacts) "liquidationSupervisorRegistrationRequired"
    (allLiquidationSupervisorRegistrationFacts.flatMap (fun f => allDecree232LiquidationSupervisorDocumentFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_202.liquidationSupervisorRegistrationRequired f d, KR.Act_010513.Art_202.Alt.liquidationSupervisorRegistrationRequired f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderLiquidationSupervisorRegistrationFacts f ++ "}"), ("d={" ++ renderDecree232LiquidationSupervisorDocumentFacts d ++ "}")]) true

#eval emitReport cmp_liquidationSupervisorRegistrationRequired

def cmp_liquidationSupervisorRegistrationSatisfied : Report :=
  compareRows (α := LiquidationSupervisorRegistrationFacts × Decree232LiquidationSupervisorDocumentFacts) "liquidationSupervisorRegistrationSatisfied"
    (allLiquidationSupervisorRegistrationFacts.flatMap (fun f => allDecree232LiquidationSupervisorDocumentFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_202.liquidationSupervisorRegistrationSatisfied f d, KR.Act_010513.Art_202.Alt.liquidationSupervisorRegistrationSatisfied f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderLiquidationSupervisorRegistrationFacts f ++ "}"), ("d={" ++ renderDecree232LiquidationSupervisorDocumentFacts d ++ "}")]) true

#eval emitReport cmp_liquidationSupervisorRegistrationSatisfied

def cmp_liquidationCommitteeRequired : Report :=
  compareRows (α := LiquidationCommitteeFacts × DissolutionGroundFacts) "liquidationCommitteeRequired"
    (allLiquidationCommitteeFacts.flatMap (fun c => allDissolutionGroundFacts.map (fun g => (c, g))))
    (fun (c, g) => (KR.Act_010513.Art_202.liquidationCommitteeRequired c g, KR.Act_010513.Art_202.Alt.liquidationCommitteeRequired c g))
    (fun (c, g) => String.intercalate ", " [("c={" ++ renderLiquidationCommitteeFacts c ++ "}"), ("g={" ++ renderDissolutionGroundFacts g ++ "}")]) true

#eval emitReport cmp_liquidationCommitteeRequired

def cmp_liquidationCommitteeSatisfied : Report :=
  compareRows (α := LiquidationCommitteeFacts × DissolutionGroundFacts) "liquidationCommitteeSatisfied"
    (allLiquidationCommitteeFacts.flatMap (fun c => allDissolutionGroundFacts.map (fun g => (c, g))))
    (fun (c, g) => (KR.Act_010513.Art_202.liquidationCommitteeSatisfied c g, KR.Act_010513.Art_202.Alt.liquidationCommitteeSatisfied c g))
    (fun (c, g) => String.intercalate ", " [("c={" ++ renderLiquidationCommitteeFacts c ++ "}"), ("g={" ++ renderDissolutionGroundFacts g ++ "}")]) true

#eval emitReport cmp_liquidationCommitteeSatisfied

def cmp_corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor : Report :=
  compareRows (α := DissolutionGroundFacts × Decree231_2Facts × DefaultLiquidatorFacts) "corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor"
    ((sampleBits 21).map (fun row => (fromBitsDissolutionGroundFacts (row.drop 0), fromBitsDecree231_2Facts (row.drop 9), fromBitsDefaultLiquidatorFacts (row.drop 20))))
    (fun (g, d, e) => (KR.Act_010513.Art_202.corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor g d e, KR.Act_010513.Art_202.Alt.corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor g d e))
    (fun (g, d, e) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("d={" ++ renderDecree231_2Facts d ++ "}"), ("e={" ++ renderDefaultLiquidatorFacts e ++ "}")]) false

#eval emitReport cmp_corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor

def cmp_fscAppointmentOnClaimCase : Report :=
  compareRows (α := DissolutionGroundFacts × FscAppointmentOnClaimFacts) "fscAppointmentOnClaimCase"
    (allDissolutionGroundFacts.flatMap (fun g => allFscAppointmentOnClaimFacts.map (fun f => (g, f))))
    (fun (g, f) => (KR.Act_010513.Art_202.fscAppointmentOnClaimCase g f, KR.Act_010513.Art_202.Alt.fscAppointmentOnClaimCase g f))
    (fun (g, f) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("f={" ++ renderFscAppointmentOnClaimFacts f ++ "}")]) true

#eval emitReport cmp_fscAppointmentOnClaimCase

def cmp_fscAppointmentOnInterestedPartyClaimSatisfied : Report :=
  compareRows (α := DissolutionGroundFacts × FscAppointmentOnClaimFacts) "fscAppointmentOnInterestedPartyClaimSatisfied"
    (allDissolutionGroundFacts.flatMap (fun g => allFscAppointmentOnClaimFacts.map (fun f => (g, f))))
    (fun (g, f) => (KR.Act_010513.Art_202.fscAppointmentOnInterestedPartyClaimSatisfied g f, KR.Act_010513.Art_202.Alt.fscAppointmentOnInterestedPartyClaimSatisfied g f))
    (fun (g, f) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("f={" ++ renderFscAppointmentOnClaimFacts f ++ "}")]) true

#eval emitReport cmp_fscAppointmentOnInterestedPartyClaimSatisfied

def cmp_fscExOfficioAppointmentSatisfied : Report :=
  compareRows (α := DissolutionGroundFacts × FscExOfficioAppointmentFacts) "fscExOfficioAppointmentSatisfied"
    (allDissolutionGroundFacts.flatMap (fun g => allFscExOfficioAppointmentFacts.map (fun f => (g, f))))
    (fun (g, f) => (KR.Act_010513.Art_202.fscExOfficioAppointmentSatisfied g f, KR.Act_010513.Art_202.Alt.fscExOfficioAppointmentSatisfied g f))
    (fun (g, f) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("f={" ++ renderFscExOfficioAppointmentFacts f ++ "}")]) true

#eval emitReport cmp_fscExOfficioAppointmentSatisfied

def cmp_fscDismissalPermitted : Report :=
  compareRows (α := DismissalFacts) "fscDismissalPermitted"
    (allDismissalFacts.map (fun m => m))
    (fun m => (KR.Act_010513.Art_202.fscDismissalPermitted m, KR.Act_010513.Art_202.Alt.fscDismissalPermitted m))
    (fun m => String.intercalate ", " [("m={" ++ renderDismissalFacts m ++ "}")]) true

#eval emitReport cmp_fscDismissalPermitted

def cmp_fscExOfficioNewAppointmentPermitted : Report :=
  compareRows (α := DismissalFacts) "fscExOfficioNewAppointmentPermitted"
    (allDismissalFacts.map (fun m => m))
    (fun m => (KR.Act_010513.Art_202.fscExOfficioNewAppointmentPermitted m, KR.Act_010513.Art_202.Alt.fscExOfficioNewAppointmentPermitted m))
    (fun m => String.intercalate ", " [("m={" ++ renderDismissalFacts m ++ "}")]) true

#eval emitReport cmp_fscExOfficioNewAppointmentPermitted

def cmp_fscRegistrationCommissionCase : Report :=
  compareRows (α := DissolutionGroundFacts × DismissalFacts) "fscRegistrationCommissionCase"
    (allDissolutionGroundFacts.flatMap (fun g => allDismissalFacts.map (fun m => (g, m))))
    (fun (g, m) => (KR.Act_010513.Art_202.fscRegistrationCommissionCase g m, KR.Act_010513.Art_202.Alt.fscRegistrationCommissionCase g m))
    (fun (g, m) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("m={" ++ renderDismissalFacts m ++ "}")]) true

#eval emitReport cmp_fscRegistrationCommissionCase

def cmp_fscRegistrationCommissionSatisfied : Report :=
  compareRows (α := DissolutionGroundFacts × DismissalFacts × FscRegistrationCommissionFacts) "fscRegistrationCommissionSatisfied"
    (allDissolutionGroundFacts.flatMap (fun g => allDismissalFacts.flatMap (fun m => allFscRegistrationCommissionFacts.map (fun f => (g, m, f)))))
    (fun (g, m, f) => (KR.Act_010513.Art_202.fscRegistrationCommissionSatisfied g m f, KR.Act_010513.Art_202.Alt.fscRegistrationCommissionSatisfied g m f))
    (fun (g, m, f) => String.intercalate ", " [("g={" ++ renderDissolutionGroundFacts g ++ "}"), ("m={" ++ renderDismissalFacts m ++ "}"), ("f={" ++ renderFscRegistrationCommissionFacts f ++ "}")]) true

#eval emitReport cmp_fscRegistrationCommissionSatisfied

#eval emitTotal [cmp_decree231_2Item1_2Person,
  cmp_decree231_2Item1_2Case,
  cmp_decree231_2SoleShareholderExceptionCase,
  cmp_shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne,
  cmp_soleShareholderDissolutionGround,
  cmp_dissolutionGround,
  cmp_withinThirtyDaysFromDissolutionDate,
  cmp_liquidatorDissolutionReportSatisfied,
  cmp_decree232LiquidatorRegistrationDocumentsAttached,
  cmp_withinTwoWeeks,
  cmp_liquidatorRegistrationRequired,
  cmp_liquidatorRegistrationItemsRegistered,
  cmp_liquidatorRegistrationSatisfied,
  cmp_decree232LiquidationSupervisorRegistrationDocumentsAttached,
  cmp_liquidationSupervisorRegistrationRequired,
  cmp_liquidationSupervisorRegistrationSatisfied,
  cmp_liquidationCommitteeRequired,
  cmp_liquidationCommitteeSatisfied,
  cmp_corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor,
  cmp_fscAppointmentOnClaimCase,
  cmp_fscAppointmentOnInterestedPartyClaimSatisfied,
  cmp_fscExOfficioAppointmentSatisfied,
  cmp_fscDismissalPermitted,
  cmp_fscExOfficioNewAppointmentPermitted,
  cmp_fscRegistrationCommissionCase,
  cmp_fscRegistrationCommissionSatisfied]

end KR.Act_010513.Art_202.Cmp
