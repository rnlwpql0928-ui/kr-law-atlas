-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_207

namespace KR.Act_010513.Art_207.Alt

open LawSlice
open KR.Act_010513.Art_207

def appliesManagerEstablishingInvestmentLlc (t : EstablishmentTrigger) : Bool :=
  t.actorIsCollectiveInvestmentManager && t.actorEstablishesInvestmentLlc

def decree234RequiredMattersRecorded (f : Decree234ArticlesFacts) : Bool :=
  f.investmentLlcKindUnderArt229ClassificationRecorded
  && f.investmentTargetAssetsRecorded
  && (f.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4
      || f.principalInvestmentTargetAssetsSeparatelyRecorded)
  && f.equitySecuritiesAdditionalIssuanceAndCancellationMattersRecorded
  && (!f.durationOrDissolutionGroundsFixed
      || f.fixedDurationOrDissolutionGroundsContentRecorded)
  && f.investmentLlcPropertyValuationAndBasePriceCalculationMattersRecorded
  && f.distributionOfAssetsEtcOtherThanProfitMattersRecorded
  && f.outlineOfBusinessEntrustmentContractsToBeConcludedWithManagerTrusteeAndGeneralAdministrationCompanyIncludingRemunerationAndOtherFeesCalculationMethodPaymentMethodAndTimingRecorded
  && f.managerAndTrusteeChangeMattersIncludingChangeCausesChangeProceduresLossCompensationAndDamagesEtcRecorded
  && f.articlesOfIncorporationChangeMattersRecorded
  && f.investmentLlcAccountingPeriodRecorded
  && f.articlesOfIncorporationPreparationDateRecorded
  && f.fscNotifiedMemberProtectionMattersRecorded

def articlesRequiredMattersRecorded (m : ArticlesOfIncorporationMatters) (d : Decree234ArticlesFacts) : Bool :=
  m.purposeRecorded
  && m.tradeNameRecorded
  && m.corporateDirectorUnderArt209Para1TradeNameAndBusinessRegistrationNumberRecorded
  && m.companyLocationRecorded
  && m.investmentLlcPropertyOperationAndManagementMattersRecorded
  && m.profitDistributionAndRedemptionMattersRecorded
  && m.disclosureAndReportsMattersRecorded
  && decree234RequiredMattersRecorded d

def para1ArticlesPreparationSatisfied (t : EstablishmentTrigger) (f : Para1ArticlesFacts) (m : ArticlesOfIncorporationMatters) (d : Decree234ArticlesFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLlc t)
  || (f.managerPreparedArticlesOfIncorporation
      && (f.managerAffixedNameAndSealToArticles || f.managerSignedArticles)
      && articlesRequiredMattersRecorded m d)

def para2ContributionPaymentSatisfied (t : EstablishmentTrigger) (f : Para2ContributionFacts) : Bool :=
  !(appliesManagerEstablishingInvestmentLlc t)
  || (f.managerPaidContributionAtInvestmentLlcEstablishmentAfterPreparingArticles
      && f.contributionPaidInMoney)

def withinTwoWeeks (elapsedWeeksRoundedUpSinceContributionAmountPaid : Nat) : Bool :=
  decide (elapsedWeeksRoundedUpSinceContributionAmountPaid ≤ 2)

def para3RegisteredMattersSatisfied (r : Para3RegisteredMatters) : Bool :=
  r.para1Items1To4PurposeTradeNameCorporateDirectorTradeNameAndBusinessRegistrationNumberAndCompanyLocationRegistered
  && (!r.durationOrDissolutionGroundsOfInvestmentLlcFixedByArticles
      || r.fixedDurationOrDissolutionGroundsContentRegistered)

def decree234RegistrationDocumentsAttached (d : Decree234RegistrationDocuments) : Bool :=
  d.articlesOfIncorporationAttached
  && d.certificateOfContributionPaymentAndCustodyByBankAndOtherFinancialInstitutionInChargeOfContributionPaymentAttached

def para3EstablishmentRegistrationSatisfied (t : EstablishmentTrigger) (f : Para3RegistrationFacts) (r : Para3RegisteredMatters) (docs : Decree234RegistrationDocuments) : Bool :=
  !(appliesManagerEstablishingInvestmentLlc t)
  || (f.managerMadeEstablishmentRegistration
      && f.registrationMadeWithinTwoWeeksFromDateContributionAmountPaid
      && para3RegisteredMattersSatisfied r
      && decree234RegistrationDocumentsAttached docs)

def para4ContributionObjectSatisfied (f : Para4ContributionObjectFacts) : Bool :=
  !f.contributionByInvestmentLlcMember || f.objectOfMemberContributionIsMoney

def para5PreRegistrationMemberRestrictionSatisfied (f : Para5MemberJoiningFacts) : Bool :=
  !(f.actorIsInvestmentLlc && f.beforeRegistrationUnderArt182)
  || !f.personOtherThanCollectiveInvestmentManagerMadeToJoinAsMember

end KR.Act_010513.Art_207.Alt
