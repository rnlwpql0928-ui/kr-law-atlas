/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=198 block_sha256=f37e5ce57f21050f6071372b2abac86fab898f1a2dc16c60c34e811746448fad
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_198

structure RepresentationFacts where
  isCorporateDirector : Bool
  representsInvestmentCompany : Bool
  executesInvestmentCompanyBusiness : Bool

def representationAndExecutionSatisfied (f : RepresentationFacts) : Bool :=
  !f.isCorporateDirector || (f.representsInvestmentCompany && f.executesInvestmentCompanyBusiness)

example : representationAndExecutionSatisfied ⟨true, true, true⟩ = true := by decide
example : representationAndExecutionSatisfied ⟨true, true, false⟩ = false := by decide

structure BoardResolutionBusinessFacts where
  conclusionOfBusinessConsignmentContractIncludingAmendmentWithManagerTrusteeDealerBrokerAndGeneralAdministrator : Bool
  paymentOfFeesArisingFromAssetManagementOrCustodyEtc : Bool
  matterConcerningDistributionOfMoneyAndDividendOfShares : Bool
  matterImportantToInvestmentCompanyOperationSetByArticlesOfIncorporation : Bool

def boardResolutionRequiredBusiness (b : BoardResolutionBusinessFacts) : Bool :=
  b.conclusionOfBusinessConsignmentContractIncludingAmendmentWithManagerTrusteeDealerBrokerAndGeneralAdministrator || b.paymentOfFeesArisingFromAssetManagementOrCustodyEtc || b.matterConcerningDistributionOfMoneyAndDividendOfShares || b.matterImportantToInvestmentCompanyOperationSetByArticlesOfIncorporation

example : boardResolutionRequiredBusiness ⟨false, false, true, false⟩ = true := by decide
example : boardResolutionRequiredBusiness ⟨false, false, false, false⟩ = false := by decide

structure BoardResolutionDutyFacts where
  isCorporateDirector : Bool
  intendsToExecuteThatBusiness : Bool
  wentThroughBoardResolution : Bool

def boardResolutionDutySatisfied (f : BoardResolutionDutyFacts) (b : BoardResolutionBusinessFacts) : Bool :=
  !(f.isCorporateDirector && f.intendsToExecuteThatBusiness && boardResolutionRequiredBusiness b) || f.wentThroughBoardResolution

example : boardResolutionDutySatisfied ⟨true, true, true⟩ ⟨true, false, false, false⟩ = true := by decide
example : boardResolutionDutySatisfied ⟨true, true, false⟩ ⟨true, false, false, false⟩ = false := by decide

def atLeastOnceEveryThreeMonths (corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod : Nat) : Bool :=
  corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod >= 1

example : atLeastOnceEveryThreeMonths 1 = true := by decide
example : atLeastOnceEveryThreeMonths 0 = false := by decide

structure PeriodicBoardReportFacts where
  isCorporateDirector : Bool
  reportedToBoardAtLeastOnceEveryThreeMonths : Bool
  reportCoversItsBusinessExecutionStatusAndAssetManagementDetails : Bool

def periodicBoardReportDutySatisfied (f : PeriodicBoardReportFacts) : Bool :=
  !f.isCorporateDirector || (f.reportedToBoardAtLeastOnceEveryThreeMonths && f.reportCoversItsBusinessExecutionStatusAndAssetManagementDetails)

example : periodicBoardReportDutySatisfied ⟨true, true, true⟩ = true := by decide
example : periodicBoardReportDutySatisfied ⟨true, false, true⟩ = false := by decide

structure DutyPerformerFacts where
  isCorporateDirector : Bool
  specifiedCorporateDirectorDuties : Bool
  personToPerformThoseDutiesIsAmongItsOfficersAndEmployees : Bool
  appointedPersonFromItsOfficersAndEmployeesToPerformThoseDuties : Bool
  collectiveInvestmentBusinessEntityNotifiedInvestmentCompanyInWritingOfThatAppointment : Bool

def dutyPerformerAppointmentPermitted (f : DutyPerformerFacts) : Bool :=
  f.isCorporateDirector && f.specifiedCorporateDirectorDuties && f.personToPerformThoseDutiesIsAmongItsOfficersAndEmployees

example : dutyPerformerAppointmentPermitted ⟨true, true, true, true, true⟩ = true := by decide
example : dutyPerformerAppointmentPermitted ⟨true, true, false, true, true⟩ = false := by decide

def dutyPerformerNoticeDutySatisfied (f : DutyPerformerFacts) : Bool :=
  !(dutyPerformerAppointmentPermitted f && f.appointedPersonFromItsOfficersAndEmployeesToPerformThoseDuties) || f.collectiveInvestmentBusinessEntityNotifiedInvestmentCompanyInWritingOfThatAppointment

example : dutyPerformerNoticeDutySatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : dutyPerformerNoticeDutySatisfied ⟨true, true, true, true, false⟩ = false := by decide

structure DeemedActFacts where
  personNotifiedToInvestmentCompanyUnderParagraph4 : Bool
  actDoneWithinScopeOfThoseDuties : Bool

def deemedCorporateDirectorAct (f : DeemedActFacts) : Bool :=
  f.personNotifiedToInvestmentCompanyUnderParagraph4 && f.actDoneWithinScopeOfThoseDuties

example : deemedCorporateDirectorAct ⟨true, true⟩ = true := by decide
example : deemedCorporateDirectorAct ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_198
