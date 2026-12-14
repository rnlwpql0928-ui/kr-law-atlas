/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=217_2 block_sha256=86d2554451279e79419b8872064b06e6391732483999f2c05e04087e27def6df
@source law_id=010817 mst=292487 ef_yd=20261209 article=236_2 block_sha256=324c9da60b5f88dd8eba823470f3718550de5d826435e5ceeba2ba3c3effee32
법 제217조의2(투자유한책임회사의 설립 등)와 시행령 제236조의2(제1항 정관 기재사항, 제2항 설립등기 첨부서류, 제3항 지분증권 기재사항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_217_2

structure EstablishmentTrigger where
  actorIsCollectiveInvestmentManager : Bool
  actorEstablishesInvestmentLimitedLiabilityCompany : Bool

def appliesManagerEstablishingInvestmentLimitedLiabilityCompany (t : EstablishmentTrigger) : Bool :=
  t.actorIsCollectiveInvestmentManager && t.actorEstablishesInvestmentLimitedLiabilityCompany

example : appliesManagerEstablishingInvestmentLimitedLiabilityCompany ⟨true, true⟩ = true := by decide
example : appliesManagerEstablishingInvestmentLimitedLiabilityCompany ⟨true, false⟩ = false := by decide
example : appliesManagerEstablishingInvestmentLimitedLiabilityCompany ⟨false, true⟩ = false := by decide

structure Decree236_2ArticlesFacts where
  investmentLimitedLiabilityCompanyKindUnderArt229ClassificationRecorded : Bool
  investmentTargetAssetsRecorded : Bool
  mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 : Bool
  principalInvestmentTargetAssetsSeparatelyRecorded : Bool
  equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded : Bool
  durationOrDissolutionGroundsFixed : Bool
  fixedDurationOrDissolutionGroundsContentRecorded : Bool
  investmentLimitedLiabilityCompanyPropertyValuationAndBasePriceCalculationMattersRecorded : Bool
  distributionOfAssetsEtcOtherThanProfitMattersRecorded : Bool
  outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded : Bool
  managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded : Bool
  articlesOfIncorporationChangeMattersRecorded : Bool
  investmentLimitedLiabilityCompanyAccountingPeriodRecorded : Bool
  articlesOfIncorporationPreparationDateRecorded : Bool
  fscNotifiedMemberProtectionMattersRecorded : Bool

def decree236_2RequiredMattersRecorded (f : Decree236_2ArticlesFacts) : Bool :=
  f.investmentLimitedLiabilityCompanyKindUnderArt229ClassificationRecorded &&
  f.investmentTargetAssetsRecorded &&
  (f.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 || f.principalInvestmentTargetAssetsSeparatelyRecorded) &&
  f.equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded &&
  (!f.durationOrDissolutionGroundsFixed || f.fixedDurationOrDissolutionGroundsContentRecorded) &&
  f.investmentLimitedLiabilityCompanyPropertyValuationAndBasePriceCalculationMattersRecorded &&
  f.distributionOfAssetsEtcOtherThanProfitMattersRecorded &&
  f.outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded &&
  f.managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded &&
  f.articlesOfIncorporationChangeMattersRecorded &&
  f.investmentLimitedLiabilityCompanyAccountingPeriodRecorded &&
  f.articlesOfIncorporationPreparationDateRecorded &&
  f.fscNotifiedMemberProtectionMattersRecorded

example : decree236_2RequiredMattersRecorded ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree236_2RequiredMattersRecorded ⟨true, true, false, false, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree236_2RequiredMattersRecorded ⟨true, true, true, false, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decree236_2RequiredMattersRecorded ⟨true, true, false, true, true, true, false, true, true, true, true, true, true, true, true⟩ = false := by decide
example : decree236_2RequiredMattersRecorded ⟨true, true, false, true, true, false, false, true, true, true, true, true, true, true, true⟩ = true := by decide

structure ArticlesOfIncorporationMatters where
  purposeRecorded : Bool
  tradeNameRecorded : Bool
  executiveOfficerUnderArt217_4Para1TradeNameAndBusinessRegistrationNumberRecorded : Bool
  companyLocationRecorded : Bool
  investmentLimitedLiabilityCompanyPropertyOperationAndManagementMattersRecorded : Bool
  profitDistributionAndRedemptionMattersRecorded : Bool
  disclosureAndReportsMattersRecorded : Bool

def articlesRequiredMattersRecorded (m : ArticlesOfIncorporationMatters) (d : Decree236_2ArticlesFacts) : Bool :=
  m.purposeRecorded && m.tradeNameRecorded &&
  m.executiveOfficerUnderArt217_4Para1TradeNameAndBusinessRegistrationNumberRecorded &&
  m.companyLocationRecorded &&
  m.investmentLimitedLiabilityCompanyPropertyOperationAndManagementMattersRecorded &&
  m.profitDistributionAndRedemptionMattersRecorded &&
  m.disclosureAndReportsMattersRecorded &&
  decree236_2RequiredMattersRecorded d

example : articlesRequiredMattersRecorded ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : articlesRequiredMattersRecorded ⟨true, true, false, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : articlesRequiredMattersRecorded ⟨true, true, true, true, true, true, true⟩ ⟨false, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide

structure Para1ArticlesFacts where
  managerPreparedArticlesOfIncorporation : Bool
  oneMemberAffixedNameAndSealToArticles : Bool
  oneMemberSignedArticles : Bool

def para1ArticlesPreparationSatisfied (t : EstablishmentTrigger) (f : Para1ArticlesFacts) (m : ArticlesOfIncorporationMatters) (d : Decree236_2ArticlesFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLimitedLiabilityCompany t) ||
  (f.managerPreparedArticlesOfIncorporation && articlesRequiredMattersRecorded m d &&
    (f.oneMemberAffixedNameAndSealToArticles || f.oneMemberSignedArticles))

example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, true, false⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, false, true⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : para1ArticlesPreparationSatisfied ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, true, true, true, true, true, true⟩ ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = false := by decide
example : para1ArticlesPreparationSatisfied ⟨false, true⟩ ⟨false, false, false⟩ ⟨false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩ = true := by decide

structure Para2ContributionFacts where
  actorIsMemberOfInvestmentLimitedLiabilityCompany : Bool
  articlesOfIncorporationPrepared : Bool
  memberPaidContributionAfterArticlesPreparationAndByEstablishmentRegistration : Bool
  contributionPaidInMoney : Bool

def para2ContributionPaymentSatisfied (f : Para2ContributionFacts) : Bool :=
  !(f.actorIsMemberOfInvestmentLimitedLiabilityCompany && f.articlesOfIncorporationPrepared) ||
  (f.memberPaidContributionAfterArticlesPreparationAndByEstablishmentRegistration && f.contributionPaidInMoney)

example : para2ContributionPaymentSatisfied ⟨true, true, true, true⟩ = true := by decide
example : para2ContributionPaymentSatisfied ⟨true, true, true, false⟩ = false := by decide
example : para2ContributionPaymentSatisfied ⟨true, true, false, true⟩ = false := by decide
example : para2ContributionPaymentSatisfied ⟨false, true, false, false⟩ = true := by decide
example : para2ContributionPaymentSatisfied ⟨true, false, false, false⟩ = true := by decide

def withinTwoWeeks (elapsedWeeksRoundedUpSinceContributionAmountPaid : Nat) : Bool :=
  decide (elapsedWeeksRoundedUpSinceContributionAmountPaid ≤ 2)

example : withinTwoWeeks 2 = true := by decide
example : withinTwoWeeks 3 = false := by decide

structure Para3RegisteredMatters where
  para1Items1To4PurposeTradeNameExecutiveOfficerTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered : Bool
  durationOrDissolutionGroundsFixedInArticles : Bool
  fixedDurationOrDissolutionGroundsContentRegistered : Bool

def para3RegisteredMattersSatisfied (m : Para3RegisteredMatters) : Bool :=
  m.para1Items1To4PurposeTradeNameExecutiveOfficerTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered &&
  (!m.durationOrDissolutionGroundsFixedInArticles || m.fixedDurationOrDissolutionGroundsContentRegistered)

example : para3RegisteredMattersSatisfied ⟨true, true, true⟩ = true := by decide
example : para3RegisteredMattersSatisfied ⟨true, false, false⟩ = true := by decide
example : para3RegisteredMattersSatisfied ⟨true, true, false⟩ = false := by decide
example : para3RegisteredMattersSatisfied ⟨false, false, false⟩ = false := by decide

structure Decree236_2RegistrationDocuments where
  articlesOfIncorporationAttached : Bool
  certificateOfPaymentAndCustodyOfContributionFromBankOrFinancialInstitutionEntrustedWithPaymentAttached : Bool

def decree236_2RegistrationDocumentsAttached (d : Decree236_2RegistrationDocuments) : Bool :=
  d.articlesOfIncorporationAttached &&
  d.certificateOfPaymentAndCustodyOfContributionFromBankOrFinancialInstitutionEntrustedWithPaymentAttached

example : decree236_2RegistrationDocumentsAttached ⟨true, true⟩ = true := by decide
example : decree236_2RegistrationDocumentsAttached ⟨true, false⟩ = false := by decide
example : decree236_2RegistrationDocumentsAttached ⟨false, true⟩ = false := by decide

structure Para3RegistrationFacts where
  establishmentRegistrationMade : Bool
  registrationMadeWithinTwoWeeksFromDateContributionAmountPaid : Bool

def para3EstablishmentRegistrationSatisfied (t : EstablishmentTrigger) (f : Para3RegistrationFacts) (m : Para3RegisteredMatters) (d : Decree236_2RegistrationDocuments) : Bool :=
  !(appliesManagerEstablishingInvestmentLimitedLiabilityCompany t) ||
  (f.establishmentRegistrationMade &&
    f.registrationMadeWithinTwoWeeksFromDateContributionAmountPaid &&
    para3RegisteredMattersSatisfied m &&
    decree236_2RegistrationDocumentsAttached d)

example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, true⟩ = true := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, false⟩ ⟨true, false, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, true, false⟩ ⟨true, true⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨true, true⟩ ⟨true, true⟩ ⟨true, false, false⟩ ⟨true, false⟩ = false := by decide
example : para3EstablishmentRegistrationSatisfied ⟨false, true⟩ ⟨false, false⟩ ⟨false, false, false⟩ ⟨false, false⟩ = true := by decide

structure Para4ContributionObjectFacts where
  contributionMadeByInvestmentLimitedLiabilityCompanyMember : Bool
  contributionObjectIsMoney : Bool

def para4ContributionObjectSatisfied (f : Para4ContributionObjectFacts) : Bool :=
  !f.contributionMadeByInvestmentLimitedLiabilityCompanyMember || f.contributionObjectIsMoney

example : para4ContributionObjectSatisfied ⟨true, true⟩ = true := by decide
example : para4ContributionObjectSatisfied ⟨true, false⟩ = false := by decide
example : para4ContributionObjectSatisfied ⟨false, false⟩ = true := by decide

structure Para5MemberJoiningFacts where
  actorIsInvestmentLimitedLiabilityCompany : Bool
  beforeRegistrationUnderActArt182 : Bool
  personOtherThanMemberUnderPara1JoinedAsMember : Bool

def para5PreRegistrationMemberRestrictionSatisfied (f : Para5MemberJoiningFacts) : Bool :=
  !(f.actorIsInvestmentLimitedLiabilityCompany && f.beforeRegistrationUnderActArt182) ||
  !f.personOtherThanMemberUnderPara1JoinedAsMember

example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, true, false⟩ = true := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, true, true⟩ = false := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨true, false, true⟩ = true := by decide
example : para5PreRegistrationMemberRestrictionSatisfied ⟨false, true, true⟩ = true := by decide

structure Decree236_2EquitySecurityStatementFacts where
  symbolAndNumberStated : Bool
  timeOfDistributionOfProfitsEtcStated : Bool
  nonRedeemableEquitySecurity : Bool
  redemptionConditionsOfEquitySecurityStated : Bool
  statementThatRedemptionCannotBeRequestedStated : Bool
  durationOfExistenceFixed : Bool
  thatDurationOfExistenceStated : Bool
  nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated : Bool

def decree236_2RedemptionConditionStated (d : Decree236_2EquitySecurityStatementFacts) : Bool :=
  (d.nonRedeemableEquitySecurity || d.redemptionConditionsOfEquitySecurityStated) &&
  (!d.nonRedeemableEquitySecurity || d.statementThatRedemptionCannotBeRequestedStated)

example : decree236_2RedemptionConditionStated ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : decree236_2RedemptionConditionStated ⟨true, true, true, false, true, false, false, true⟩ = true := by decide
example : decree236_2RedemptionConditionStated ⟨true, true, true, true, false, false, false, true⟩ = false := by decide
example : decree236_2RedemptionConditionStated ⟨true, true, false, false, true, false, false, true⟩ = false := by decide

def decree236_2DurationStated (d : Decree236_2EquitySecurityStatementFacts) : Bool :=
  !d.durationOfExistenceFixed || d.thatDurationOfExistenceStated

example : decree236_2DurationStated ⟨true, true, false, true, false, true, true, true⟩ = true := by decide
example : decree236_2DurationStated ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : decree236_2DurationStated ⟨true, true, false, true, false, true, false, true⟩ = false := by decide

def decree236_2EquitySecurityMattersStated (d : Decree236_2EquitySecurityStatementFacts) : Bool :=
  d.symbolAndNumberStated && d.timeOfDistributionOfProfitsEtcStated &&
  decree236_2RedemptionConditionStated d && decree236_2DurationStated d &&
  d.nameOfInvestmentDealerOrInvestmentBrokerThatSoldThatEquitySecurityStated

example : decree236_2EquitySecurityMattersStated ⟨true, true, false, true, false, false, false, true⟩ = true := by decide
example : decree236_2EquitySecurityMattersStated ⟨false, true, false, true, false, false, false, true⟩ = false := by decide
example : decree236_2EquitySecurityMattersStated ⟨true, true, false, true, false, false, false, false⟩ = false := by decide
example : decree236_2EquitySecurityMattersStated ⟨true, true, false, true, false, true, false, true⟩ = false := by decide

end KR.Act_010513.Art_217_2
