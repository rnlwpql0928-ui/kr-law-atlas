import LawSlice.Basic

namespace KR.Act_010513.Art_202

structure Decree231_2Facts where
  shareholderIsPersonFallingUnderAnyItemOfActArticle6Para6 : Bool
  shareholderIsSchoolJuridicalPersonUnderPrivateSchoolsActArticle2Item2 : Bool
  shareholderIsPublicInterestCorporationUnderPublicInterestCorporationsActArticle2 : Bool
  shareholderIsInHouseWelfareFundCorporationUnderFrameworkActOnWorkerWelfareArticle52Para2 : Bool
  shareholderIsPersonFallingUnderDecreeArticle10Para3Item13 : Bool
  shareholderIsOtherPersonDesignatedInFscNotice : Bool
  shareholderInvestsInInvestmentCompanyEstablishedUnderFscNoticeStandardsOnInvestmentStructureAndManagementEntitiesEtc : Bool
  shareholderIsInvestmentCompanyUnderItem1_2 : Bool
  shareholderIsInvestmentTrustEstablishedUnderDecreeArticle224_2Item1_2 : Bool
  oneMonthNotElapsedSinceInvestmentCompanyInitialIncorporationDate : Bool
  oneMonthNotElapsedSinceDateInvestmentCompanyShareholderTotalBecameOne : Bool

-- nodes: KR:decree:010817:20261209#231_2-0-1_2 KR:decree:010817:20261209#231_2-0-1_2-1 KR:decree:010817:20261209#231_2-0-1_2-2 KR:decree:010817:20261209#231_2-0-1_2-3 KR:decree:010817:20261209#231_2-0-1_2-4 KR:decree:010817:20261209#231_2-0-1_2-5
def decree231_2Item1_2Person (d : Decree231_2Facts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#231_2-0-1_2
def decree231_2Item1_2Case (d : Decree231_2Facts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#231_2-0 KR:decree:010817:20261209#231_2-0-1 KR:decree:010817:20261209#231_2-0-1_2 KR:decree:010817:20261209#231_2-0-1_3 KR:decree:010817:20261209#231_2-0-1_4 KR:decree:010817:20261209#231_2-0-3 KR:decree:010817:20261209#231_2-0-4
def decree231_2SoleShareholderExceptionCase (d : Decree231_2Facts) : Bool :=
  BODY

structure DissolutionGroundFacts where
  durationPrescribedInArticlesOfIncorporationExpired : Bool
  otherDissolutionGroundOccurred : Bool
  dissolutionResolvedAtShareholdersMeeting : Bool
  investmentCompanyAbsorbedInMerger : Bool
  investmentCompanyBankrupt : Bool
  courtOrderOrJudgment : Bool
  investmentCompanyRegistrationCancelled : Bool
  shareholderTotalExcludingShareholdersThatAreCorporateDirectorsBecameOne : Bool
  noConcernOfHarmingSoundTradingOrder : Bool

-- nodes: KR:act:010513:20261209#202-1-7
def shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne (shareholderTotalExcludingShareholdersThatAreCorporateDirectors : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-1-7 KR:decree:010817:20261209#231_2-0
def soleShareholderDissolutionGround (g : DissolutionGroundFacts) (d : Decree231_2Facts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-1 KR:act:010513:20261209#202-1-1 KR:act:010513:20261209#202-1-2 KR:act:010513:20261209#202-1-3 KR:act:010513:20261209#202-1-4 KR:act:010513:20261209#202-1-5 KR:act:010513:20261209#202-1-6 KR:act:010513:20261209#202-1-7
def dissolutionGround (g : DissolutionGroundFacts) (d : Decree231_2Facts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-1
def withinThirtyDaysFromDissolutionDate (daysFromDissolutionDateToReport : Nat) : Bool :=
  BODY

structure DissolutionReportFacts where
  liquidatorOfDissolvedInvestmentCompany : Bool
  liquidatorIsCorporateDirector : Bool
  reportedDissolutionReasonAndDateToFsc : Bool
  reportedLiquidatorNameAndResidentRegistrationNumberToFsc : Bool
  reportedCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumberToFsc : Bool
  reportedLiquidationSupervisorNameAndResidentRegistrationNumberToFsc : Bool
  reportedToFscWithinThirtyDaysFromDissolutionDate : Bool

-- nodes: KR:act:010513:20261209#202-1
def liquidatorDissolutionReportSatisfied (f : DissolutionReportFacts) : Bool :=
  BODY

structure Decree232LiquidatorDocumentFacts where
  corporateDirectorBecameLiquidator : Bool
  personPrescribedInArticlesOfIncorporationBecameLiquidator : Bool
  liquidatorAppointedAtShareholdersMeeting : Bool
  liquidatorAppointedByFsc : Bool
  articlesOfIncorporationAttached : Bool
  copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached : Bool
  writtenProofOfFscLiquidatorAppointmentAttached : Bool

-- nodes: KR:decree:010817:20261209#232-1 KR:decree:010817:20261209#232-1-1 KR:decree:010817:20261209#232-1-2 KR:decree:010817:20261209#232-1-3 KR:decree:010817:20261209#232-1-4
def decree232LiquidatorRegistrationDocumentsAttached (d : Decree232LiquidatorDocumentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-2 KR:act:010513:20261209#202-3
def withinTwoWeeks (daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration : Nat) : Bool :=
  BODY

structure LiquidatorRegistrationFacts where
  investmentCompanyDissolved : Bool
  liquidatorAppointed : Bool
  registeredWithinTwoWeeksFromDissolutionDate : Bool
  registeredWithinTwoWeeksFromLiquidatorAppointmentDate : Bool
  liquidatorIsCorporateDirector : Bool
  registeredLiquidatorNameAndResidentRegistrationNumber : Bool
  registeredCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumber : Bool
  representativeLiquidatorAmongLiquidatorsOrJointRepresentationOfInvestmentCompanyByTwoOrMoreLiquidatorsDetermined : Bool
  registeredContentOfRepresentativeLiquidatorOrJointRepresentationDetermination : Bool

-- nodes: KR:act:010513:20261209#202-2
def liquidatorRegistrationRequired (f : LiquidatorRegistrationFacts) (d : Decree232LiquidatorDocumentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-2-1 KR:act:010513:20261209#202-2-2
def liquidatorRegistrationItemsRegistered (f : LiquidatorRegistrationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-2 KR:act:010513:20261209#202-2-1 KR:act:010513:20261209#202-2-2 KR:decree:010817:20261209#232-1
def liquidatorRegistrationSatisfied (f : LiquidatorRegistrationFacts) (d : Decree232LiquidatorDocumentFacts) : Bool :=
  BODY

structure Decree232LiquidationSupervisorDocumentFacts where
  supervisoryDirectorBecameLiquidationSupervisor : Bool
  personPrescribedInArticlesOfIncorporationBecameLiquidationSupervisor : Bool
  liquidationSupervisorAppointedAtShareholdersMeeting : Bool
  liquidationSupervisorAppointedByFsc : Bool
  articlesOfIncorporationAttached : Bool
  copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached : Bool
  writtenProofOfFscLiquidationSupervisorAppointmentAttached : Bool

-- nodes: KR:decree:010817:20261209#232-2 KR:decree:010817:20261209#232-2-1 KR:decree:010817:20261209#232-2-2 KR:decree:010817:20261209#232-2-3 KR:decree:010817:20261209#232-2-4
def decree232LiquidationSupervisorRegistrationDocumentsAttached (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  BODY

structure LiquidationSupervisorRegistrationFacts where
  investmentCompanyDissolved : Bool
  liquidationSupervisorAppointed : Bool
  registeredWithinTwoWeeksFromDissolutionDate : Bool
  registeredWithinTwoWeeksFromLiquidationSupervisorAppointmentDate : Bool
  registeredLiquidationSupervisorNameAndResidentRegistrationNumber : Bool

-- nodes: KR:act:010513:20261209#202-3
def liquidationSupervisorRegistrationRequired (f : LiquidationSupervisorRegistrationFacts) (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-3 KR:decree:010817:20261209#232-2
def liquidationSupervisorRegistrationSatisfied (f : LiquidationSupervisorRegistrationFacts) (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  BODY

structure LiquidationCommitteeFacts where
  investmentCompanyDissolved : Bool
  liquidationCommitteeComposedOfLiquidatorsAndLiquidationSupervisorsEstablished : Bool

-- nodes: KR:act:010513:20261209#202-4
def liquidationCommitteeRequired (c : LiquidationCommitteeFacts) (g : DissolutionGroundFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-4
def liquidationCommitteeSatisfied (c : LiquidationCommitteeFacts) (g : DissolutionGroundFacts) : Bool :=
  BODY

structure DefaultLiquidatorFacts where
  otherwiseProvidedInArticlesOfIncorporationOrByShareholdersMeeting : Bool

-- nodes: KR:act:010513:20261209#202-5
def corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor (g : DissolutionGroundFacts) (d : Decree231_2Facts) (e : DefaultLiquidatorFacts) : Bool :=
  BODY

structure FscAppointmentOnClaimFacts where
  liquidatorOrLiquidationSupervisorAbsent : Bool
  liquidatingUnderCommercialActArticle193Para1 : Bool
  interestedPartyClaimedAppointmentOfLiquidatorAndLiquidationSupervisor : Bool
  fscAppointedLiquidatorAndLiquidationSupervisor : Bool

-- nodes: KR:act:010513:20261209#202-6 KR:act:010513:20261209#202-6-1 KR:act:010513:20261209#202-6-2 KR:act:010513:20261209#202-6-3
def fscAppointmentOnClaimCase (g : DissolutionGroundFacts) (f : FscAppointmentOnClaimFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-6
def fscAppointmentOnInterestedPartyClaimSatisfied (g : DissolutionGroundFacts) (f : FscAppointmentOnClaimFacts) : Bool :=
  BODY

structure FscExOfficioAppointmentFacts where
  fscAppointedLiquidatorAndLiquidationSupervisorExOfficio : Bool

-- nodes: KR:act:010513:20261209#202-7
def fscExOfficioAppointmentSatisfied (g : DissolutionGroundFacts) (f : FscExOfficioAppointmentFacts) : Bool :=
  BODY

structure DismissalFacts where
  liquidatorOrLiquidationSupervisorMarkedlyUnfitInExecutingDuties : Bool
  liquidatorOrLiquidationSupervisorHasSeriousViolationOfLawsInExecutingDuties : Bool
  fscActingExOfficio : Bool
  interestedPartyClaimedDismissal : Bool
  fscDismissedLiquidatorOrLiquidationSupervisor : Bool

-- nodes: KR:act:010513:20261209#202-8
def fscDismissalPermitted (m : DismissalFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-8
def fscExOfficioNewAppointmentPermitted (m : DismissalFacts) : Bool :=
  BODY

structure FscRegistrationCommissionFacts where
  writtenProofOfRegistrationCauseAttached : Bool
  relevantRegistrationCommissionedToRegistryOfficeWithJurisdictionOverInvestmentCompanyLocation : Bool

-- nodes: KR:act:010513:20261209#202-9 KR:act:010513:20261209#202-9-1 KR:act:010513:20261209#202-9-2
def fscRegistrationCommissionCase (g : DissolutionGroundFacts) (m : DismissalFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#202-9
def fscRegistrationCommissionSatisfied (g : DissolutionGroundFacts) (m : DismissalFacts) (f : FscRegistrationCommissionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_202
