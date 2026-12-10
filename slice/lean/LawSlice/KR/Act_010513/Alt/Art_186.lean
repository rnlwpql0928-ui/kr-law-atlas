-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 2묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_186

namespace KR.Act_010513.Art_186.Alt

open LawSlice
open KR.Act_010513.Art_186

def acquisitionException (f : OwnSecurityFacts) : Bool :=
  f.necessaryForExerciseOfRightSuchAsEnforcingSecurityRight ||
  f.redemptionOfItsFundSecuritiesUnderArticle235 ||
  f.purchaseOfSharesUnderArticle201Para4

def ownSecurityRestrictionSatisfied (f : OwnSecurityFacts) : Bool :=
  if f.investmentCompanyEtc && f.forOwnAccount && f.fundSecuritiesIssuedByItself then
    (!f.acquires || acquisitionException f) && !f.receivesForPurposeOfPledge
  else
    true

def disposalWithinOneMonth (elapsedCalendarMonthsRoundedUp : Nat) : Bool :=
  decide (elapsedCalendarMonthsRoundedUp ≤ 1)

def decreeDisposalRequirements (f : DisposalFacts) : Bool :=
  f.disposedWithinOneMonthOfAcquisitionUnderArticle186Para1Item1FirstSentence &&
  (f.cancelledOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRight ||
   f.soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentDealer ||
   f.soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentBroker)

def disposalDutyRequired (f : OwnSecurityFacts) : Bool :=
  f.investmentCompanyEtc &&
    f.forOwnAccount &&
    f.fundSecuritiesIssuedByItself &&
    f.acquires &&
    f.necessaryForExerciseOfRightSuchAsEnforcingSecurityRight

def disposalDutySatisfied (f : OwnSecurityFacts) (d : DisposalFacts) : Bool :=
  if disposalDutyRequired f then
    decreeDisposalRequirements d
  else
    true

def incorporatedDutiesSatisfied (f : IncorporatedDutyFacts) : Bool :=
  if f.investmentCompanyEtc then
    (if f.votingRightsEntrustedToFundManager then
      f.article87AppliedWithEntrustedManagerAsPrimarySubjectAndInvestmentCompanyEtcAsGenericReference
    else
      f.article87AppliedWithInvestmentCompanyEtcAsPrimarySubjectAndGenericReference) &&
      f.article89Para1AppliedToInvestmentCompanyEtc &&
      f.article89OtherParagraphsAppliedToInvestmentCompanyEtc &&
      f.article90AppliedToInvestmentCompanyEtc &&
      f.article91AppliedToInvestmentCompanyEtcIncludingDealerAndBrokerThatSoldThoseFundSecuritiesAndCompanyAsGenericReference &&
      f.article92AppliedToInvestmentCompanyEtc
  else
    true

end KR.Act_010513.Art_186.Alt
