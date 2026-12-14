-- 나 쪽(DeepSeek V4.1 Flash 1017 xhigh)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 1묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_201

namespace KR.Act_010513.Art_201.Alt

open LawSlice
open KR.Act_010513.Art_201

def shareholdersMeetingConvenerSatisfied (f : ShareholdersMeetingConveningFacts) : Bool :=
  !f.investmentCompanyShareholdersMeetingConvened || f.convenedByBoardOfDirectors

def majorityOfAttendingShareholdersVotingRightsThreshold (affirmativeVotingRights attendingShareholdersVotingRights : Nat) : Bool :=
  decide (attendingShareholdersVotingRights < affirmativeVotingRights * 2)

def quarterOfTotalIssuedSharesThreshold (affirmativeShares totalIssuedShares : Nat) : Bool :=
  decide (totalIssuedShares ≤ affirmativeShares * 4)

def fifthOfTotalIssuedSharesThreshold (affirmativeShares totalIssuedShares : Nat) : Bool :=
  decide (totalIssuedShares ≤ affirmativeShares * 5)

def shareholdersMeetingResolutionAdopted (f : ShareholdersMeetingResolutionFacts) : Bool :=
  if f.resolutionMatterPrescribedInCollectiveInvestmentRules && !f.resolutionMatterPrescribedInThisAct then
    f.affirmativeVotesMajorityOfAttendingShareholdersVotingRights && f.affirmativeSharesAtLeastFifthOfTotalIssuedShares
  else
    f.affirmativeVotesMajorityOfAttendingShareholdersVotingRights && f.affirmativeSharesAtLeastQuarterOfTotalIssuedShares

def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  !f.investmentCompanyShareholdersMeeting ||
    (f.article190Para1SatisfiedWithSubstitutedTerms &&
      f.article190Para3SatisfiedWithSubstitutedTerms &&
      f.article190Para6To9SatisfiedWithSubstitutedTermsAndPara8Para5ReadAsPara2)

def incorporatedArticle191Satisfied (f : IncorporatedArticle191Facts) : Bool :=
  !f.shareholderOpposingInvestmentCompanyArticlesAmendmentUnderArticle195Para1ProvisoOrMergerUnderArticle204Para2 ||
    f.article191SatisfiedWithSubstitutedTerms

end KR.Act_010513.Art_201.Alt
