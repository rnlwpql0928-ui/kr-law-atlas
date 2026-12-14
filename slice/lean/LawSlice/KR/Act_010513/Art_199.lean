/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=199 block_sha256=483bfdf4ec5798f8217b922f35b17ee1a408446c7bd076cfefc516c4dd0d615d
@source law_id=010817 mst=292487 ef_yd=20261209 article=231 block_sha256=016d04ebb9219a1b99f5302f1b114c120788bc4d78401a115573bad08e8b6905
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_199

structure SupervisionFacts where
  isSupervisoryDirector : Bool
  supervisesCorporateDirectorBusinessExecution : Bool

def supervisionDutySatisfied (f : SupervisionFacts) : Bool :=
  !f.isSupervisoryDirector || f.supervisesCorporateDirectorBusinessExecution

example : supervisionDutySatisfied ⟨true, true⟩ = true := by decide
example : supervisionDutySatisfied ⟨true, false⟩ = false := by decide

structure BusinessReportRequestTargetFacts where
  targetIsCorporateDirector : Bool
  targetIsTrusteeKeepingAndManagingThatInvestmentCompanyProperty : Bool
  targetIsInvestmentDealerSellingThatInvestmentCompanyShares : Bool
  targetIsInvestmentBrokerSellingThatInvestmentCompanyShares : Bool
  targetIsGeneralAdministratorConsignedArt184Para6BusinessByThatInvestmentCompany : Bool

def businessReportRequestTarget (t : BusinessReportRequestTargetFacts) : Bool :=
  t.targetIsCorporateDirector || t.targetIsTrusteeKeepingAndManagingThatInvestmentCompanyProperty || t.targetIsInvestmentDealerSellingThatInvestmentCompanyShares || t.targetIsInvestmentBrokerSellingThatInvestmentCompanyShares || t.targetIsGeneralAdministratorConsignedArt184Para6BusinessByThatInvestmentCompany

example : businessReportRequestTarget ⟨false, false, false, true, false⟩ = true := by decide
example : businessReportRequestTarget ⟨false, false, false, false, false⟩ = false := by decide

structure BusinessReportRequestFacts where
  isSupervisoryDirector : Bool
  necessaryToAscertainInvestmentCompanyBusinessAndPropertyStatus : Bool
  requestsReportOnBusinessAndPropertyStatusRelatedToThatInvestmentCompany : Bool

def businessReportRequestPermitted (f : BusinessReportRequestFacts) (t : BusinessReportRequestTargetFacts) : Bool :=
  f.isSupervisoryDirector && f.necessaryToAscertainInvestmentCompanyBusinessAndPropertyStatus && businessReportRequestTarget t && f.requestsReportOnBusinessAndPropertyStatusRelatedToThatInvestmentCompany

example : businessReportRequestPermitted ⟨true, true, true⟩ ⟨true, false, false, false, false⟩ = true := by decide
example : businessReportRequestPermitted ⟨true, false, true⟩ ⟨true, false, false, false, false⟩ = false := by decide

structure AuditReportRequestFacts where
  isSupervisoryDirector : Bool
  deemedNecessaryInPerformingItsDuties : Bool
  targetIsAccountingAuditorUnderArt240Para3 : Bool
  requestsReportOnAccountingAudit : Bool

def auditReportRequestPermitted (f : AuditReportRequestFacts) : Bool :=
  f.isSupervisoryDirector && f.deemedNecessaryInPerformingItsDuties && f.targetIsAccountingAuditorUnderArt240Para3 && f.requestsReportOnAccountingAudit

example : auditReportRequestPermitted ⟨true, true, true, true⟩ = true := by decide
example : auditReportRequestPermitted ⟨true, false, true, true⟩ = false := by decide

structure RequestResponseFacts where
  receivedSupervisoryDirectorRequestUnderParagraph1Or2 : Bool
  specialReasonExists : Bool
  compliedWithThatRequest : Bool

def requestResponseDutySatisfied (f : RequestResponseFacts) : Bool :=
  !(f.receivedSupervisoryDirectorRequestUnderParagraph1Or2 && !f.specialReasonExists) || f.compliedWithThatRequest

example : requestResponseDutySatisfied ⟨true, false, true⟩ = true := by decide
example : requestResponseDutySatisfied ⟨true, false, false⟩ = false := by decide

structure DecreePrescribedPersonFacts where
  officerOrEmployeeOfGeneralAdministratorOfThatInvestmentCompany : Bool
  officerOrEmployeeOfFundRatingCompanyRatingThatInvestmentCompany : Bool
  officerOrEmployeeOfBondPricingCompanyValuingPriceOfThatInvestmentCompanyProperty : Bool
  employeeOfDealerOrBrokerSellingThatInvestmentCompanyShares : Bool
  accountingAuditorOfThatInvestmentCompanyMeaningCpaBelongingToAuditorIfAuditorIsCorporation : Bool

def decreePrescribedPerson (d : DecreePrescribedPersonFacts) : Bool :=
  d.officerOrEmployeeOfGeneralAdministratorOfThatInvestmentCompany || d.officerOrEmployeeOfFundRatingCompanyRatingThatInvestmentCompany || d.officerOrEmployeeOfBondPricingCompanyValuingPriceOfThatInvestmentCompanyProperty || d.employeeOfDealerOrBrokerSellingThatInvestmentCompanyShares || d.accountingAuditorOfThatInvestmentCompanyMeaningCpaBelongingToAuditorIfAuditorIsCorporation

example : decreePrescribedPerson ⟨false, true, false, false, false⟩ = true := by decide
example : decreePrescribedPerson ⟨false, false, false, false, false⟩ = false := by decide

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

def promoterGround (f : DisqualificationFacts) : Bool :=
  f.promoterOfThatInvestmentCompany && f.firstSupervisoryDirectorAppointmentUnderArt194Para8

example : promoterGround ⟨false, true, true, false, false, false, false, false, false, false⟩ = true := by decide
example : promoterGround ⟨false, true, false, false, false, false, false, false, false, false⟩ = false := by decide

def interlockingDirectorGround (f : DisqualificationFacts) : Bool :=
  f.thatInvestmentCompanyDirectorIsDirectorOfOtherCorporation && f.fullTimeOfficerOrEmployeeOfThatOtherCorporation

example : interlockingDirectorGround ⟨false, false, false, false, false, false, false, false, true, true⟩ = true := by decide
example : interlockingDirectorGround ⟨false, false, false, false, false, false, false, false, true, false⟩ = false := by decide

def supervisoryDirectorDisqualificationGround (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  f.notCompliantWithGovernanceOfFinancialCompaniesActArt5 || promoterGround f || f.majorShareholderOfInvestmentCompany || f.specialRelatedPersonOfThatInvestmentCompanysMajorShareholder || f.specialRelatedPersonOfCorporateDirector || f.continuouslyReceivingRemunerationFromCorporateDirector || f.specialRelatedPersonOfDealerOrBrokerSellingThatInvestmentCompanyShares || interlockingDirectorGround f || decreePrescribedPerson d

example : supervisoryDirectorDisqualificationGround ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, true⟩ = true := by decide
example : supervisoryDirectorDisqualificationGround ⟨false, true, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide

def supervisoryDirectorAppointmentEligible (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  !supervisoryDirectorDisqualificationGround f d

example : supervisoryDirectorAppointmentEligible ⟨false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : supervisoryDirectorAppointmentEligible ⟨false, false, false, true, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide

structure OfficeLossFacts where
  becameSupervisoryDirectorBeforeComingUnderThoseItems : Bool

def supervisoryDirectorOfficeLost (o : OfficeLossFacts) (f : DisqualificationFacts) (d : DecreePrescribedPersonFacts) : Bool :=
  o.becameSupervisoryDirectorBeforeComingUnderThoseItems && supervisoryDirectorDisqualificationGround f d

example : supervisoryDirectorOfficeLost ⟨true⟩ ⟨false, false, false, true, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = true := by decide
example : supervisoryDirectorOfficeLost ⟨false⟩ ⟨false, false, false, true, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ = false := by decide

structure AppliedProvisionFacts where
  isSupervisoryDirector : Bool
  compliesWithArt54AsAppliedToSupervisoryDirector : Bool

def appliedProvisionSatisfied (f : AppliedProvisionFacts) : Bool :=
  !f.isSupervisoryDirector || f.compliesWithArt54AsAppliedToSupervisoryDirector

example : appliedProvisionSatisfied ⟨true, true⟩ = true := by decide
example : appliedProvisionSatisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_199
