/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=202 block_sha256=96a4cd119331022b4657cc0a6f720272740850fb064209a6692387efc9a9814f
@source law_id=010817 mst=292487 ef_yd=20261209 article=231_2 block_sha256=4f7f75ffca8e9fe753ba734545e14c3fb092d31b0c05c3d7d291261cb94ee538
@source law_id=010817 mst=292487 ef_yd=20261209 article=232 block_sha256=22b162ac75b4eefb4454db56216853fab77eb0245b126cc21a1fa8f3b83ffd79
법 제202조: 해산 사유, 보고ㆍ등기, 청산인ㆍ청산감독인 선임ㆍ해임. 그 위임을 받은 시행령 제231조의2ㆍ제232조.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_202

-- nodes: KR:decree:010817:20261209#231_2-0 KR:decree:010817:20261209#231_2-0-1 KR:decree:010817:20261209#231_2-0-1_2 KR:decree:010817:20261209#231_2-0-1_3 KR:decree:010817:20261209#231_2-0-1_4 KR:decree:010817:20261209#231_2-0-3 KR:decree:010817:20261209#231_2-0-4 KR:decree:010817:20261209#231_2-0-1_2-1 KR:decree:010817:20261209#231_2-0-1_2-2 KR:decree:010817:20261209#231_2-0-1_2-3 KR:decree:010817:20261209#231_2-0-1_2-4 KR:decree:010817:20261209#231_2-0-1_2-5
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
  d.shareholderIsSchoolJuridicalPersonUnderPrivateSchoolsActArticle2Item2 ||
  d.shareholderIsPublicInterestCorporationUnderPublicInterestCorporationsActArticle2 ||
  d.shareholderIsInHouseWelfareFundCorporationUnderFrameworkActOnWorkerWelfareArticle52Para2 ||
  d.shareholderIsPersonFallingUnderDecreeArticle10Para3Item13 ||
  d.shareholderIsOtherPersonDesignatedInFscNotice

example : decree231_2Item1_2Person ⟨false, true, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : decree231_2Item1_2Person ⟨false, false, false, false, false, true, false, false, false, false, false⟩ = true := by decide
example : decree231_2Item1_2Person ⟨true, false, false, false, false, false, true, true, true, true, true⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#231_2-0-1_2
def decree231_2Item1_2Case (d : Decree231_2Facts) : Bool :=
  decree231_2Item1_2Person d && d.shareholderInvestsInInvestmentCompanyEstablishedUnderFscNoticeStandardsOnInvestmentStructureAndManagementEntitiesEtc

example : decree231_2Item1_2Case ⟨false, true, false, false, false, false, true, false, false, false, false⟩ = true := by decide
example : decree231_2Item1_2Case ⟨false, true, false, false, false, false, false, false, false, false, false⟩ = false := by decide
example : decree231_2Item1_2Case ⟨false, false, false, false, false, false, true, false, false, false, false⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#231_2-0 KR:decree:010817:20261209#231_2-0-1 KR:decree:010817:20261209#231_2-0-1_2 KR:decree:010817:20261209#231_2-0-1_3 KR:decree:010817:20261209#231_2-0-1_4 KR:decree:010817:20261209#231_2-0-3 KR:decree:010817:20261209#231_2-0-4
def decree231_2SoleShareholderExceptionCase (d : Decree231_2Facts) : Bool :=
  d.shareholderIsPersonFallingUnderAnyItemOfActArticle6Para6 ||
  decree231_2Item1_2Case d ||
  d.shareholderIsInvestmentCompanyUnderItem1_2 ||
  d.shareholderIsInvestmentTrustEstablishedUnderDecreeArticle224_2Item1_2 ||
  d.oneMonthNotElapsedSinceInvestmentCompanyInitialIncorporationDate ||
  d.oneMonthNotElapsedSinceDateInvestmentCompanyShareholderTotalBecameOne

example : decree231_2SoleShareholderExceptionCase ⟨true, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : decree231_2SoleShareholderExceptionCase ⟨false, false, false, false, false, false, false, false, false, false, true⟩ = true := by decide
example : decree231_2SoleShareholderExceptionCase ⟨false, true, false, false, false, false, true, false, false, false, false⟩ = true := by decide
example : decree231_2SoleShareholderExceptionCase ⟨false, true, false, false, false, false, false, false, false, false, false⟩ = false := by decide
example : decree231_2SoleShareholderExceptionCase ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-1 KR:act:010513:20261209#202-1-1 KR:act:010513:20261209#202-1-2 KR:act:010513:20261209#202-1-3 KR:act:010513:20261209#202-1-4 KR:act:010513:20261209#202-1-5 KR:act:010513:20261209#202-1-6 KR:act:010513:20261209#202-1-7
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
  decide (shareholderTotalExcludingShareholdersThatAreCorporateDirectors = 1)

example : shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne 1 = true := by decide
example : shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne 2 = false := by decide
example : shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne 0 = false := by decide

-- nodes: KR:act:010513:20261209#202-1-7 KR:decree:010817:20261209#231_2-0
def soleShareholderDissolutionGround (g : DissolutionGroundFacts) (d : Decree231_2Facts) : Bool :=
  g.shareholderTotalExcludingShareholdersThatAreCorporateDirectorsBecameOne &&
  !(g.noConcernOfHarmingSoundTradingOrder && decree231_2SoleShareholderExceptionCase d)

example : soleShareholderDissolutionGround ⟨false, false, false, false, false, false, false, true, false⟩ ⟨true, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : soleShareholderDissolutionGround ⟨false, false, false, false, false, false, false, true, true⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : soleShareholderDissolutionGround ⟨false, false, false, false, false, false, false, true, true⟩ ⟨true, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide
example : soleShareholderDissolutionGround ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-1 KR:act:010513:20261209#202-1-1 KR:act:010513:20261209#202-1-2 KR:act:010513:20261209#202-1-3 KR:act:010513:20261209#202-1-4 KR:act:010513:20261209#202-1-5 KR:act:010513:20261209#202-1-6 KR:act:010513:20261209#202-1-7
def dissolutionGround (g : DissolutionGroundFacts) (d : Decree231_2Facts) : Bool :=
  g.durationPrescribedInArticlesOfIncorporationExpired ||
  g.otherDissolutionGroundOccurred ||
  g.dissolutionResolvedAtShareholdersMeeting ||
  g.investmentCompanyAbsorbedInMerger ||
  g.investmentCompanyBankrupt ||
  g.courtOrderOrJudgment ||
  g.investmentCompanyRegistrationCancelled ||
  soleShareholderDissolutionGround g d

example : dissolutionGround ⟨false, false, false, false, true, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : dissolutionGround ⟨false, false, false, false, false, false, false, true, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide
example : dissolutionGround ⟨false, false, false, false, false, false, false, true, true⟩ ⟨true, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide
example : dissolutionGround ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-1
def withinThirtyDaysFromDissolutionDate (daysFromDissolutionDateToReport : Nat) : Bool :=
  decide (daysFromDissolutionDateToReport ≤ 30)

example : withinThirtyDaysFromDissolutionDate 30 = true := by decide
example : withinThirtyDaysFromDissolutionDate 31 = false := by decide

-- nodes: KR:act:010513:20261209#202-1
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
  !f.liquidatorOfDissolvedInvestmentCompany ||
  (f.reportedDissolutionReasonAndDateToFsc &&
   (if f.liquidatorIsCorporateDirector then
      f.reportedCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumberToFsc
    else
      f.reportedLiquidatorNameAndResidentRegistrationNumberToFsc) &&
   f.reportedLiquidationSupervisorNameAndResidentRegistrationNumberToFsc &&
   f.reportedToFscWithinThirtyDaysFromDissolutionDate)

example : liquidatorDissolutionReportSatisfied ⟨true, false, true, true, false, true, true⟩ = true := by decide
example : liquidatorDissolutionReportSatisfied ⟨true, true, true, false, true, true, true⟩ = true := by decide
example : liquidatorDissolutionReportSatisfied ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : liquidatorDissolutionReportSatisfied ⟨true, false, true, true, false, true, false⟩ = false := by decide
example : liquidatorDissolutionReportSatisfied ⟨true, true, true, true, false, true, true⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#232-1 KR:decree:010817:20261209#232-1-1 KR:decree:010817:20261209#232-1-2 KR:decree:010817:20261209#232-1-3 KR:decree:010817:20261209#232-1-4 KR:act:010513:20261209#202-2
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
  (!d.corporateDirectorBecameLiquidator || d.articlesOfIncorporationAttached) &&
  (!d.personPrescribedInArticlesOfIncorporationBecameLiquidator || d.articlesOfIncorporationAttached) &&
  (!d.liquidatorAppointedAtShareholdersMeeting || d.copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached) &&
  (!d.liquidatorAppointedByFsc || d.writtenProofOfFscLiquidatorAppointmentAttached)

example : decree232LiquidatorRegistrationDocumentsAttached ⟨true, false, false, false, true, false, false⟩ = true := by decide
example : decree232LiquidatorRegistrationDocumentsAttached ⟨false, false, true, false, false, true, false⟩ = true := by decide
example : decree232LiquidatorRegistrationDocumentsAttached ⟨true, false, false, false, false, false, false⟩ = false := by decide
example : decree232LiquidatorRegistrationDocumentsAttached ⟨false, false, false, true, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-2 KR:act:010513:20261209#202-3
def withinTwoWeeks (daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration : Nat) : Bool :=
  decide (daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration ≤ 2 * 7)

example : withinTwoWeeks 14 = true := by decide
example : withinTwoWeeks 15 = false := by decide

-- nodes: KR:act:010513:20261209#202-2 KR:act:010513:20261209#202-2-1 KR:act:010513:20261209#202-2-2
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
  f.investmentCompanyDissolved && (d.corporateDirectorBecameLiquidator || f.liquidatorAppointed)

example : liquidatorRegistrationRequired ⟨true, false, true, false, true, false, true, false, false⟩ ⟨true, false, false, false, true, false, false⟩ = true := by decide
example : liquidatorRegistrationRequired ⟨true, true, false, true, false, true, false, false, false⟩ ⟨false, false, true, false, false, true, false⟩ = true := by decide
example : liquidatorRegistrationRequired ⟨false, false, false, false, false, false, false, false, false⟩ ⟨true, false, false, false, true, false, false⟩ = false := by decide
example : liquidatorRegistrationRequired ⟨true, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-2-1 KR:act:010513:20261209#202-2-2
def liquidatorRegistrationItemsRegistered (f : LiquidatorRegistrationFacts) : Bool :=
  (if f.liquidatorIsCorporateDirector then
     f.registeredCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumber
   else
     f.registeredLiquidatorNameAndResidentRegistrationNumber) &&
  (!f.representativeLiquidatorAmongLiquidatorsOrJointRepresentationOfInvestmentCompanyByTwoOrMoreLiquidatorsDetermined ||
   f.registeredContentOfRepresentativeLiquidatorOrJointRepresentationDetermination)

example : liquidatorRegistrationItemsRegistered ⟨true, false, true, false, true, false, true, false, false⟩ = true := by decide
example : liquidatorRegistrationItemsRegistered ⟨true, true, false, true, false, true, false, true, true⟩ = true := by decide
example : liquidatorRegistrationItemsRegistered ⟨true, false, true, false, true, true, false, false, false⟩ = false := by decide
example : liquidatorRegistrationItemsRegistered ⟨true, true, false, true, false, true, false, true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-2 KR:act:010513:20261209#202-2-1 KR:act:010513:20261209#202-2-2 KR:decree:010817:20261209#232-1
def liquidatorRegistrationSatisfied (f : LiquidatorRegistrationFacts) (d : Decree232LiquidatorDocumentFacts) : Bool :=
  !(liquidatorRegistrationRequired f d) ||
  ((!d.corporateDirectorBecameLiquidator || f.registeredWithinTwoWeeksFromDissolutionDate) &&
   (!f.liquidatorAppointed || f.registeredWithinTwoWeeksFromLiquidatorAppointmentDate) &&
   decree232LiquidatorRegistrationDocumentsAttached d &&
   liquidatorRegistrationItemsRegistered f)

example : liquidatorRegistrationSatisfied ⟨true, false, true, false, true, false, true, false, false⟩ ⟨true, false, false, false, true, false, false⟩ = true := by decide
example : liquidatorRegistrationSatisfied ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : liquidatorRegistrationSatisfied ⟨true, false, true, false, true, false, true, false, false⟩ ⟨true, false, false, false, false, false, false⟩ = false := by decide
example : liquidatorRegistrationSatisfied ⟨true, false, false, false, true, false, true, false, false⟩ ⟨true, false, false, false, true, false, false⟩ = false := by decide

-- nodes: KR:decree:010817:20261209#232-2 KR:decree:010817:20261209#232-2-1 KR:decree:010817:20261209#232-2-2 KR:decree:010817:20261209#232-2-3 KR:decree:010817:20261209#232-2-4 KR:act:010513:20261209#202-3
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
  (!d.supervisoryDirectorBecameLiquidationSupervisor || d.articlesOfIncorporationAttached) &&
  (!d.personPrescribedInArticlesOfIncorporationBecameLiquidationSupervisor || d.articlesOfIncorporationAttached) &&
  (!d.liquidationSupervisorAppointedAtShareholdersMeeting || d.copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached) &&
  (!d.liquidationSupervisorAppointedByFsc || d.writtenProofOfFscLiquidationSupervisorAppointmentAttached)

example : decree232LiquidationSupervisorRegistrationDocumentsAttached ⟨false, false, true, false, false, true, false⟩ = true := by decide
example : decree232LiquidationSupervisorRegistrationDocumentsAttached ⟨false, true, false, false, true, false, false⟩ = true := by decide
example : decree232LiquidationSupervisorRegistrationDocumentsAttached ⟨false, false, true, false, false, false, false⟩ = false := by decide
example : decree232LiquidationSupervisorRegistrationDocumentsAttached ⟨false, false, false, true, true, true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-3
structure LiquidationSupervisorRegistrationFacts where
  investmentCompanyDissolved : Bool
  liquidationSupervisorAppointed : Bool
  registeredWithinTwoWeeksFromDissolutionDate : Bool
  registeredWithinTwoWeeksFromLiquidationSupervisorAppointmentDate : Bool
  registeredLiquidationSupervisorNameAndResidentRegistrationNumber : Bool

-- nodes: KR:act:010513:20261209#202-3
def liquidationSupervisorRegistrationRequired (f : LiquidationSupervisorRegistrationFacts) (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  f.investmentCompanyDissolved && (d.supervisoryDirectorBecameLiquidationSupervisor || f.liquidationSupervisorAppointed)

example : liquidationSupervisorRegistrationRequired ⟨true, true, false, true, true⟩ ⟨false, false, true, false, false, true, false⟩ = true := by decide
example : liquidationSupervisorRegistrationRequired ⟨false, true, false, true, true⟩ ⟨false, false, true, false, false, true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-3 KR:decree:010817:20261209#232-2
def liquidationSupervisorRegistrationSatisfied (f : LiquidationSupervisorRegistrationFacts) (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  !(liquidationSupervisorRegistrationRequired f d) ||
  ((!d.supervisoryDirectorBecameLiquidationSupervisor || f.registeredWithinTwoWeeksFromDissolutionDate) &&
   (!f.liquidationSupervisorAppointed || f.registeredWithinTwoWeeksFromLiquidationSupervisorAppointmentDate) &&
   decree232LiquidationSupervisorRegistrationDocumentsAttached d &&
   f.registeredLiquidationSupervisorNameAndResidentRegistrationNumber)

example : liquidationSupervisorRegistrationSatisfied ⟨true, true, false, true, true⟩ ⟨false, false, true, false, false, true, false⟩ = true := by decide
example : liquidationSupervisorRegistrationSatisfied ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false⟩ = true := by decide
example : liquidationSupervisorRegistrationSatisfied ⟨true, true, false, false, true⟩ ⟨false, false, true, false, false, true, false⟩ = false := by decide
example : liquidationSupervisorRegistrationSatisfied ⟨true, true, false, true, false⟩ ⟨false, false, true, false, false, true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-4
structure LiquidationCommitteeFacts where
  investmentCompanyDissolved : Bool
  liquidationCommitteeComposedOfLiquidatorsAndLiquidationSupervisorsEstablished : Bool

-- nodes: KR:act:010513:20261209#202-4
def liquidationCommitteeRequired (c : LiquidationCommitteeFacts) (g : DissolutionGroundFacts) : Bool :=
  c.investmentCompanyDissolved && !(g.investmentCompanyAbsorbedInMerger || g.investmentCompanyBankrupt)

example : liquidationCommitteeRequired ⟨true, false⟩ ⟨false, false, true, false, false, false, false, false, false⟩ = true := by decide
example : liquidationCommitteeRequired ⟨true, false⟩ ⟨false, false, false, false, true, false, false, false, false⟩ = false := by decide
example : liquidationCommitteeRequired ⟨true, false⟩ ⟨false, false, false, true, false, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-4
def liquidationCommitteeSatisfied (c : LiquidationCommitteeFacts) (g : DissolutionGroundFacts) : Bool :=
  !(liquidationCommitteeRequired c g) ||
  c.liquidationCommitteeComposedOfLiquidatorsAndLiquidationSupervisorsEstablished

example : liquidationCommitteeSatisfied ⟨true, true⟩ ⟨false, false, true, false, false, false, false, false, false⟩ = true := by decide
example : liquidationCommitteeSatisfied ⟨true, false⟩ ⟨false, false, false, false, true, false, false, false, false⟩ = true := by decide
example : liquidationCommitteeSatisfied ⟨true, false⟩ ⟨false, false, true, false, false, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-5
structure DefaultLiquidatorFacts where
  otherwiseProvidedInArticlesOfIncorporationOrByShareholdersMeeting : Bool

-- nodes: KR:act:010513:20261209#202-5
def corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor (g : DissolutionGroundFacts) (d : Decree231_2Facts) (e : DefaultLiquidatorFacts) : Bool :=
  (g.durationPrescribedInArticlesOfIncorporationExpired ||
   g.otherDissolutionGroundOccurred ||
   g.dissolutionResolvedAtShareholdersMeeting ||
   soleShareholderDissolutionGround g d) &&
  !e.otherwiseProvidedInArticlesOfIncorporationOrByShareholdersMeeting

example : corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor ⟨false, false, true, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false⟩ = true := by decide
example : corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor ⟨false, false, false, false, false, false, false, true, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false⟩ = true := by decide
example : corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor ⟨false, false, true, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨true⟩ = false := by decide
example : corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor ⟨false, false, false, false, true, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false⟩ ⟨false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-6 KR:act:010513:20261209#202-6-2 KR:act:010513:20261209#202-6-3
structure FscAppointmentOnClaimFacts where
  liquidatorOrLiquidationSupervisorAbsent : Bool
  liquidatingUnderCommercialActArticle193Para1 : Bool
  interestedPartyClaimedAppointmentOfLiquidatorAndLiquidationSupervisor : Bool
  fscAppointedLiquidatorAndLiquidationSupervisor : Bool

-- nodes: KR:act:010513:20261209#202-6 KR:act:010513:20261209#202-6-1 KR:act:010513:20261209#202-6-2 KR:act:010513:20261209#202-6-3
def fscAppointmentOnClaimCase (g : DissolutionGroundFacts) (f : FscAppointmentOnClaimFacts) : Bool :=
  g.courtOrderOrJudgment ||
  f.liquidatorOrLiquidationSupervisorAbsent ||
  f.liquidatingUnderCommercialActArticle193Para1

example : fscAppointmentOnClaimCase ⟨false, false, false, false, false, true, false, false, false⟩ ⟨false, false, false, false⟩ = true := by decide
example : fscAppointmentOnClaimCase ⟨false, false, false, false, false, false, false, false, false⟩ ⟨true, false, false, false⟩ = true := by decide
example : fscAppointmentOnClaimCase ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, true, true⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-6
def fscAppointmentOnInterestedPartyClaimSatisfied (g : DissolutionGroundFacts) (f : FscAppointmentOnClaimFacts) : Bool :=
  !(fscAppointmentOnClaimCase g f && f.interestedPartyClaimedAppointmentOfLiquidatorAndLiquidationSupervisor) ||
  f.fscAppointedLiquidatorAndLiquidationSupervisor

example : fscAppointmentOnInterestedPartyClaimSatisfied ⟨false, false, false, false, false, true, false, false, false⟩ ⟨false, false, true, true⟩ = true := by decide
example : fscAppointmentOnInterestedPartyClaimSatisfied ⟨false, false, false, false, false, true, false, false, false⟩ ⟨false, false, false, false⟩ = true := by decide
example : fscAppointmentOnInterestedPartyClaimSatisfied ⟨false, false, false, false, false, true, false, false, false⟩ ⟨false, false, true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-7
structure FscExOfficioAppointmentFacts where
  fscAppointedLiquidatorAndLiquidationSupervisorExOfficio : Bool

-- nodes: KR:act:010513:20261209#202-7
def fscExOfficioAppointmentSatisfied (g : DissolutionGroundFacts) (f : FscExOfficioAppointmentFacts) : Bool :=
  !g.investmentCompanyRegistrationCancelled || f.fscAppointedLiquidatorAndLiquidationSupervisorExOfficio

example : fscExOfficioAppointmentSatisfied ⟨false, false, false, false, false, false, true, false, false⟩ ⟨true⟩ = true := by decide
example : fscExOfficioAppointmentSatisfied ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false⟩ = true := by decide
example : fscExOfficioAppointmentSatisfied ⟨false, false, false, false, false, false, true, false, false⟩ ⟨false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-8 KR:act:010513:20261209#202-9-2
structure DismissalFacts where
  liquidatorOrLiquidationSupervisorMarkedlyUnfitInExecutingDuties : Bool
  liquidatorOrLiquidationSupervisorHasSeriousViolationOfLawsInExecutingDuties : Bool
  fscActingExOfficio : Bool
  interestedPartyClaimedDismissal : Bool
  fscDismissedLiquidatorOrLiquidationSupervisor : Bool

-- nodes: KR:act:010513:20261209#202-8
def fscDismissalPermitted (m : DismissalFacts) : Bool :=
  (m.liquidatorOrLiquidationSupervisorMarkedlyUnfitInExecutingDuties ||
   m.liquidatorOrLiquidationSupervisorHasSeriousViolationOfLawsInExecutingDuties) &&
  (m.fscActingExOfficio || m.interestedPartyClaimedDismissal)

example : fscDismissalPermitted ⟨true, false, true, false, false⟩ = true := by decide
example : fscDismissalPermitted ⟨false, true, false, true, false⟩ = true := by decide
example : fscDismissalPermitted ⟨false, false, true, true, false⟩ = false := by decide
example : fscDismissalPermitted ⟨true, false, false, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-8
def fscExOfficioNewAppointmentPermitted (m : DismissalFacts) : Bool :=
  fscDismissalPermitted m && m.fscDismissedLiquidatorOrLiquidationSupervisor

example : fscExOfficioNewAppointmentPermitted ⟨true, false, true, false, true⟩ = true := by decide
example : fscExOfficioNewAppointmentPermitted ⟨true, false, true, false, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-9
structure FscRegistrationCommissionFacts where
  writtenProofOfRegistrationCauseAttached : Bool
  relevantRegistrationCommissionedToRegistryOfficeWithJurisdictionOverInvestmentCompanyLocation : Bool

-- nodes: KR:act:010513:20261209#202-9 KR:act:010513:20261209#202-9-1 KR:act:010513:20261209#202-9-2
def fscRegistrationCommissionCase (g : DissolutionGroundFacts) (m : DismissalFacts) : Bool :=
  g.investmentCompanyRegistrationCancelled ||
  (m.fscActingExOfficio && m.fscDismissedLiquidatorOrLiquidationSupervisor)

example : fscRegistrationCommissionCase ⟨false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : fscRegistrationCommissionCase ⟨false, false, false, false, false, false, false, false, false⟩ ⟨true, false, true, false, true⟩ = true := by decide
example : fscRegistrationCommissionCase ⟨false, false, false, false, false, false, false, false, false⟩ ⟨true, false, false, true, true⟩ = false := by decide

-- nodes: KR:act:010513:20261209#202-9
def fscRegistrationCommissionSatisfied (g : DissolutionGroundFacts) (m : DismissalFacts) (f : FscRegistrationCommissionFacts) : Bool :=
  !(fscRegistrationCommissionCase g m) ||
  (f.writtenProofOfRegistrationCauseAttached &&
   f.relevantRegistrationCommissionedToRegistryOfficeWithJurisdictionOverInvestmentCompanyLocation)

example : fscRegistrationCommissionSatisfied ⟨false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false, false, false⟩ ⟨true, true⟩ = true := by decide
example : fscRegistrationCommissionSatisfied ⟨false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false⟩ = true := by decide
example : fscRegistrationCommissionSatisfied ⟨false, false, false, false, false, false, true, false, false⟩ ⟨false, false, false, false, false⟩ ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_202
