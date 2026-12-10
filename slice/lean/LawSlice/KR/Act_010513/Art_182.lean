/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=182 block_sha256=05c96c524eb13911aa13455bd3f10090e47ac73506d760c5c3053bbbf6e3fa2e
@source law_id=010817 mst=292487 ef_yd=20261209 article=209 block_sha256=841615d4772f8894626543f0eb898d14805651a81ff745f6dbbcff9a0b823c7f
@source law_id=010817 mst=292487 ef_yd=20261209 article=210 block_sha256=590ded4c1d2c16a554d177d2e39682fc8453da8bc3cef3495a218e9ba267537a
@source law_id=010817 mst=292487 ef_yd=20261209 article=211 block_sha256=bac9dcb3b56974911754a9298fedbedaa6fe67b4e0cc4e1cd65344d9c1ba50b6
@source law_id=010820 mst=291415 ef_yd=20261020 article=19 block_sha256=2160f58e24765f977bed101294c49bd5d93d35f8c4a9428b4bec72802fda9941
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_182

inductive FundForm where
  | trust
  | company
  | limitedCompany
  | limitedPartnershipCompany
  | limitedLiabilityCompany
  | limitedPartnership
  | anonymousPartnership
  deriving DecidableEq, Repr, Inhabited

structure Registrant where
  form : FundForm
  isCollectiveInvestmentManagerOfFund : Bool
  isRelevantInvestmentCompanyEtc : Bool
  deriving Inhabited

def registrationActor (r : Registrant) : Bool :=
  match r.form with
  | .trust | .anonymousPartnership => r.isCollectiveInvestmentManagerOfFund
  | _ => r.isRelevantInvestmentCompanyEtc

example : registrationActor ⟨.trust, true, false⟩ = true := by decide
example : registrationActor ⟨.trust, false, true⟩ = false := by decide
example : registrationActor ⟨.company, false, true⟩ = true := by decide
example : registrationActor ⟨.anonymousPartnership, true, false⟩ = true := by decide
example : registrationActor ⟨.limitedPartnership, true, false⟩ = false := by decide

def registrationRequired (r : Registrant) (fundSetUpOrEstablished : Bool) : Bool :=
  registrationActor r && fundSetUpOrEstablished

example : registrationRequired ⟨.trust, true, false⟩ true = true := by decide
example : registrationRequired ⟨.trust, true, false⟩ false = false := by decide
example : registrationRequired ⟨.trust, false, true⟩ true = false := by decide

def registrationApplicationRequired (r : Registrant) (intendsToRegisterFund : Bool) : Bool :=
  registrationActor r && intendsToRegisterFund

example : registrationApplicationRequired ⟨.trust, true, false⟩ true = true := by decide
example : registrationApplicationRequired ⟨.trust, false, true⟩ true = false := by decide
example : registrationApplicationRequired ⟨.trust, true, false⟩ false = false := by decide

def registrationApplicationSubmissionMet (r : Registrant) (intendsToRegisterFund submittedApplicationToFsc : Bool) : Bool :=
  !registrationApplicationRequired r intendsToRegisterFund || submittedApplicationToFsc

example : registrationApplicationSubmissionMet ⟨.trust, true, false⟩ true true = true := by decide
example : registrationApplicationSubmissionMet ⟨.trust, true, false⟩ true false = false := by decide
example : registrationApplicationSubmissionMet ⟨.trust, false, true⟩ true false = true := by decide

def deemedRegistration (r : Registrant) (submittedRegistrationApplicationWithSecuritiesRegistrationStatement securitiesRegistrationStatementEffective : Bool) : Bool :=
  registrationActor r && submittedRegistrationApplicationWithSecuritiesRegistrationStatement && securitiesRegistrationStatementEffective

example : deemedRegistration ⟨.trust, true, false⟩ true true = true := by decide
example : deemedRegistration ⟨.trust, true, false⟩ true false = false := by decide
example : deemedRegistration ⟨.trust, false, true⟩ true true = false := by decide
example : deemedRegistration ⟨.trust, true, false⟩ false true = false := by decide

def registrationDutyMet (r : Registrant) (fundSetUpOrEstablished registeredWithFsc submittedApplicationWithSecuritiesStatement securitiesStatementEffective : Bool) : Bool :=
  !registrationRequired r fundSetUpOrEstablished || registeredWithFsc ||
    deemedRegistration r submittedApplicationWithSecuritiesStatement securitiesStatementEffective

example : registrationDutyMet ⟨.trust, true, false⟩ true true false false = true := by decide
example : registrationDutyMet ⟨.trust, true, false⟩ true false true false = false := by decide
example : registrationDutyMet ⟨.trust, true, false⟩ true false true true = true := by decide

structure SuspensionFacts where
  fundAssetManagingCollectiveInvestmentManagerSuspended : Bool
  fundAssetHoldingAndManagingTrusteeSuspended : Bool
  fundSecuritiesSellingDealerOrBrokerSuspended : Bool
  generalAdministratorDelegatedArticle184Paragraph6WorkByThatInvestmentCompanySuspended : Bool
  deriving Inhabited

def noRelevantBusinessSuspension (form : FundForm) (f : SuspensionFacts) : Bool :=
  !f.fundAssetManagingCollectiveInvestmentManagerSuspended &&
    !f.fundAssetHoldingAndManagingTrusteeSuspended &&
    !f.fundSecuritiesSellingDealerOrBrokerSuspended &&
    (form != .company || !f.generalAdministratorDelegatedArticle184Paragraph6WorkByThatInvestmentCompanySuspended)

example : noRelevantBusinessSuspension .trust ⟨false, false, false, true⟩ = true := by decide
example : noRelevantBusinessSuspension .company ⟨false, false, false, true⟩ = false := by decide
example : noRelevantBusinessSuspension .trust ⟨true, false, false, false⟩ = false := by decide
example : noRelevantBusinessSuspension .trust ⟨false, true, false, false⟩ = false := by decide
example : noRelevantBusinessSuspension .trust ⟨false, false, true, false⟩ = false := by decide

structure OtherFundRatioFacts where
  otherFundManagedBySameManager : Bool
  canRaiseAdditionalInvestmentDuringExistence : Bool
  isPrivateCollectiveInvestmentScheme : Bool
  oneYearHasPassedSinceSetupOrEstablishment : Bool
  principalBelowFiftyEok : Bool
  fundDesignatedByFscNotice : Bool
  deriving Inhabited

def oneYearHasPassed (completedYearsSinceSetupOrEstablishment : Nat) : Bool :=
  decide (1 ≤ completedYearsSinceSetupOrEstablishment)

example : oneYearHasPassed 1 = true := by decide
example : oneYearHasPassed 0 = false := by decide
example : oneYearHasPassed 2 = true := by decide

def principalBelowFiftyEok (principalWon : Nat) : Bool :=
  decide (principalWon < 5000000000)

example : principalBelowFiftyEok 4999999999 = true := by decide
example : principalBelowFiftyEok 5000000000 = false := by decide

def ratioDenominatorMember (f : OtherFundRatioFacts) : Bool :=
  f.otherFundManagedBySameManager && f.canRaiseAdditionalInvestmentDuringExistence &&
    !f.isPrivateCollectiveInvestmentScheme && f.oneYearHasPassedSinceSetupOrEstablishment

example : ratioDenominatorMember ⟨true, true, false, true, false, false⟩ = true := by decide
example : ratioDenominatorMember ⟨true, true, true, true, true, true⟩ = false := by decide
example : ratioDenominatorMember ⟨true, false, false, true, true, true⟩ = false := by decide
example : ratioDenominatorMember ⟨true, true, false, false, true, true⟩ = false := by decide

def ratioNumeratorMember (f : OtherFundRatioFacts) : Bool :=
  ratioDenominatorMember f && f.principalBelowFiftyEok && f.fundDesignatedByFscNotice

example : ratioNumeratorMember ⟨true, true, false, true, true, true⟩ = true := by decide
example : ratioNumeratorMember ⟨true, true, false, true, false, true⟩ = false := by decide
example : ratioNumeratorMember ⟨true, true, false, true, true, false⟩ = false := by decide
example : ratioNumeratorMember ⟨true, true, true, true, true, true⟩ = false := by decide

def fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred (numerator denominator : Nat) : Bool :=
  decide (0 < denominator ∧ 100 * numerator ≤ 5 * denominator)

example : fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred 1 20 = true := by decide
example : fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred 2 20 = false := by decide
example : fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred 5 100 = true := by decide
example : fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred 0 0 = false := by decide
example : fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred 1 19 = false := by decide

structure PurchasePlanFacts where
  purchasePlanForSecuritiesOfFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers : Bool
  purchasePlanMeetsFscNoticeScaleAndPeriodEtc : Bool
  deriving Inhabited

structure ContributionPlanFacts where
  contributionPlanForFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers : Bool
  contributionPlanMeetsFscNoticeScaleAndPeriodEtc : Bool
  deriving Inhabited

def purchasePlanRequirementMet (f : PurchasePlanFacts) : Bool :=
  f.purchasePlanForSecuritiesOfFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers &&
    f.purchasePlanMeetsFscNoticeScaleAndPeriodEtc

example : purchasePlanRequirementMet ⟨true, true⟩ = true := by decide
example : purchasePlanRequirementMet ⟨true, false⟩ = false := by decide
example : purchasePlanRequirementMet ⟨false, true⟩ = false := by decide

def contributionPlanRequirementMet (f : ContributionPlanFacts) : Bool :=
  f.contributionPlanForFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers &&
    f.contributionPlanMeetsFscNoticeScaleAndPeriodEtc

example : contributionPlanRequirementMet ⟨true, true⟩ = true := by decide
example : contributionPlanRequirementMet ⟨true, false⟩ = false := by decide
example : contributionPlanRequirementMet ⟨false, true⟩ = false := by decide

structure RatioExceptionFacts where
  lowRiskOfHarmingSoundTradingOrderAndInvestorProtection : Bool
  fscNoticeCase : Bool
  fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred : Bool
  deriving Inhabited

def ratioRequirementOrException (f : RatioExceptionFacts) : Bool :=
  (f.lowRiskOfHarmingSoundTradingOrderAndInvestorProtection && f.fscNoticeCase) ||
    f.fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred

example : ratioRequirementOrException ⟨true, true, false⟩ = true := by decide
example : ratioRequirementOrException ⟨true, false, false⟩ = false := by decide
example : ratioRequirementOrException ⟨false, true, false⟩ = false := by decide
example : ratioRequirementOrException ⟨false, false, true⟩ = true := by decide

def trustRequirements209 (plan : PurchasePlanFacts) (ratio : RatioExceptionFacts) : Bool :=
  purchasePlanRequirementMet plan && ratioRequirementOrException ratio

example : trustRequirements209 ⟨true, true⟩ ⟨false, false, true⟩ = true := by decide
example : trustRequirements209 ⟨false, true⟩ ⟨true, true, false⟩ = false := by decide
example : trustRequirements209 ⟨true, true⟩ ⟨false, false, false⟩ = false := by decide
example : trustRequirements209 ⟨true, true⟩ ⟨true, true, false⟩ = true := by decide

def companyCapitalRequirement (capitalAtApplicationWon fscNoticeAmountWon : Nat) : Bool :=
  decide (100000000 ≤ capitalAtApplicationWon ∧ fscNoticeAmountWon ≤ capitalAtApplicationWon)

example : companyCapitalRequirement 100000000 100000000 = true := by decide
example : companyCapitalRequirement 99999999 100000000 = false := by decide
example : companyCapitalRequirement 100000000 200000000 = false := by decide
example : companyCapitalRequirement 200000000 200000000 = true := by decide

def otherCapitalOrContributionRequirement (capitalOrContributionAtApplicationWon fscNoticeAmountWon : Nat) : Bool :=
  decide (100000000 ≤ fscNoticeAmountWon ∧ fscNoticeAmountWon ≤ capitalOrContributionAtApplicationWon)

example : otherCapitalOrContributionRequirement 200000000 200000000 = true := by decide
example : otherCapitalOrContributionRequirement 100000000 200000000 = false := by decide
example : otherCapitalOrContributionRequirement 200000000 99999999 = false := by decide

structure Decree209Facts where
  foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool
  purchasePlan : PurchasePlanFacts
  contributionPlan : ContributionPlanFacts
  ratio : RatioExceptionFacts
  supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1 : Bool
  companyCapitalRequirementMet : Bool
  otherCapitalOrContributionRequirementMet : Bool
  deriving Inhabited

def contributionAndRatioRequirements (plan : ContributionPlanFacts) (ratio : RatioExceptionFacts) : Bool :=
  contributionPlanRequirementMet plan && ratioRequirementOrException ratio

example : contributionAndRatioRequirements ⟨true, true⟩ ⟨true, true, false⟩ = true := by decide
example : contributionAndRatioRequirements ⟨true, true⟩ ⟨false, false, false⟩ = false := by decide
example : contributionAndRatioRequirements ⟨true, false⟩ ⟨false, false, true⟩ = false := by decide

def companyRequirements209 (f : Decree209Facts) : Bool :=
  !f.supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1 &&
    (f.foreignFundRegisteredUnderAct279Paragraph2Item1 ||
      (f.companyCapitalRequirementMet && contributionAndRatioRequirements f.contributionPlan f.ratio))

example : companyRequirements209 { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : companyRequirements209 default = false := by decide
example : companyRequirements209 { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true, supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1 := true } = false := by decide
example : companyRequirements209 { (default : Decree209Facts) with companyCapitalRequirementMet := true, contributionPlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } = true := by decide

def otherFormRequirements209 (f : Decree209Facts) : Bool :=
  f.foreignFundRegisteredUnderAct279Paragraph2Item1 ||
    (f.otherCapitalOrContributionRequirementMet && contributionAndRatioRequirements f.contributionPlan f.ratio)

example : otherFormRequirements209 { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : otherFormRequirements209 default = false := by decide
example : otherFormRequirements209 { (default : Decree209Facts) with otherCapitalOrContributionRequirementMet := true, contributionPlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } = true := by decide

def decree209Requirements (form : FundForm) (f : Decree209Facts) : Bool :=
  match form with
  | .trust => trustRequirements209 f.purchasePlan f.ratio
  | .company => companyRequirements209 f
  | _ => otherFormRequirements209 f

example : decree209Requirements .trust { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } = true := by decide
example : decree209Requirements .trust default = false := by decide
example : decree209Requirements .company { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : decree209Requirements .company default = false := by decide
example : decree209Requirements .limitedCompany { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : decree209Requirements .limitedCompany default = false := by decide
example : decree209Requirements .limitedPartnershipCompany { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : decree209Requirements .limitedPartnershipCompany default = false := by decide
example : decree209Requirements .limitedLiabilityCompany { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : decree209Requirements .limitedLiabilityCompany default = false := by decide
example : decree209Requirements .limitedPartnership { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : decree209Requirements .limitedPartnership default = false := by decide
example : decree209Requirements .anonymousPartnership { (default : Decree209Facts) with foreignFundRegisteredUnderAct279Paragraph2Item1 := true } = true := by decide
example : decree209Requirements .anonymousPartnership default = false := by decide

structure RegistrationRequirementsFacts where
  suspension : SuspensionFacts
  fundLawfullySetUpOrEstablishedUnderAct : Bool
  fundRulesViolateLawOrRegulations : Bool
  fundRulesClearlyHarmInvestorInterests : Bool
  decree : Decree209Facts
  deriving Inhabited

def fundRulesRequirementMet (fundRulesViolateLawOrRegulations fundRulesClearlyHarmInvestorInterests : Bool) : Bool :=
  !fundRulesViolateLawOrRegulations && !fundRulesClearlyHarmInvestorInterests

example : fundRulesRequirementMet false false = true := by decide
example : fundRulesRequirementMet false true = false := by decide
example : fundRulesRequirementMet true false = false := by decide

def registrationRequirements (form : FundForm) (f : RegistrationRequirementsFacts) : Bool :=
  noRelevantBusinessSuspension form f.suspension && f.fundLawfullySetUpOrEstablishedUnderAct &&
    fundRulesRequirementMet f.fundRulesViolateLawOrRegulations f.fundRulesClearlyHarmInvestorInterests &&
    decree209Requirements form f.decree

example : registrationRequirements .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } = true := by decide
example : registrationRequirements .trust default = false := by decide
example : registrationRequirements .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ }, fundRulesClearlyHarmInvestorInterests := true } = false := by decide

structure ReviewPeriodFacts where
  waitingForNecessaryDataFromOtherInstitutionsEtcToCheckRegistrationRequirements : Bool
  periodForCorrectionOfApplicationDefectsRequestedUnder182Paragraph4 : Bool
  deriving Inhabited

def rule19ExcludedPeriod (f : ReviewPeriodFacts) : Bool :=
  f.waitingForNecessaryDataFromOtherInstitutionsEtcToCheckRegistrationRequirements ||
    f.periodForCorrectionOfApplicationDefectsRequestedUnder182Paragraph4

example : rule19ExcludedPeriod ⟨true, false⟩ = true := by decide
example : rule19ExcludedPeriod ⟨false, false⟩ = false := by decide
example : rule19ExcludedPeriod ⟨false, true⟩ = true := by decide

def excludedFromReviewPeriod (f : ReviewPeriodFacts) : Bool :=
  rule19ExcludedPeriod f

example : excludedFromReviewPeriod ⟨false, true⟩ = true := by decide
example : excludedFromReviewPeriod ⟨false, false⟩ = false := by decide

def reviewPeriodWithinTwentyDays (countedReviewDays : Nat) : Bool :=
  decide (countedReviewDays ≤ 20)

example : reviewPeriodWithinTwentyDays 20 = true := by decide
example : reviewPeriodWithinTwentyDays 21 = false := by decide

structure DecisionNoticeFacts where
  isFsc : Bool
  receivedRegistrationApplication : Bool
  reviewedRegistrationApplicationContents : Bool
  decidedWhetherToRegister : Bool
  withinTwentyCountedReviewDaysExcludingRule19Periods : Bool
  notifiedApplicantInWritingOfResultAndReasons : Bool
  withoutDelay : Bool
  deriving Inhabited

def reviewDecisionNoticeDutyMet (f : DecisionNoticeFacts) : Bool :=
  !(f.isFsc && f.receivedRegistrationApplication) ||
    (f.reviewedRegistrationApplicationContents && f.decidedWhetherToRegister && f.withinTwentyCountedReviewDaysExcludingRule19Periods &&
      f.notifiedApplicantInWritingOfResultAndReasons && f.withoutDelay)

example : reviewDecisionNoticeDutyMet ⟨true, true, true, true, true, true, true⟩ = true := by decide
example : reviewDecisionNoticeDutyMet ⟨true, true, true, true, true, true, false⟩ = false := by decide
example : reviewDecisionNoticeDutyMet ⟨true, true, true, true, false, true, true⟩ = false := by decide
example : reviewDecisionNoticeDutyMet ⟨true, false, false, false, false, false, false⟩ = true := by decide

def correctionMayBeRequested (isFsc receivedRegistrationApplication applicationHasDefects : Bool) : Bool :=
  isFsc && receivedRegistrationApplication && applicationHasDefects

example : correctionMayBeRequested true true true = true := by decide
example : correctionMayBeRequested true true false = false := by decide
example : correctionMayBeRequested false true true = false := by decide

structure RefusalFacts where
  isFsc : Bool
  decidingWhetherToRegister : Bool
  registrationApplicationFalselyPrepared : Bool
  correctionRequestedUnderParagraph4 : Bool
  correctionRequestPerformed : Bool
  deriving Inhabited

def registrationRefusalGroundExists (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  !registrationRequirements form requirements || f.registrationApplicationFalselyPrepared ||
    (f.correctionRequestedUnderParagraph4 && !f.correctionRequestPerformed)

example : registrationRefusalGroundExists .trust default default = true := by decide
example : registrationRefusalGroundExists .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } default = false := by decide
example : registrationRefusalGroundExists .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with registrationApplicationFalselyPrepared := true } = true := by decide
example : registrationRefusalGroundExists .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with correctionRequestedUnderParagraph4 := true } = true := by decide
example : registrationRefusalGroundExists .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with correctionRequestedUnderParagraph4 := true, correctionRequestPerformed := true } = false := by decide

def registrationRefusalProhibited (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  f.isFsc && f.decidingWhetherToRegister && !registrationRefusalGroundExists form requirements f

example : registrationRefusalProhibited .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } = true := by decide
example : registrationRefusalProhibited .trust default { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } = false := by decide
example : registrationRefusalProhibited .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } default = false := by decide

def refusalConstraintMet (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) (refusedRegistration : Bool) : Bool :=
  !registrationRefusalProhibited form requirements f || !refusedRegistration

example : refusalConstraintMet .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } false = true := by decide
example : refusalConstraintMet .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } true = false := by decide

structure PublicityFacts where
  isFsc : Bool
  decidedRegistrationUnderParagraph4 : Bool
  enteredNecessaryItemsInFundRegister : Bool
  announcedRegistrationContentsOnWebsiteEtc : Bool
  deriving Inhabited

def registrationPublicityDutyMet (f : PublicityFacts) : Bool :=
  !(f.isFsc && f.decidedRegistrationUnderParagraph4) ||
    (f.enteredNecessaryItemsInFundRegister && f.announcedRegistrationContentsOnWebsiteEtc)

example : registrationPublicityDutyMet ⟨true, true, true, true⟩ = true := by decide
example : registrationPublicityDutyMet ⟨true, true, true, false⟩ = false := by decide
example : registrationPublicityDutyMet ⟨true, true, false, true⟩ = false := by decide
example : registrationPublicityDutyMet ⟨true, false, false, false⟩ = true := by decide

structure ChangeExceptionFacts where
  changedRegisteredMattersPursuantToActAndDecreeAmendments : Bool
  changedRegisteredMattersPursuantToFscOrder : Bool
  changedRegisteredMattersMinorAsDesignatedByFscNotice : Bool
  deriving Inhabited

def decree210Exception (f : ChangeExceptionFacts) : Bool :=
  f.changedRegisteredMattersPursuantToActAndDecreeAmendments ||
    f.changedRegisteredMattersPursuantToFscOrder || f.changedRegisteredMattersMinorAsDesignatedByFscNotice

example : decree210Exception ⟨true, false, false⟩ = true := by decide
example : decree210Exception ⟨false, false, false⟩ = false := by decide
example : decree210Exception ⟨false, true, false⟩ = true := by decide
example : decree210Exception ⟨false, false, true⟩ = true := by decide

structure ChangeRegistrationFacts where
  registeredMattersUnderParagraph1Changed : Bool
  noRiskOfHarmingInvestorProtection : Bool
  exceptionFacts : ChangeExceptionFacts
  deriving Inhabited

def changeRegistrationRequired (r : Registrant) (f : ChangeRegistrationFacts) : Bool :=
  registrationActor r && f.registeredMattersUnderParagraph1Changed &&
    !(f.noRiskOfHarmingInvestorProtection && decree210Exception f.exceptionFacts)

example : changeRegistrationRequired ⟨.trust, true, false⟩ ⟨true, false, ⟨true, false, false⟩⟩ = true := by decide
example : changeRegistrationRequired ⟨.trust, true, false⟩ ⟨true, true, ⟨true, false, false⟩⟩ = false := by decide
example : changeRegistrationRequired ⟨.trust, true, false⟩ ⟨true, true, ⟨false, false, false⟩⟩ = true := by decide
example : changeRegistrationRequired ⟨.trust, false, true⟩ ⟨true, false, ⟨false, false, false⟩⟩ = false := by decide

def changeWithinTwoWeeks (statutorilyCountedElapsedDays : Nat) : Bool :=
  decide (statutorilyCountedElapsedDays ≤ 2 * 7)

example : changeWithinTwoWeeks 14 = true := by decide
example : changeWithinTwoWeeks 15 = false := by decide

def deemedChangeApplicationSubmitted (r : Registrant) (submittedCorrectionStatementUnder122Paragraph1 : Bool) : Bool :=
  registrationActor r && submittedCorrectionStatementUnder122Paragraph1

example : deemedChangeApplicationSubmitted ⟨.trust, true, false⟩ true = true := by decide
example : deemedChangeApplicationSubmitted ⟨.trust, true, false⟩ false = false := by decide
example : deemedChangeApplicationSubmitted ⟨.trust, false, true⟩ true = false := by decide

def deemedChangeRegistered (r : Registrant) (submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffective : Bool) : Bool :=
  deemedChangeApplicationSubmitted r submittedCorrectionStatementUnder122Paragraph1 && correctionStatementEffective

example : deemedChangeRegistered ⟨.trust, true, false⟩ true true = true := by decide
example : deemedChangeRegistered ⟨.trust, true, false⟩ true false = false := by decide
example : deemedChangeRegistered ⟨.trust, false, true⟩ true true = false := by decide

def changeRegistrationDutyMet (r : Registrant) (f : ChangeRegistrationFacts) (registeredChangeWithFscWithinTwoWeeks submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks : Bool) : Bool :=
  !changeRegistrationRequired r f || registeredChangeWithFscWithinTwoWeeks ||
    deemedChangeRegistered r submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks

example : changeRegistrationDutyMet ⟨.trust, true, false⟩ ⟨true, false, ⟨false, false, false⟩⟩ true false false = true := by decide
example : changeRegistrationDutyMet ⟨.trust, true, false⟩ ⟨true, false, ⟨false, false, false⟩⟩ false true false = false := by decide
example : changeRegistrationDutyMet ⟨.trust, true, false⟩ ⟨true, false, ⟨false, false, false⟩⟩ false true true = true := by decide

structure ApplicationEntries where
  fundNameEnteredInRegistrationApplication : Bool
  investmentPurposeAndPolicyAndStrategyEnteredInRegistrationApplication : Bool
  rightsAndInvestmentRiskFactorsEnteredInRegistrationApplication : Bool
  managementCompensationAndSalesFeesAndSalesCompensationAndOtherCostsEnteredInRegistrationApplication : Bool
  contributionDetailsEnteredInRegistrationApplication : Bool
  financialDetailsEnteredInRegistrationApplication : Bool
  collectiveInvestmentManagerDetailsEnteredInRegistrationApplication : Bool
  promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication : Bool
  investmentManagementPersonnelDetailsEnteredInRegistrationApplication : Bool
  fundAssetManagementDetailsEnteredInRegistrationApplication : Bool
  fundSecuritiesSaleAndRedemptionDetailsEnteredInRegistrationApplication : Bool
  fundAssetValuationAndDisclosureEtcEnteredInRegistrationApplication : Bool
  profitLossDistributionAndTaxationEnteredInRegistrationApplication : Bool
  trusteeDetailsEnteredInRegistrationApplication : Bool
  hasGeneralAdministrator : Bool
  generalAdministratorDetailsEnteredInRegistrationApplication : Bool
  hasArticle42Delegation : Bool
  article42DelegationDetailsEnteredInRegistrationApplication : Bool
  additionalItemsDesignatedByFscNoticeEntered : Bool
  deriving Inhabited

def contributionEntryMet (form : FundForm) (contributionDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  form == .trust || contributionDetailsEnteredInRegistrationApplication

example : contributionEntryMet .trust false = true := by decide
example : contributionEntryMet .company false = false := by decide
example : contributionEntryMet .company true = true := by decide

def managerEntryMet (form : FundForm) (managerDetailsEntered promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  managerDetailsEntered && (form != .company || promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication)

example : managerEntryMet .trust true false = true := by decide
example : managerEntryMet .company true false = false := by decide
example : managerEntryMet .company true true = true := by decide
example : managerEntryMet .trust false true = false := by decide

def trusteeAndAdministratorEntryMet (trusteeDetailsEnteredInRegistrationApplication hasGeneralAdministrator generalAdministratorDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  trusteeDetailsEnteredInRegistrationApplication && (!hasGeneralAdministrator || generalAdministratorDetailsEnteredInRegistrationApplication)

example : trusteeAndAdministratorEntryMet true false false = true := by decide
example : trusteeAndAdministratorEntryMet true true false = false := by decide
example : trusteeAndAdministratorEntryMet true true true = true := by decide
example : trusteeAndAdministratorEntryMet false false false = false := by decide

def delegationEntryMet (hasArticle42Delegation article42DelegationDetailsEnteredInRegistrationApplication : Bool) : Bool :=
  !hasArticle42Delegation || article42DelegationDetailsEnteredInRegistrationApplication

example : delegationEntryMet false false = true := by decide
example : delegationEntryMet true false = false := by decide
example : delegationEntryMet true true = true := by decide

def applicationEntriesComplete (form : FundForm) (f : ApplicationEntries) : Bool :=
  f.fundNameEnteredInRegistrationApplication && f.investmentPurposeAndPolicyAndStrategyEnteredInRegistrationApplication &&
    f.rightsAndInvestmentRiskFactorsEnteredInRegistrationApplication && f.managementCompensationAndSalesFeesAndSalesCompensationAndOtherCostsEnteredInRegistrationApplication &&
    contributionEntryMet form f.contributionDetailsEnteredInRegistrationApplication && f.financialDetailsEnteredInRegistrationApplication &&
    managerEntryMet form f.collectiveInvestmentManagerDetailsEnteredInRegistrationApplication f.promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication &&
    f.investmentManagementPersonnelDetailsEnteredInRegistrationApplication && f.fundAssetManagementDetailsEnteredInRegistrationApplication &&
    f.fundSecuritiesSaleAndRedemptionDetailsEnteredInRegistrationApplication && f.fundAssetValuationAndDisclosureEtcEnteredInRegistrationApplication &&
    f.profitLossDistributionAndTaxationEnteredInRegistrationApplication &&
    trusteeAndAdministratorEntryMet f.trusteeDetailsEnteredInRegistrationApplication f.hasGeneralAdministrator f.generalAdministratorDetailsEnteredInRegistrationApplication &&
    delegationEntryMet f.hasArticle42Delegation f.article42DelegationDetailsEnteredInRegistrationApplication && f.additionalItemsDesignatedByFscNoticeEntered

example : applicationEntriesComplete .company ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : applicationEntriesComplete .company default = false := by decide
example : applicationEntriesComplete .company { (⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ : ApplicationEntries) with fundNameEnteredInRegistrationApplication := false } = false := by decide
example : applicationEntriesComplete .trust { (⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ : ApplicationEntries) with contributionDetailsEnteredInRegistrationApplication := false, promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication := false, hasGeneralAdministrator := false, generalAdministratorDetailsEnteredInRegistrationApplication := false, hasArticle42Delegation := false, article42DelegationDetailsEnteredInRegistrationApplication := false } = true := by decide

structure AttachmentFacts where
  fundRulesIncludingAnnexesAttachedToRegistrationApplication : Bool
  formationCanBeVerifiedByCorporateRegistryCertificate : Bool
  documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication : Bool
  proofOfContributionPaymentAttachedToRegistrationApplication : Bool
  managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication : Bool
  trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication : Bool
  sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear : Bool
  hasGeneralAdministratorDelegationContract : Bool
  generalAdministratorDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication : Bool
  sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear : Bool
  hasArticle42DelegateContract : Bool
  article42DelegateContractCopyIncludingAnnexesAttached : Bool
  applicablePlanDocumentUnder209AttachedToRegistrationApplication : Bool
  additionalDocumentsDesignatedByFscNoticeAttached : Bool
  deriving Inhabited

def formationProofAttachmentMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  form == .trust || form == .limitedPartnership || form == .anonymousPartnership ||
    f.formationCanBeVerifiedByCorporateRegistryCertificate || f.documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication

example : formationProofAttachmentMet .limitedPartnership default = true := by decide
example : formationProofAttachmentMet .company default = false := by decide
example : formationProofAttachmentMet .company { (default : AttachmentFacts) with formationCanBeVerifiedByCorporateRegistryCertificate := true } = true := by decide
example : formationProofAttachmentMet .company { (default : AttachmentFacts) with documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication := true } = true := by decide

def contributionPaymentProofMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  form == .trust || f.proofOfContributionPaymentAttachedToRegistrationApplication

example : contributionPaymentProofMet .trust default = true := by decide
example : contributionPaymentProofMet .company default = false := by decide
example : contributionPaymentProofMet .company { (default : AttachmentFacts) with proofOfContributionPaymentAttachedToRegistrationApplication := true } = true := by decide

def managerContractAttachmentMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  form == .trust || form == .anonymousPartnership || f.managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication

example : managerContractAttachmentMet .anonymousPartnership default = true := by decide
example : managerContractAttachmentMet .company default = false := by decide
example : managerContractAttachmentMet .company { (default : AttachmentFacts) with managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true } = true := by decide

def trusteeContractAttachmentMet (f : AttachmentFacts) : Bool :=
  f.trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ||
    f.sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear

example : trusteeContractAttachmentMet { (default : AttachmentFacts) with sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear := true } = true := by decide
example : trusteeContractAttachmentMet default = false := by decide
example : trusteeContractAttachmentMet { (default : AttachmentFacts) with trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true } = true := by decide

def administratorContractAttachmentMet (f : AttachmentFacts) : Bool :=
  !f.hasGeneralAdministratorDelegationContract || f.generalAdministratorDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ||
    f.sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear

example : administratorContractAttachmentMet default = true := by decide
example : administratorContractAttachmentMet { (default : AttachmentFacts) with hasGeneralAdministratorDelegationContract := true } = false := by decide
example : administratorContractAttachmentMet { (default : AttachmentFacts) with hasGeneralAdministratorDelegationContract := true, sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear := true } = true := by decide

def delegateContractAttachmentMet (f : AttachmentFacts) : Bool :=
  !f.hasArticle42DelegateContract || f.article42DelegateContractCopyIncludingAnnexesAttached

example : delegateContractAttachmentMet default = true := by decide
example : delegateContractAttachmentMet { (default : AttachmentFacts) with hasArticle42DelegateContract := true } = false := by decide
example : delegateContractAttachmentMet { (default : AttachmentFacts) with hasArticle42DelegateContract := true, article42DelegateContractCopyIncludingAnnexesAttached := true } = true := by decide

def delegationContractAttachmentsMet (form : FundForm) (f : AttachmentFacts) : Bool :=
  managerContractAttachmentMet form f && trusteeContractAttachmentMet f &&
    administratorContractAttachmentMet f && delegateContractAttachmentMet f

example : delegationContractAttachmentsMet .trust { (default : AttachmentFacts) with trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true } = true := by decide
example : delegationContractAttachmentsMet .trust default = false := by decide
example : delegationContractAttachmentsMet .company { (default : AttachmentFacts) with trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true } = false := by decide

def planRequiredUnder209 (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) : Bool :=
  form == .trust || !foreignFundRegisteredUnderAct279Paragraph2Item1

example : planRequiredUnder209 .trust true = true := by decide
example : planRequiredUnder209 .company true = false := by decide
example : planRequiredUnder209 .company false = true := by decide
example : planRequiredUnder209 .limitedPartnership true = false := by decide

def planAttachmentRequirementMet (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (f : AttachmentFacts) : Bool :=
  !planRequiredUnder209 form foreignFundRegisteredUnderAct279Paragraph2Item1 || f.applicablePlanDocumentUnder209AttachedToRegistrationApplication

example : planAttachmentRequirementMet .company true default = true := by decide
example : planAttachmentRequirementMet .trust true default = false := by decide
example : planAttachmentRequirementMet .company false { (default : AttachmentFacts) with applicablePlanDocumentUnder209AttachedToRegistrationApplication := true } = true := by decide

def applicationAttachmentsComplete (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (f : AttachmentFacts) : Bool :=
  f.fundRulesIncludingAnnexesAttachedToRegistrationApplication && formationProofAttachmentMet form f &&
    contributionPaymentProofMet form f && delegationContractAttachmentsMet form f &&
    planAttachmentRequirementMet form foreignFundRegisteredUnderAct279Paragraph2Item1 f && f.additionalDocumentsDesignatedByFscNoticeAttached

example : applicationAttachmentsComplete .company false { (default : AttachmentFacts) with fundRulesIncludingAnnexesAttachedToRegistrationApplication := true, formationCanBeVerifiedByCorporateRegistryCertificate := true, proofOfContributionPaymentAttachedToRegistrationApplication := true, managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true, trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true, applicablePlanDocumentUnder209AttachedToRegistrationApplication := true, additionalDocumentsDesignatedByFscNoticeAttached := true } = true := by decide
example : applicationAttachmentsComplete .company false default = false := by decide

def registryCertificateCheckDutyMet (isFsc registrationApplicationUnderParagraph1 checkedCorporateRegistryCertificateViaAdministrativeInformationSharing : Bool) : Bool :=
  !(isFsc && registrationApplicationUnderParagraph1) || checkedCorporateRegistryCertificateViaAdministrativeInformationSharing

example : registryCertificateCheckDutyMet true true true = true := by decide
example : registryCertificateCheckDutyMet true true false = false := by decide
example : registryCertificateCheckDutyMet false true false = true := by decide

structure ChangeApplicationDocuments where
  changeReasonsAndDetailsEnteredInChangeRegistrationApplicationByFscNoticeMethod : Bool
  documentsProvingChangeDetailsAttached : Bool
  deriving Inhabited

def changeApplicationDocumentsComplete (f : ChangeApplicationDocuments) : Bool :=
  f.changeReasonsAndDetailsEnteredInChangeRegistrationApplicationByFscNoticeMethod && f.documentsProvingChangeDetailsAttached

example : changeApplicationDocumentsComplete ⟨true, true⟩ = true := by decide
example : changeApplicationDocumentsComplete ⟨true, false⟩ = false := by decide
example : changeApplicationDocumentsComplete ⟨false, true⟩ = false := by decide

structure ReviewProcedureFacts where
  isFsc : Bool
  registrationOrChangeRegistrationApplication : Bool
  registrationOrChangeRegistrationApplicationContentsFactsVerified : Bool
  registrationOrChangeRegistrationRequirementsReviewed : Bool
  deriving Inhabited

def decree211ReviewDutyMet (f : ReviewProcedureFacts) : Bool :=
  !(f.isFsc && f.registrationOrChangeRegistrationApplication) ||
    (f.registrationOrChangeRegistrationApplicationContentsFactsVerified && f.registrationOrChangeRegistrationRequirementsReviewed)

example : decree211ReviewDutyMet ⟨true, true, true, true⟩ = true := by decide
example : decree211ReviewDutyMet ⟨true, true, true, false⟩ = false := by decide
example : decree211ReviewDutyMet ⟨true, true, false, true⟩ = false := by decide
example : decree211ReviewDutyMet ⟨true, false, false, false⟩ = true := by decide

def reviewedRequirementsResult (form : FundForm) (requirements : RegistrationRequirementsFacts) : Bool :=
  registrationRequirements form requirements

example : reviewedRequirementsResult .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } = true := by decide
example : reviewedRequirementsResult .trust default = false := by decide

def registrationApplicationFormComplete (form : FundForm) (foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool) (entries : ApplicationEntries) (attachments : AttachmentFacts) : Bool :=
  applicationEntriesComplete form entries && applicationAttachmentsComplete form foreignFundRegisteredUnderAct279Paragraph2Item1 attachments

example : registrationApplicationFormComplete .company false ⟨true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true, true⟩ { (default : AttachmentFacts) with fundRulesIncludingAnnexesAttachedToRegistrationApplication := true, formationCanBeVerifiedByCorporateRegistryCertificate := true, proofOfContributionPaymentAttachedToRegistrationApplication := true, managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true, trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication := true, applicablePlanDocumentUnder209AttachedToRegistrationApplication := true, additionalDocumentsDesignatedByFscNoticeAttached := true } = true := by decide
example : registrationApplicationFormComplete .company false default default = false := by decide

def changeRegistrationApplicationFormComplete (f : ChangeApplicationDocuments) : Bool :=
  changeApplicationDocumentsComplete f

example : changeRegistrationApplicationFormComplete ⟨true, true⟩ = true := by decide
example : changeRegistrationApplicationFormComplete ⟨false, true⟩ = false := by decide

def registrationReviewProcedureMet (f : ReviewProcedureFacts) : Bool :=
  decree211ReviewDutyMet f

example : registrationReviewProcedureMet ⟨true, true, true, true⟩ = true := by decide
example : registrationReviewProcedureMet ⟨true, true, false, true⟩ = false := by decide

def changeRegistrationRequirements (form : FundForm) (f : RegistrationRequirementsFacts) : Bool :=
  registrationRequirements form f

example : changeRegistrationRequirements .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } = true := by decide
example : changeRegistrationRequirements .trust default = false := by decide

def changeRegistrationSubmissionDutyMet (r : Registrant) (intendsToRegisterChange submittedChangeApplicationToFsc submittedCorrectionStatementUnder122Paragraph1 : Bool) : Bool :=
  registrationApplicationSubmissionMet r intendsToRegisterChange
    (submittedChangeApplicationToFsc || deemedChangeApplicationSubmitted r submittedCorrectionStatementUnder122Paragraph1)

example : changeRegistrationSubmissionDutyMet ⟨.trust, true, false⟩ true false true = true := by decide
example : changeRegistrationSubmissionDutyMet ⟨.trust, true, false⟩ true false false = false := by decide
example : changeRegistrationSubmissionDutyMet ⟨.trust, true, false⟩ true true false = true := by decide

def changeRegistrationReviewDecisionNoticeDutyMet (f : DecisionNoticeFacts) : Bool :=
  reviewDecisionNoticeDutyMet f

example : changeRegistrationReviewDecisionNoticeDutyMet ⟨true, true, true, true, true, true, true⟩ = true := by decide
example : changeRegistrationReviewDecisionNoticeDutyMet ⟨true, true, true, true, true, true, false⟩ = false := by decide

def changeRegistrationCorrectionMayBeRequested (isFsc receivedChangeRegistrationApplication applicationHasDefects : Bool) : Bool :=
  correctionMayBeRequested isFsc receivedChangeRegistrationApplication applicationHasDefects

example : changeRegistrationCorrectionMayBeRequested true true true = true := by decide
example : changeRegistrationCorrectionMayBeRequested true true false = false := by decide

def changeRegistrationReviewPeriodExcluded (f : ReviewPeriodFacts) : Bool :=
  excludedFromReviewPeriod f

example : changeRegistrationReviewPeriodExcluded ⟨false, true⟩ = true := by decide
example : changeRegistrationReviewPeriodExcluded ⟨false, false⟩ = false := by decide

def changeRegistrationRefusalProhibited (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) : Bool :=
  registrationRefusalProhibited form requirements f

example : changeRegistrationRefusalProhibited .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } = true := by decide
example : changeRegistrationRefusalProhibited .trust default { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } = false := by decide

def changeRegistrationRefusalConstraintMet (form : FundForm) (requirements : RegistrationRequirementsFacts) (f : RefusalFacts) (refusedChangeRegistration : Bool) : Bool :=
  refusalConstraintMet form requirements f refusedChangeRegistration

example : changeRegistrationRefusalConstraintMet .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } false = true := by decide
example : changeRegistrationRefusalConstraintMet .trust { (default : RegistrationRequirementsFacts) with fundLawfullySetUpOrEstablishedUnderAct := true, decree := { (default : Decree209Facts) with purchasePlan := ⟨true, true⟩, ratio := ⟨false, false, true⟩ } } { (default : RefusalFacts) with isFsc := true, decidingWhetherToRegister := true } true = false := by decide

def changeRegistrationPublicityDutyMet (f : PublicityFacts) : Bool :=
  registrationPublicityDutyMet f

example : changeRegistrationPublicityDutyMet ⟨true, true, true, true⟩ = true := by decide
example : changeRegistrationPublicityDutyMet ⟨true, true, false, true⟩ = false := by decide

end KR.Act_010513.Art_182
