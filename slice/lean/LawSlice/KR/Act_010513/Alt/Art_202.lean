-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_202

namespace KR.Act_010513.Art_202.Alt

open LawSlice
open KR.Act_010513.Art_202

def decree231_2Item1_2Person (d : Decree231_2Facts) : Bool :=
  (d.shareholderIsSchoolJuridicalPersonUnderPrivateSchoolsActArticle2Item2
    || d.shareholderIsPublicInterestCorporationUnderPublicInterestCorporationsActArticle2
    || d.shareholderIsInHouseWelfareFundCorporationUnderFrameworkActOnWorkerWelfareArticle52Para2
    || d.shareholderIsPersonFallingUnderDecreeArticle10Para3Item13
    || d.shareholderIsOtherPersonDesignatedInFscNotice)
  && d.shareholderInvestsInInvestmentCompanyEstablishedUnderFscNoticeStandardsOnInvestmentStructureAndManagementEntitiesEtc

def decree231_2Item1_2Case (d : Decree231_2Facts) : Bool :=
  decree231_2Item1_2Person d

-- 231_2-0: 제1호, 제1호의2, 제1호의3, 제1호의4, 제3호, 제4호 중 어느 하나

def decree231_2SoleShareholderExceptionCase (d : Decree231_2Facts) : Bool :=
  d.shareholderIsPersonFallingUnderAnyItemOfActArticle6Para6
  || decree231_2Item1_2Case d
  || d.shareholderIsInvestmentCompanyUnderItem1_2
  || d.shareholderIsInvestmentTrustEstablishedUnderDecreeArticle224_2Item1_2
  || d.oneMonthNotElapsedSinceInvestmentCompanyInitialIncorporationDate
  || d.oneMonthNotElapsedSinceDateInvestmentCompanyShareholderTotalBecameOne

-- 202-1-7: 주주(법인이사인 주주는 제외)의 총수가 1인

def shareholderTotalExcludingShareholdersThatAreCorporateDirectorsIsOne
    (shareholderTotalExcludingShareholdersThatAreCorporateDirectors : Nat) : Bool :=
  decide (shareholderTotalExcludingShareholdersThatAreCorporateDirectors = 1)

-- 202-1-7 단서: 다만, 건전한 거래질서를 해할 우려가 없는 경우로서 대통령령으로 정하는 경우는 제외

def soleShareholderDissolutionGround (g : DissolutionGroundFacts) (d : Decree231_2Facts) : Bool :=
  g.shareholderTotalExcludingShareholdersThatAreCorporateDirectorsBecameOne
  && !(g.noConcernOfHarmingSoundTradingOrder && decree231_2SoleShareholderExceptionCase d)

-- 202-1: 다음 각 호의 어느 하나

def dissolutionGround (g : DissolutionGroundFacts) (d : Decree231_2Facts) : Bool :=
  (g.durationPrescribedInArticlesOfIncorporationExpired || g.otherDissolutionGroundOccurred)
  || g.dissolutionResolvedAtShareholdersMeeting
  || g.investmentCompanyAbsorbedInMerger
  || g.investmentCompanyBankrupt
  || g.courtOrderOrJudgment
  || g.investmentCompanyRegistrationCancelled
  || soleShareholderDissolutionGround g d

-- 202-1: 해산일부터 30일 이내

def withinThirtyDaysFromDissolutionDate (daysFromDissolutionDateToReport : Nat) : Bool :=
  decide (daysFromDissolutionDateToReport ≤ 30)

-- 202-1: 청산인의 해산 보고 의무

def liquidatorDissolutionReportSatisfied (f : DissolutionReportFacts) : Bool :=
  !f.liquidatorOfDissolvedInvestmentCompany
  || (f.reportedDissolutionReasonAndDateToFsc
      && f.reportedToFscWithinThirtyDaysFromDissolutionDate
      && f.reportedLiquidationSupervisorNameAndResidentRegistrationNumberToFsc
      && (if f.liquidatorIsCorporateDirector then
            f.reportedCorporateDirectorLiquidatorTradeNameAndBusinessRegistrationNumberToFsc
          else
            f.reportedLiquidatorNameAndResidentRegistrationNumberToFsc))

-- 232-1: 청산인 등기 첨부서류

def decree232LiquidatorRegistrationDocumentsAttached (d : Decree232LiquidatorDocumentFacts) : Bool :=
  (!d.corporateDirectorBecameLiquidator || d.articlesOfIncorporationAttached)
  && (!d.personPrescribedInArticlesOfIncorporationBecameLiquidator || d.articlesOfIncorporationAttached)
  && (!d.liquidatorAppointedAtShareholdersMeeting
        || d.copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached)
  && (!d.liquidatorAppointedByFsc || d.writtenProofOfFscLiquidatorAppointmentAttached)

-- 202-2, 202-3: 2주 이내

def withinTwoWeeks (daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration : Nat) : Bool :=
  decide (daysFromDissolutionOrLiquidatorOrLiquidationSupervisorAppointmentDateToRegistration ≤ 14)

-- 202-2: 해산한 경우의 청산인 등기 의무(계기 및 기한)

def liquidatorRegistrationRequired (f : LiquidatorRegistrationFacts)
    (d : Decree232LiquidatorDocumentFacts) : Bool :=
  !f.investmentCompanyDissolved
  || (if f.liquidatorIsCorporateDirector then
        f.registeredWithinTwoWeeksFromDissolutionDate
      else
        f.registeredWithinTwoWeeksFromLiquidatorAppointmentDate)

-- 202-2-1, 202-2-2: 등기할 사항

def liquidatorRegistrationItemsRegistered (f : LiquidatorRegistrationFacts) : Bool :=
  f.registeredLiquidatorNameAndResidentRegistrationNumber
  && (!f.representativeLiquidatorAmongLiquidatorsOrJointRepresentationOfInvestmentCompanyByTwoOrMoreLiquidatorsDetermined
        || f.registeredContentOfRepresentativeLiquidatorOrJointRepresentationDetermination)

-- 202-2 + 202-2-1 + 202-2-2 + 232-1

def liquidatorRegistrationSatisfied (f : LiquidatorRegistrationFacts)
    (d : Decree232LiquidatorDocumentFacts) : Bool :=
  liquidatorRegistrationRequired f d
  && liquidatorRegistrationItemsRegistered f
  && decree232LiquidatorRegistrationDocumentsAttached d

-- 232-2: 청산감독인 등기 첨부서류

def decree232LiquidationSupervisorRegistrationDocumentsAttached
    (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  (!d.supervisoryDirectorBecameLiquidationSupervisor || d.articlesOfIncorporationAttached)
  && (!d.personPrescribedInArticlesOfIncorporationBecameLiquidationSupervisor || d.articlesOfIncorporationAttached)
  && (!d.liquidationSupervisorAppointedAtShareholdersMeeting
        || d.copyOfShareholdersMeetingMinutesAndWrittenProofOfAcceptanceOfOfficeAttached)
  && (!d.liquidationSupervisorAppointedByFsc || d.writtenProofOfFscLiquidationSupervisorAppointmentAttached)

-- 202-3: 청산감독인 등기 의무(계기 및 기한)

def liquidationSupervisorRegistrationRequired (f : LiquidationSupervisorRegistrationFacts)
    (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  !f.investmentCompanyDissolved
  || (if d.supervisoryDirectorBecameLiquidationSupervisor then
        f.registeredWithinTwoWeeksFromDissolutionDate
      else
        f.registeredWithinTwoWeeksFromLiquidationSupervisorAppointmentDate)

-- 202-3 + 232-2

def liquidationSupervisorRegistrationSatisfied (f : LiquidationSupervisorRegistrationFacts)
    (d : Decree232LiquidationSupervisorDocumentFacts) : Bool :=
  liquidationSupervisorRegistrationRequired f d
  && f.registeredLiquidationSupervisorNameAndResidentRegistrationNumber
  && decree232LiquidationSupervisorRegistrationDocumentsAttached d

-- 202-4: 해산한 경우(제1항제3호 및 제4호 제외)에는 청산인회를 둔다

def liquidationCommitteeRequired (c : LiquidationCommitteeFacts) (g : DissolutionGroundFacts) : Bool :=
  !(c.investmentCompanyDissolved
      && !g.investmentCompanyAbsorbedInMerger
      && !g.investmentCompanyBankrupt)
  || c.liquidationCommitteeComposedOfLiquidatorsAndLiquidationSupervisorsEstablished

def liquidationCommitteeSatisfied (c : LiquidationCommitteeFacts) (g : DissolutionGroundFacts) : Bool :=
  liquidationCommitteeRequired c g

-- 202-5: 제1항제1호·제2호·제7호 사유로 해산한 때, 정관·주주총회에서 달리 정한 경우 외

def corporateDirectorAndSupervisoryDirectorBecomeLiquidatorAndLiquidationSupervisor
    (g : DissolutionGroundFacts) (d : Decree231_2Facts) (e : DefaultLiquidatorFacts) : Bool :=
  (g.durationPrescribedInArticlesOfIncorporationExpired
    || g.otherDissolutionGroundOccurred
    || g.dissolutionResolvedAtShareholdersMeeting
    || soleShareholderDissolutionGround g d)
  && !e.otherwiseProvidedInArticlesOfIncorporationOrByShareholdersMeeting

-- 202-6: 다음 각 호의 어느 하나에 해당하는 경우

def fscAppointmentOnClaimCase (g : DissolutionGroundFacts) (f : FscAppointmentOnClaimFacts) : Bool :=
  g.courtOrderOrJudgment
  || f.liquidatorOrLiquidationSupervisorAbsent
  || f.liquidatingUnderCommercialActArticle193Para1

-- 202-6: 이해관계인의 청구에 의한 선임

def fscAppointmentOnInterestedPartyClaimSatisfied (g : DissolutionGroundFacts)
    (f : FscAppointmentOnClaimFacts) : Bool :=
  !fscAppointmentOnClaimCase g f
  || (f.interestedPartyClaimedAppointmentOfLiquidatorAndLiquidationSupervisor
      && f.fscAppointedLiquidatorAndLiquidationSupervisor)

-- 202-7: 제1항제6호 사유로 해산한 경우 직권 선임

def fscExOfficioAppointmentSatisfied (g : DissolutionGroundFacts)
    (f : FscExOfficioAppointmentFacts) : Bool :=
  !g.investmentCompanyRegistrationCancelled
  || f.fscAppointedLiquidatorAndLiquidationSupervisorExOfficio

-- 202-8: 현저한 부적합 또는 중대한 법령 위반 + 직권 또는 청구

def fscDismissalPermitted (m : DismissalFacts) : Bool :=
  (m.liquidatorOrLiquidationSupervisorMarkedlyUnfitInExecutingDuties
    || m.liquidatorOrLiquidationSupervisorHasSeriousViolationOfLawsInExecutingDuties)
  && (m.fscActingExOfficio || m.interestedPartyClaimedDismissal)

-- 202-8: 이 경우 직권으로 새로운 청산인·청산감독인 선임

def fscExOfficioNewAppointmentPermitted (m : DismissalFacts) : Bool :=
  fscDismissalPermitted m
  && m.fscDismissedLiquidatorOrLiquidationSupervisor
  && m.fscActingExOfficio

-- 202-9: 다음 각 호의 어느 하나에 해당하는 경우

def fscRegistrationCommissionCase (g : DissolutionGroundFacts) (m : DismissalFacts) : Bool :=
  g.investmentCompanyRegistrationCancelled
  || (m.fscDismissedLiquidatorOrLiquidationSupervisor && m.fscActingExOfficio)

-- 202-9: 등기 촉탁 의무

def fscRegistrationCommissionSatisfied (g : DissolutionGroundFacts) (m : DismissalFacts)
    (f : FscRegistrationCommissionFacts) : Bool :=
  !fscRegistrationCommissionCase g m
  || (f.writtenProofOfRegistrationCauseAttached
      && f.relevantRegistrationCommissionedToRegistryOfficeWithJurisdictionOverInvestmentCompanyLocation)

end KR.Act_010513.Art_202.Alt
