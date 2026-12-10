-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 3묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_184

namespace KR.Act_010513.Art_184.Alt

open LawSlice
open KR.Act_010513.Art_184

def votingRightsExerciseSatisfied (f : VotingFacts) : Bool :=
  (!(f.trustOrSilentPartnershipProperty && f.equitySecurityOrRelatedDepositaryReceipt && f.votingRightsExercised) ||
    f.sameTrustOrSilentPartnershipManagerExercisesRights) &&
  (!(f.investmentCompanyEtcProperty && f.equitySecurityOrRelatedDepositaryReceipt && f.votingRightsExercised) ||
    (f.sameInvestmentCompanyEtcExercisesRights ||
      (f.sameInvestmentCompanyEtcEntrustedRightsToItsManager && f.itsManagerExercisesRights)))

def managementDutySatisfied (f : ManagementFacts) : Bool :=
  (!f.trustOrSilentPartnershipProperty || f.managedByItsTrustOrSilentPartnershipManager) &&
  (!f.investmentCompanyEtcProperty ||
    (f.managedByItsFundManagerAsCorporateDirector ||
      f.managedByItsFundManagerAsExecutiveMember ||
      f.managedByItsFundManagerAsExecutiveOfficer ||
      f.managedByItsFundManagerAsExecutivePartner))

def custodyEntrustmentDutySatisfied (trustOrSilentPartnershipManagerOrInvestmentCompanyEtc custodyAndManagementOfFundPropertyEntrustedToTrustee : Bool) : Bool :=
  !trustOrSilentPartnershipManagerOrInvestmentCompanyEtc ||
  custodyAndManagementOfFundPropertyEntrustedToTrustee

def selfCustodyProhibitionSatisfied (isFundManager isTrusteeKeepingAndManagingOwnManagedFundProperty : Bool) : Bool :=
  !isFundManager || !isTrusteeKeepingAndManagingOwnManagedFundProperty

def directSaleException (f : SalesFacts) : Bool :=
  f.trustOrSilentPartnershipManager &&
    (f.sellsFundSecuritiesAsInvestmentDealer || f.sellsFundSecuritiesAsInvestmentBroker)

def saleContractDutySatisfied (f : SalesFacts) : Bool :=
  if (f.trustOrSilentPartnershipManager || f.investmentCompanyEtc) &&
      f.intendsToSellFundSecurities &&
      !(directSaleException f) then
    f.salesContractWithInvestmentDealer || f.entrustedSalesContractWithInvestmentBroker
  else
    true

def decreeAdministrativeWork (f : DecreeWorkFacts) : Bool :=
  f.entrustedWorkUnderArticle238Para8 || f.investmentCompanyOperationWork

def administrativeWork (f : AdministrativeWorkFacts) (d : DecreeWorkFacts) : Bool :=
  f.issuanceAndNameTransferOfInvestmentCompanySharesWork ||
    f.investmentCompanyPropertyCalculationWork ||
    f.noticeAndAnnouncementUnderLawOrArticlesWork ||
    f.conveningAndHoldingBoardAndShareholderMeetingsAndMinutesWork ||
    decreeAdministrativeWork d

def administrativeEntrustmentDutySatisfied (investmentCompany entrustedWorkToGeneralAdministrationCompany : Bool) (f : AdministrativeWorkFacts) (d : DecreeWorkFacts) : Bool :=
  !(investmentCompany && administrativeWork f d) || entrustedWorkToGeneralAdministrationCompany

def staffingAndOfficeRestrictionsSatisfied (f : StaffingAndOfficeFacts) : Bool :=
  !f.investmentCompanyEtc ||
    (!(f.hasFullTimeOfficer || f.hasEmployee) && !f.hasBusinessOfficeOtherThanHeadOffice)

end KR.Act_010513.Art_184.Alt
