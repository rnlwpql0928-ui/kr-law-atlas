-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_199

namespace KR.Act_010513.Art_199.Alt

open LawSlice
open KR.Act_010513.Art_199

def supervisionDutySatisfied (f : SupervisionFacts) : Bool :=
  !f.isSupervisoryDirector || f.supervisesCorporateDirectorBusinessExecution

def businessReportRequestTarget (t : BusinessReportRequestTargetFacts) : Bool :=
  t.targetIsCorporateDirector
  || t.targetIsTrusteeKeepingAndManagingThatInvestmentCompanyProperty
  || t.targetIsInvestmentDealerSellingThatInvestmentCompanyShares
  || t.targetIsInvestmentBrokerSellingThatInvestmentCompanyShares
  || t.targetIsGeneralAdministratorConsignedArt184Para6BusinessByThatInvestmentCompany

def businessReportRequestPermitted (f : BusinessReportRequestFacts) (t : BusinessReportRequestTargetFacts) : Bool :=
  f.isSupervisoryDirector
  && f.necessaryToAscertainInvestmentCompanyBusinessAndPropertyStatus
  && f.requestsReportOnBusinessAndPropertyStatusRelatedToThatInvestmentCompany
  && businessReportRequestTarget t

def auditReportRequestPermitted (f : AuditReportRequestFacts) : Bool :=
  f.isSupervisoryDirector
  && f.deemedNecessaryInPerformingItsDuties
  && f.targetIsAccountingAuditorUnderArt240Para3
  && f.requestsReportOnAccountingAudit

def requestResponseDutySatisfied (f : RequestResponseFacts) : Bool :=
  !f.receivedSupervisoryDirectorRequestUnderParagraph1Or2
  || f.specialReasonExists
  || f.compliedWithThatRequest

def decreePrescribedPerson (d : DecreePrescribedPersonFacts) : Bool :=
  d.officerOrEmployeeOfGeneralAdministratorOfThatInvestmentCompany
  || d.officerOrEmployeeOfFundRatingCompanyRatingThatInvestmentCompany
  || d.officerOrEmployeeOfBondPricingCompanyValuingPriceOfThatInvestmentCompanyProperty
  || d.employeeOfDealerOrBrokerSellingThatInvestmentCompanyShares
  || d.accountingAuditorOfThatInvestmentCompanyMeaningCpaBelongingToAuditorIfAuditorIsCorporation

def promoterGround (f : DisqualificationFacts) : Bool :=
  f.promoterOfThatInvestmentCompany
  && f.firstSupervisoryDirectorAppointmentUnderArt194Para8

def interlockingDirectorGround (f : DisqualificationFacts) : Bool :=
  f.thatInvestmentCompanyDirectorIsDirectorOfOtherCorporation
  && f.fullTimeOfficerOrEmployeeOfThatOtherCorporation

def supervisoryDirectorDisqualificationGround (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  f.notCompliantWithGovernanceOfFinancialCompaniesActArt5
  || promoterGround f
  || f.majorShareholderOfInvestmentCompany
  || f.specialRelatedPersonOfThatInvestmentCompanysMajorShareholder
  || f.specialRelatedPersonOfCorporateDirector
  || f.continuouslyReceivingRemunerationFromCorporateDirector
  || f.specialRelatedPersonOfDealerOrBrokerSellingThatInvestmentCompanyShares
  || interlockingDirectorGround f
  || decreePrescribedPerson d

def supervisoryDirectorAppointmentEligible (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  !supervisoryDirectorDisqualificationGround f d

def supervisoryDirectorOfficeLost (o : OfficeLossFacts) (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  o.becameSupervisoryDirectorBeforeComingUnderThoseItems
  && supervisoryDirectorDisqualificationGround f d

def appliedProvisionSatisfied (f : AppliedProvisionFacts) : Bool :=
  !f.isSupervisoryDirector || f.compliesWithArt54AsAppliedToSupervisoryDirector

end KR.Act_010513.Art_199.Alt
