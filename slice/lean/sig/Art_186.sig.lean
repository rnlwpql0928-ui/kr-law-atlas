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

-- nodes: KR:act:010513:20261209#186-1 KR:act:010513:20261209#186-1-1 KR:act:010513:20261209#186-1-2 KR:act:010513:20261209#186-1-3
def acquisitionException (f : OwnSecurityFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#186-1
def ownSecurityRestrictionSatisfied (f : OwnSecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#213-0
def disposalWithinOneMonth (elapsedCalendarMonthsRoundedUp : Nat) : Bool :=
  BODY

structure DisposalFacts where
  cancelledOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRight : Bool
  soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentDealer : Bool
  soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentBroker : Bool
  disposedWithinOneMonthOfAcquisitionUnderArticle186Para1Item1FirstSentence : Bool

-- nodes: KR:decree:010817:20261209#213-0 KR:decree:010817:20261209#213-0-1 KR:decree:010817:20261209#213-0-2
def decreeDisposalRequirements (f : DisposalFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#186-1-1
def disposalDutyRequired (f : OwnSecurityFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#186-1-1
def disposalDutySatisfied (f : OwnSecurityFacts) (d : DisposalFacts) : Bool :=
  BODY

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

-- nodes: KR:act:010513:20261209#186-2
def incorporatedDutiesSatisfied (f : IncorporatedDutyFacts) : Bool :=
  BODY

end KR.Act_010513.Art_186
