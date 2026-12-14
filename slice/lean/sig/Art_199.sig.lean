import LawSlice.Basic

namespace KR.Act_010513.Art_199

structure SupervisionFacts where
  isSupervisoryDirector : Bool
  supervisesCorporateDirectorBusinessExecution : Bool

-- nodes: KR:act:010513:20261209#199-1
def supervisionDutySatisfied (f : SupervisionFacts) : Bool :=
  BODY

structure BusinessReportRequestTargetFacts where
  targetIsCorporateDirector : Bool
  targetIsTrusteeKeepingAndManagingThatInvestmentCompanyProperty : Bool
  targetIsInvestmentDealerSellingThatInvestmentCompanyShares : Bool
  targetIsInvestmentBrokerSellingThatInvestmentCompanyShares : Bool
  targetIsGeneralAdministratorConsignedArt184Para6BusinessByThatInvestmentCompany : Bool

-- nodes: KR:act:010513:20261209#199-1
def businessReportRequestTarget (t : BusinessReportRequestTargetFacts) : Bool :=
  BODY

structure BusinessReportRequestFacts where
  isSupervisoryDirector : Bool
  necessaryToAscertainInvestmentCompanyBusinessAndPropertyStatus : Bool
  requestsReportOnBusinessAndPropertyStatusRelatedToThatInvestmentCompany : Bool

-- nodes: KR:act:010513:20261209#199-1
def businessReportRequestPermitted (f : BusinessReportRequestFacts) (t : BusinessReportRequestTargetFacts) : Bool :=
  BODY

structure AuditReportRequestFacts where
  isSupervisoryDirector : Bool
  deemedNecessaryInPerformingItsDuties : Bool
  targetIsAccountingAuditorUnderArt240Para3 : Bool
  requestsReportOnAccountingAudit : Bool

-- nodes: KR:act:010513:20261209#199-2
def auditReportRequestPermitted (f : AuditReportRequestFacts) : Bool :=
  BODY

structure RequestResponseFacts where
  receivedSupervisoryDirectorRequestUnderParagraph1Or2 : Bool
  specialReasonExists : Bool
  compliedWithThatRequest : Bool

-- nodes: KR:act:010513:20261209#199-3
def requestResponseDutySatisfied (f : RequestResponseFacts) : Bool :=
  BODY

structure DecreePrescribedPersonFacts where
  officerOrEmployeeOfGeneralAdministratorOfThatInvestmentCompany : Bool
  officerOrEmployeeOfFundRatingCompanyRatingThatInvestmentCompany : Bool
  officerOrEmployeeOfBondPricingCompanyValuingPriceOfThatInvestmentCompanyProperty : Bool
  employeeOfDealerOrBrokerSellingThatInvestmentCompanyShares : Bool
  accountingAuditorOfThatInvestmentCompanyMeaningCpaBelongingToAuditorIfAuditorIsCorporation : Bool

-- nodes: KR:decree:010817:20261209#231-0 KR:decree:010817:20261209#231-0-1 KR:decree:010817:20261209#231-0-2 KR:decree:010817:20261209#231-0-3 KR:decree:010817:20261209#231-0-4 KR:decree:010817:20261209#231-0-5
def decreePrescribedPerson (d : DecreePrescribedPersonFacts) : Bool :=
  BODY

structure DisqualificationFacts where
  notCompliantWithGovernanceOfFinancialCompaniesActArt5 : Bool
  promoterOfThatInvestmentCompany : Bool
  firstSupervisoryDirectorAppointmentUnderArt194Para8 : Bool
  majorShareholderOfInvestmentCompany : Bool
  specialRelatedPersonOfThatInvestmentCompanysMajorShareholder : Bool
  specialRelatedPersonOfCorporateDirector : Bool
  continuouslyReceivingRemunerationFromCorporateDirector : Bool
  specialRelatedPersonOfDealerOrBrokerSellingThatInvestmentCompanyShares : Bool
  thatInvestmentCompanyDirectorIsDirectorOfOtherCorporation : Bool
  fullTimeOfficerOrEmployeeOfThatOtherCorporation : Bool

-- nodes: KR:act:010513:20261209#199-4-2
def promoterGround (f : DisqualificationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#199-4-6
def interlockingDirectorGround (f : DisqualificationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#199-4 KR:act:010513:20261209#199-4-1 KR:act:010513:20261209#199-4-2 KR:act:010513:20261209#199-4-3 KR:act:010513:20261209#199-4-4 KR:act:010513:20261209#199-4-5 KR:act:010513:20261209#199-4-6 KR:act:010513:20261209#199-4-7 KR:decree:010817:20261209#231-0
def supervisoryDirectorDisqualificationGround (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#199-4
def supervisoryDirectorAppointmentEligible (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  BODY

structure OfficeLossFacts where
  becameSupervisoryDirectorBeforeComingUnderThoseItems : Bool

-- nodes: KR:act:010513:20261209#199-4
def supervisoryDirectorOfficeLost (o : OfficeLossFacts) (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  BODY

structure AppliedProvisionFacts where
  isSupervisoryDirector : Bool
  compliesWithArt54AsAppliedToSupervisoryDirector : Bool

-- nodes: KR:act:010513:20261209#199-5
def appliedProvisionSatisfied (f : AppliedProvisionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_199
