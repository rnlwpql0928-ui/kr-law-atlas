import LawSlice.Basic

namespace KR.Act_010513.Art_210

structure MeetingConveningFacts where
  generalMeetingOfMembersOfInvestmentLlcConvened : Bool
  convenedByCorporateDirector : Bool

-- nodes: KR:act:010513:20261209#210-1
def meetingConveningSatisfied (f : MeetingConveningFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#210-2
def majorityOfVotingRightsOfAttendingMembers (affirmativeVotingRights votingRightsOfAttendingMembers : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#210-2
def atLeastOneQuarterOfTotalIssuedEquitySecurities (affirmativeNumber totalIssuedEquitySecurities : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#210-2
def atLeastOneFifthOfTotalIssuedEquitySecurities (affirmativeNumber totalIssuedEquitySecurities : Nat) : Bool :=
  BODY

structure ResolutionFacts where
  matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct : Bool
  affirmativeMajorityOfVotingRightsOfAttendingMembers : Bool
  affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities : Bool
  affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities : Bool

-- nodes: KR:act:010513:20261209#210-2
def statutoryMatterResolutionAdopted (f : ResolutionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#210-2
def articlesMatterResolutionPermitted (f : ResolutionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#210-2
def resolutionAdopted (f : ResolutionFacts) : Bool :=
  BODY

structure IncorporatedArticle190Facts where
  generalMeetingOfMembersOfInvestmentLlc : Bool
  article190Paras1And3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLlcWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#210-3
def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  BODY

end KR.Act_010513.Art_210
