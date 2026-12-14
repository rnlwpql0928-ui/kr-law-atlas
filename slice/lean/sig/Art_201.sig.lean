import LawSlice.Basic

namespace KR.Act_010513.Art_201

structure ShareholdersMeetingConveningFacts where
  investmentCompanyShareholdersMeetingConvened : Bool
  convenedByBoardOfDirectors : Bool

-- nodes: KR:act:010513:20261209#201-1
def shareholdersMeetingConvenerSatisfied (f : ShareholdersMeetingConveningFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#201-2
def majorityOfAttendingShareholdersVotingRightsThreshold (affirmativeVotingRights attendingShareholdersVotingRights : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#201-2
def quarterOfTotalIssuedSharesThreshold (affirmativeShares totalIssuedShares : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#201-2
def fifthOfTotalIssuedSharesThreshold (affirmativeShares totalIssuedShares : Nat) : Bool :=
  BODY

structure ShareholdersMeetingResolutionFacts where
  resolutionMatterPrescribedInThisAct : Bool
  resolutionMatterPrescribedInCollectiveInvestmentRules : Bool
  affirmativeVotesMajorityOfAttendingShareholdersVotingRights : Bool
  affirmativeSharesAtLeastQuarterOfTotalIssuedShares : Bool
  affirmativeSharesAtLeastFifthOfTotalIssuedShares : Bool

-- nodes: KR:act:010513:20261209#201-2
def shareholdersMeetingResolutionAdopted (f : ShareholdersMeetingResolutionFacts) : Bool :=
  BODY

structure IncorporatedArticle190Facts where
  investmentCompanyShareholdersMeeting : Bool
  article190Para1SatisfiedWithSubstitutedTerms : Bool
  article190Para3SatisfiedWithSubstitutedTerms : Bool
  article190Para6To9SatisfiedWithSubstitutedTermsAndPara8Para5ReadAsPara2 : Bool

-- nodes: KR:act:010513:20261209#201-3
def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  BODY

structure IncorporatedArticle191Facts where
  shareholderOpposingInvestmentCompanyArticlesAmendmentUnderArticle195Para1ProvisoOrMergerUnderArticle204Para2 : Bool
  article191SatisfiedWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#201-4
def incorporatedArticle191Satisfied (f : IncorporatedArticle191Facts) : Bool :=
  BODY

end KR.Act_010513.Art_201
