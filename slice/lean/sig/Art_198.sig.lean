import LawSlice.Basic

namespace KR.Act_010513.Art_198

structure RepresentationFacts where
  isCorporateDirector : Bool
  representsInvestmentCompany : Bool
  executesInvestmentCompanyBusiness : Bool

-- nodes: KR:act:010513:20261209#198-1
def representationAndExecutionSatisfied (f : RepresentationFacts) : Bool :=
  BODY

structure BoardResolutionBusinessFacts where
  conclusionOfBusinessConsignmentContractIncludingAmendmentWithManagerTrusteeDealerBrokerAndGeneralAdministrator : Bool
  paymentOfFeesArisingFromAssetManagementOrCustodyEtc : Bool
  matterConcerningDistributionOfMoneyAndDividendOfShares : Bool
  matterImportantToInvestmentCompanyOperationSetByArticlesOfIncorporation : Bool

-- nodes: KR:act:010513:20261209#198-2 KR:act:010513:20261209#198-2-1 KR:act:010513:20261209#198-2-2 KR:act:010513:20261209#198-2-3 KR:act:010513:20261209#198-2-4
def boardResolutionRequiredBusiness (b : BoardResolutionBusinessFacts) : Bool :=
  BODY

structure BoardResolutionDutyFacts where
  isCorporateDirector : Bool
  intendsToExecuteThatBusiness : Bool
  wentThroughBoardResolution : Bool

-- nodes: KR:act:010513:20261209#198-2 KR:act:010513:20261209#198-2-1 KR:act:010513:20261209#198-2-2 KR:act:010513:20261209#198-2-3 KR:act:010513:20261209#198-2-4
def boardResolutionDutySatisfied (f : BoardResolutionDutyFacts) (b : BoardResolutionBusinessFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#198-3
def atLeastOnceEveryThreeMonths (corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod : Nat) : Bool :=
  BODY

structure PeriodicBoardReportFacts where
  isCorporateDirector : Bool
  reportedToBoardAtLeastOnceEveryThreeMonths : Bool
  reportCoversItsBusinessExecutionStatusAndAssetManagementDetails : Bool

-- nodes: KR:act:010513:20261209#198-3
def periodicBoardReportDutySatisfied (f : PeriodicBoardReportFacts) : Bool :=
  BODY

structure DutyPerformerFacts where
  isCorporateDirector : Bool
  specifiedCorporateDirectorDuties : Bool
  personToPerformThoseDutiesIsAmongItsOfficersAndEmployees : Bool
  appointedPersonFromItsOfficersAndEmployeesToPerformThoseDuties : Bool
  collectiveInvestmentBusinessEntityNotifiedInvestmentCompanyInWritingOfThatAppointment : Bool

-- nodes: KR:act:010513:20261209#198-4
def dutyPerformerAppointmentPermitted (f : DutyPerformerFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#198-4
def dutyPerformerNoticeDutySatisfied (f : DutyPerformerFacts) : Bool :=
  BODY

structure DeemedActFacts where
  personNotifiedToInvestmentCompanyUnderParagraph4 : Bool
  actDoneWithinScopeOfThoseDuties : Bool

-- nodes: KR:act:010513:20261209#198-5
def deemedCorporateDirectorAct (f : DeemedActFacts) : Bool :=
  BODY

end KR.Act_010513.Art_198
