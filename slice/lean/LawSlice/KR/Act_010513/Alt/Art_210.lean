-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_210

namespace KR.Act_010513.Art_210.Alt

open LawSlice
open KR.Act_010513.Art_210

def meetingConveningSatisfied (f : MeetingConveningFacts) : Bool :=
  !f.generalMeetingOfMembersOfInvestmentLlcConvened || f.convenedByCorporateDirector

def majorityOfVotingRightsOfAttendingMembers (affirmativeVotingRights votingRightsOfAttendingMembers : Nat) : Bool :=
  decide (votingRightsOfAttendingMembers < affirmativeVotingRights * 2)

def atLeastOneQuarterOfTotalIssuedEquitySecurities (affirmativeNumber totalIssuedEquitySecurities : Nat) : Bool :=
  decide (totalIssuedEquitySecurities ≤ affirmativeNumber * 4)

def atLeastOneFifthOfTotalIssuedEquitySecurities (affirmativeNumber totalIssuedEquitySecurities : Nat) : Bool :=
  decide (totalIssuedEquitySecurities ≤ affirmativeNumber * 5)

def statutoryMatterResolutionAdopted (f : ResolutionFacts) : Bool :=
  f.affirmativeMajorityOfVotingRightsOfAttendingMembers &&
    f.affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities

def articlesMatterResolutionPermitted (f : ResolutionFacts) : Bool :=
  f.matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct &&
    f.affirmativeMajorityOfVotingRightsOfAttendingMembers &&
      f.affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities

def resolutionAdopted (f : ResolutionFacts) : Bool :=
  statutoryMatterResolutionAdopted f || articlesMatterResolutionPermitted f

def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  !f.generalMeetingOfMembersOfInvestmentLlc ||
    f.article190Paras1And3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLlcWithSubstitutedTerms

end KR.Act_010513.Art_210.Alt
