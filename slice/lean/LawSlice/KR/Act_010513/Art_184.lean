/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=184 block_sha256=df0e09736bd8ff004f9ee00c9e6894d3f5793907930db14c3ebfe9e2f4501308
@source law_id=010817 mst=292487 ef_yd=20261209 article=212 block_sha256=7c5e2c7cd36decd1a8241dc5d2362307b51d0981400685a7f21594f30b74b52a
-/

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

def votingRightsExerciseSatisfied (f : VotingFacts) : Bool :=
  !(f.equitySecurityOrRelatedDepositaryReceipt && f.votingRightsExercised) ||
  ((!f.trustOrSilentPartnershipProperty || f.sameTrustOrSilentPartnershipManagerExercisesRights) &&
   (!f.investmentCompanyEtcProperty || f.sameInvestmentCompanyEtcExercisesRights ||
     (f.sameInvestmentCompanyEtcEntrustedRightsToItsManager && f.itsManagerExercisesRights)))
example : votingRightsExerciseSatisfied ⟨true, false, true, true, true, false, false, false⟩ = true := by decide
example : votingRightsExerciseSatisfied ⟨false, true, true, true, false, false, true, true⟩ = true := by decide
example : votingRightsExerciseSatisfied ⟨false, true, true, true, false, false, false, true⟩ = false := by decide
example : votingRightsExerciseSatisfied ⟨true, false, true, true, false, false, false, false⟩ = false := by decide

structure ManagementFacts where
  trustOrSilentPartnershipProperty : Bool
  investmentCompanyEtcProperty : Bool
  managedByItsTrustOrSilentPartnershipManager : Bool
  managedByItsFundManagerAsCorporateDirector : Bool
  managedByItsFundManagerAsExecutiveMember : Bool
  managedByItsFundManagerAsExecutiveOfficer : Bool
  managedByItsFundManagerAsExecutivePartner : Bool

def managementDutySatisfied (f : ManagementFacts) : Bool :=
  (!f.trustOrSilentPartnershipProperty || f.managedByItsTrustOrSilentPartnershipManager) &&
  (!f.investmentCompanyEtcProperty || f.managedByItsFundManagerAsCorporateDirector ||
   f.managedByItsFundManagerAsExecutiveMember || f.managedByItsFundManagerAsExecutiveOfficer ||
   f.managedByItsFundManagerAsExecutivePartner)
example : managementDutySatisfied ⟨true, false, true, false, false, false, false⟩ = true := by decide
example : managementDutySatisfied ⟨false, true, false, false, true, false, false⟩ = true := by decide
example : managementDutySatisfied ⟨false, true, true, false, false, false, false⟩ = false := by decide
example : managementDutySatisfied ⟨true, false, false, true, false, false, false⟩ = false := by decide

def custodyEntrustmentDutySatisfied (trustOrSilentPartnershipManagerOrInvestmentCompanyEtc custodyAndManagementOfFundPropertyEntrustedToTrustee : Bool) : Bool :=
  !trustOrSilentPartnershipManagerOrInvestmentCompanyEtc || custodyAndManagementOfFundPropertyEntrustedToTrustee
example : custodyEntrustmentDutySatisfied true true = true := by decide
example : custodyEntrustmentDutySatisfied true false = false := by decide

def selfCustodyProhibitionSatisfied (isFundManager isTrusteeKeepingAndManagingOwnManagedFundProperty : Bool) : Bool :=
  !(isFundManager && isTrusteeKeepingAndManagingOwnManagedFundProperty)
example : selfCustodyProhibitionSatisfied true false = true := by decide
example : selfCustodyProhibitionSatisfied true true = false := by decide

structure SalesFacts where
  trustOrSilentPartnershipManager : Bool
  investmentCompanyEtc : Bool
  intendsToSellFundSecurities : Bool
  sellsFundSecuritiesAsInvestmentDealer : Bool
  sellsFundSecuritiesAsInvestmentBroker : Bool
  salesContractWithInvestmentDealer : Bool
  entrustedSalesContractWithInvestmentBroker : Bool

def directSaleException (f : SalesFacts) : Bool :=
  f.trustOrSilentPartnershipManager &&
  (f.sellsFundSecuritiesAsInvestmentDealer || f.sellsFundSecuritiesAsInvestmentBroker)
example : directSaleException ⟨true, false, true, false, true, false, false⟩ = true := by decide
example : directSaleException ⟨false, true, true, false, true, false, false⟩ = false := by decide

def saleContractDutySatisfied (f : SalesFacts) : Bool :=
  if directSaleException f then !(f.salesContractWithInvestmentDealer || f.entrustedSalesContractWithInvestmentBroker)
  else !(f.intendsToSellFundSecurities && (f.trustOrSilentPartnershipManager || f.investmentCompanyEtc)) ||
    f.salesContractWithInvestmentDealer || f.entrustedSalesContractWithInvestmentBroker
example : saleContractDutySatisfied ⟨true, false, true, true, false, false, false⟩ = true := by decide
example : saleContractDutySatisfied ⟨false, true, true, false, false, true, false⟩ = true := by decide
example : saleContractDutySatisfied ⟨false, true, true, false, false, false, false⟩ = false := by decide
example : saleContractDutySatisfied ⟨true, false, true, true, false, true, false⟩ = false := by decide

structure DecreeWorkFacts where
  entrustedWorkUnderArticle238Para8 : Bool
  investmentCompanyOperationWork : Bool

def decreeAdministrativeWork (f : DecreeWorkFacts) : Bool :=
  f.entrustedWorkUnderArticle238Para8 || f.investmentCompanyOperationWork
example : decreeAdministrativeWork ⟨true, false⟩ = true := by decide
example : decreeAdministrativeWork ⟨false, true⟩ = true := by decide
example : decreeAdministrativeWork ⟨false, false⟩ = false := by decide

structure AdministrativeWorkFacts where
  issuanceAndNameTransferOfInvestmentCompanySharesWork : Bool
  investmentCompanyPropertyCalculationWork : Bool
  noticeAndAnnouncementUnderLawOrArticlesWork : Bool
  conveningAndHoldingBoardAndShareholderMeetingsAndMinutesWork : Bool

def administrativeWork (f : AdministrativeWorkFacts) (d : DecreeWorkFacts) : Bool :=
  f.issuanceAndNameTransferOfInvestmentCompanySharesWork ||
  f.investmentCompanyPropertyCalculationWork || f.noticeAndAnnouncementUnderLawOrArticlesWork ||
  f.conveningAndHoldingBoardAndShareholderMeetingsAndMinutesWork || decreeAdministrativeWork d
example : administrativeWork ⟨false, true, false, false⟩ ⟨false, false⟩ = true := by decide
example : administrativeWork ⟨false, false, false, false⟩ ⟨true, false⟩ = true := by decide
example : administrativeWork ⟨false, false, false, false⟩ ⟨false, false⟩ = false := by decide

def administrativeEntrustmentDutySatisfied (investmentCompany entrustedWorkToGeneralAdministrationCompany : Bool) (f : AdministrativeWorkFacts) (d : DecreeWorkFacts) : Bool :=
  !(investmentCompany && administrativeWork f d) || entrustedWorkToGeneralAdministrationCompany
example : administrativeEntrustmentDutySatisfied true true ⟨false, false, false, false⟩ ⟨true, false⟩ = true := by decide
example : administrativeEntrustmentDutySatisfied true false ⟨false, false, false, false⟩ ⟨false, true⟩ = false := by decide
example : administrativeEntrustmentDutySatisfied true false ⟨true, false, false, false⟩ ⟨false, false⟩ = false := by decide

structure StaffingAndOfficeFacts where
  investmentCompanyEtc : Bool
  hasFullTimeOfficer : Bool
  hasEmployee : Bool
  hasBusinessOfficeOtherThanHeadOffice : Bool

def staffingAndOfficeRestrictionsSatisfied (f : StaffingAndOfficeFacts) : Bool :=
  !f.investmentCompanyEtc ||
  !(f.hasFullTimeOfficer || f.hasEmployee || f.hasBusinessOfficeOtherThanHeadOffice)
example : staffingAndOfficeRestrictionsSatisfied ⟨true, false, false, false⟩ = true := by decide
example : staffingAndOfficeRestrictionsSatisfied ⟨true, false, true, false⟩ = false := by decide
example : staffingAndOfficeRestrictionsSatisfied ⟨true, false, false, true⟩ = false := by decide

end KR.Act_010513.Art_184
