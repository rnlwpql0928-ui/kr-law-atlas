import LawSlice.Basic

namespace KR.Act_010513.Art_184

structure VotingFacts where
  trustOrSilentPartnershipProperty : Bool
  investmentCompanyEtcProperty : Bool
  equitySecurityOrRelatedDepositaryReceipt : Bool
  votingRightsExercised : Bool
  sameTrustOrSilentPartnershipManagerExercisesRights : Bool
  sameInvestmentCompanyEtcExercisesRights : Bool
  sameInvestmentCompanyEtcEntrustedRightsToItsManager : Bool
  itsManagerExercisesRights : Bool

-- nodes: KR:act:010513:20261209#184-1
def votingRightsExerciseSatisfied (f : VotingFacts) : Bool :=
  BODY

structure ManagementFacts where
  trustOrSilentPartnershipProperty : Bool
  investmentCompanyEtcProperty : Bool
  managedByItsTrustOrSilentPartnershipManager : Bool
  managedByItsFundManagerAsCorporateDirector : Bool
  managedByItsFundManagerAsExecutiveMember : Bool
  managedByItsFundManagerAsExecutiveOfficer : Bool
  managedByItsFundManagerAsExecutivePartner : Bool

-- nodes: KR:act:010513:20261209#184-2
def managementDutySatisfied (f : ManagementFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#184-3
def custodyEntrustmentDutySatisfied (trustOrSilentPartnershipManagerOrInvestmentCompanyEtc custodyAndManagementOfFundPropertyEntrustedToTrustee : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#184-4
def selfCustodyProhibitionSatisfied (isFundManager isTrusteeKeepingAndManagingOwnManagedFundProperty : Bool) : Bool :=
  BODY

structure SalesFacts where
  trustOrSilentPartnershipManager : Bool
  investmentCompanyEtc : Bool
  intendsToSellFundSecurities : Bool
  sellsFundSecuritiesAsInvestmentDealer : Bool
  sellsFundSecuritiesAsInvestmentBroker : Bool
  salesContractWithInvestmentDealer : Bool
  entrustedSalesContractWithInvestmentBroker : Bool

-- nodes: KR:act:010513:20261209#184-5
def directSaleException (f : SalesFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#184-5
def saleContractDutySatisfied (f : SalesFacts) : Bool :=
  BODY

structure DecreeWorkFacts where
  entrustedWorkUnderArticle238Para8 : Bool
  investmentCompanyOperationWork : Bool

-- nodes: KR:decree:010817:20261209#212-0 KR:decree:010817:20261209#212-0-1 KR:decree:010817:20261209#212-0-2
def decreeAdministrativeWork (f : DecreeWorkFacts) : Bool :=
  BODY

structure AdministrativeWorkFacts where
  issuanceAndNameTransferOfInvestmentCompanySharesWork : Bool
  investmentCompanyPropertyCalculationWork : Bool
  noticeAndAnnouncementUnderLawOrArticlesWork : Bool
  conveningAndHoldingBoardAndShareholderMeetingsAndMinutesWork : Bool

-- nodes: KR:act:010513:20261209#184-6 KR:act:010513:20261209#184-6-1 KR:act:010513:20261209#184-6-2 KR:act:010513:20261209#184-6-3 KR:act:010513:20261209#184-6-4 KR:act:010513:20261209#184-6-5
def administrativeWork (f : AdministrativeWorkFacts) (d : DecreeWorkFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#184-6 KR:act:010513:20261209#184-6-5
def administrativeEntrustmentDutySatisfied (investmentCompany entrustedWorkToGeneralAdministrationCompany : Bool) (f : AdministrativeWorkFacts) (d : DecreeWorkFacts) : Bool :=
  BODY

structure StaffingAndOfficeFacts where
  investmentCompanyEtc : Bool
  hasFullTimeOfficer : Bool
  hasEmployee : Bool
  hasBusinessOfficeOtherThanHeadOffice : Bool

-- nodes: KR:act:010513:20261209#184-7
def staffingAndOfficeRestrictionsSatisfied (f : StaffingAndOfficeFacts) : Bool :=
  BODY

end KR.Act_010513.Art_184
