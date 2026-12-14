-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_198

namespace KR.Act_010513.Art_198.Alt

open LawSlice
open KR.Act_010513.Art_198

def representationAndExecutionSatisfied (f : RepresentationFacts) : Bool :=
  (!f.isCorporateDirector) ||
    (f.representsInvestmentCompany && f.executesInvestmentCompanyBusiness)

def boardResolutionRequiredBusiness (b : BoardResolutionBusinessFacts) : Bool :=
  b.conclusionOfBusinessConsignmentContractIncludingAmendmentWithManagerTrusteeDealerBrokerAndGeneralAdministrator ||
  b.paymentOfFeesArisingFromAssetManagementOrCustodyEtc ||
  b.matterConcerningDistributionOfMoneyAndDividendOfShares ||
  b.matterImportantToInvestmentCompanyOperationSetByArticlesOfIncorporation

def boardResolutionDutySatisfied (f : BoardResolutionDutyFacts) (b : BoardResolutionBusinessFacts) : Bool :=
  (!(f.isCorporateDirector && f.intendsToExecuteThatBusiness && boardResolutionRequiredBusiness b)) ||
    f.wentThroughBoardResolution

def atLeastOnceEveryThreeMonths (corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod : Nat) : Bool :=
  decide (1 ≤ corporateDirectorReportsOnItsBusinessExecutionStatusAndAssetManagementDetailsToBoardInThatThreeMonthPeriod)

def periodicBoardReportDutySatisfied (f : PeriodicBoardReportFacts) : Bool :=
  (!f.isCorporateDirector) ||
    (f.reportedToBoardAtLeastOnceEveryThreeMonths &&
      f.reportCoversItsBusinessExecutionStatusAndAssetManagementDetails)

def dutyPerformerAppointmentPermitted (f : DutyPerformerFacts) : Bool :=
  f.isCorporateDirector &&
  f.specifiedCorporateDirectorDuties &&
  f.personToPerformThoseDutiesIsAmongItsOfficersAndEmployees &&
  f.appointedPersonFromItsOfficersAndEmployeesToPerformThoseDuties

def dutyPerformerNoticeDutySatisfied (f : DutyPerformerFacts) : Bool :=
  (!(dutyPerformerAppointmentPermitted f)) ||
    f.collectiveInvestmentBusinessEntityNotifiedInvestmentCompanyInWritingOfThatAppointment

def deemedCorporateDirectorAct (f : DeemedActFacts) : Bool :=
  f.personNotifiedToInvestmentCompanyUnderParagraph4 &&
    f.actDoneWithinScopeOfThoseDuties

end KR.Act_010513.Art_198.Alt
