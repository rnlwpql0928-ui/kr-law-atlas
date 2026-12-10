/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=186 block_sha256=2f2513875bb40a39b6c4e1cc5371bb0e3a984f8176990d8c0f520aff793b2f1a
@source law_id=010817 mst=292487 ef_yd=20261209 article=213 block_sha256=2ce217c777e294f6ccbe3c5f0ff4389495972f66bd27f4c6c692b776d42c1cd9
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_186

structure OwnSecurityFacts where
  investmentCompanyEtc : Bool
  forOwnAccount : Bool
  fundSecuritiesIssuedByItself : Bool
  acquires : Bool
  receivesForPurposeOfPledge : Bool
  necessaryForExerciseOfRightSuchAsEnforcingSecurityRight : Bool
  redemptionOfItsFundSecuritiesUnderArticle235 : Bool
  purchaseOfSharesUnderArticle201Para4 : Bool

def acquisitionException (f : OwnSecurityFacts) : Bool :=
  f.necessaryForExerciseOfRightSuchAsEnforcingSecurityRight ||
  f.redemptionOfItsFundSecuritiesUnderArticle235 || f.purchaseOfSharesUnderArticle201Para4
example : acquisitionException ⟨true, true, true, true, false, true, false, false⟩ = true := by decide
example : acquisitionException ⟨true, true, true, true, false, false, false, true⟩ = true := by decide
example : acquisitionException ⟨true, true, true, true, false, false, false, false⟩ = false := by decide

def ownSecurityRestrictionSatisfied (f : OwnSecurityFacts) : Bool :=
  !(f.investmentCompanyEtc && f.forOwnAccount && f.fundSecuritiesIssuedByItself) ||
  (!f.receivesForPurposeOfPledge && (!f.acquires || acquisitionException f))
example : ownSecurityRestrictionSatisfied ⟨true, true, true, true, false, true, false, false⟩ = true := by decide
example : ownSecurityRestrictionSatisfied ⟨true, true, true, true, true, true, false, false⟩ = false := by decide
example : ownSecurityRestrictionSatisfied ⟨true, true, true, true, false, false, false, false⟩ = false := by decide
example : ownSecurityRestrictionSatisfied ⟨true, true, true, false, true, false, true, false⟩ = false := by decide

def disposalWithinOneMonth (elapsedCalendarMonthsRoundedUp : Nat) : Bool :=
  decide (elapsedCalendarMonthsRoundedUp ≤ 1)
example : disposalWithinOneMonth 1 = true := by decide
example : disposalWithinOneMonth 2 = false := by decide

structure DisposalFacts where
  cancelledOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRight : Bool
  soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentDealer : Bool
  soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentBroker : Bool
  disposedWithinOneMonthOfAcquisitionUnderArticle186Para1Item1FirstSentence : Bool

def decreeDisposalRequirements (f : DisposalFacts) : Bool :=
  f.disposedWithinOneMonthOfAcquisitionUnderArticle186Para1Item1FirstSentence &&
  (f.cancelledOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRight || f.soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentDealer ||
   f.soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentBroker)
example : decreeDisposalRequirements ⟨true, false, false, true⟩ = true := by decide
example : decreeDisposalRequirements ⟨false, false, true, true⟩ = true := by decide
example : decreeDisposalRequirements ⟨true, false, false, false⟩ = false := by decide
example : decreeDisposalRequirements ⟨false, false, false, true⟩ = false := by decide

def disposalDutyRequired (f : OwnSecurityFacts) : Bool :=
  f.investmentCompanyEtc && f.forOwnAccount && f.fundSecuritiesIssuedByItself &&
  f.acquires && f.necessaryForExerciseOfRightSuchAsEnforcingSecurityRight
example : disposalDutyRequired ⟨true, true, true, true, false, true, false, false⟩ = true := by decide
example : disposalDutyRequired ⟨true, true, true, true, false, false, true, false⟩ = false := by decide

def disposalDutySatisfied (f : OwnSecurityFacts) (d : DisposalFacts) : Bool :=
  !disposalDutyRequired f || decreeDisposalRequirements d
example : disposalDutySatisfied ⟨true, true, true, true, false, true, false, false⟩ ⟨true, false, false, true⟩ = true := by decide
example : disposalDutySatisfied ⟨true, true, true, true, false, true, false, false⟩ ⟨false, false, false, true⟩ = false := by decide

structure IncorporatedDutyFacts where
  investmentCompanyEtc : Bool
  votingRightsEntrustedToFundManager : Bool
  article87AppliedWithInvestmentCompanyEtcAsPrimarySubjectAndGenericReference : Bool
  article87AppliedWithEntrustedManagerAsPrimarySubjectAndInvestmentCompanyEtcAsGenericReference : Bool
  article89Para1AppliedToInvestmentCompanyEtc : Bool
  article89OtherParagraphsAppliedToInvestmentCompanyEtc : Bool
  article90AppliedToInvestmentCompanyEtc : Bool
  article91AppliedToInvestmentCompanyEtcIncludingDealerAndBrokerThatSoldThoseFundSecuritiesAndCompanyAsGenericReference : Bool
  article92AppliedToInvestmentCompanyEtc : Bool

def incorporatedDutiesSatisfied (f : IncorporatedDutyFacts) : Bool :=
  !f.investmentCompanyEtc ||
  ((if f.votingRightsEntrustedToFundManager then
      f.article87AppliedWithEntrustedManagerAsPrimarySubjectAndInvestmentCompanyEtcAsGenericReference
    else f.article87AppliedWithInvestmentCompanyEtcAsPrimarySubjectAndGenericReference) &&
   f.article89Para1AppliedToInvestmentCompanyEtc && f.article89OtherParagraphsAppliedToInvestmentCompanyEtc &&
   f.article90AppliedToInvestmentCompanyEtc &&
   f.article91AppliedToInvestmentCompanyEtcIncludingDealerAndBrokerThatSoldThoseFundSecuritiesAndCompanyAsGenericReference &&
   f.article92AppliedToInvestmentCompanyEtc)
example : incorporatedDutiesSatisfied ⟨true, true, false, true, true, true, true, true, true⟩ = true := by decide
example : incorporatedDutiesSatisfied ⟨true, true, true, false, true, true, true, true, true⟩ = false := by decide
example : incorporatedDutiesSatisfied ⟨true, false, true, false, true, true, true, false, true⟩ = false := by decide

end KR.Act_010513.Art_186
