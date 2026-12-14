/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=201 block_sha256=85248d7195be07153973e07201a586b9d3f450a36fbc056b0d98c7a80802a202
법 제201조: 주주총회 소집, 결의 요건, 제190조ㆍ제191조 준용.
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_201

-- nodes: KR:act:010513:20261209#201-1
structure ShareholdersMeetingConveningFacts where
  investmentCompanyShareholdersMeetingConvened : Bool
  convenedByBoardOfDirectors : Bool

-- nodes: KR:act:010513:20261209#201-1
def shareholdersMeetingConvenerSatisfied (f : ShareholdersMeetingConveningFacts) : Bool :=
  !f.investmentCompanyShareholdersMeetingConvened || f.convenedByBoardOfDirectors

example : shareholdersMeetingConvenerSatisfied ⟨true, true⟩ = true := by decide
example : shareholdersMeetingConvenerSatisfied ⟨false, false⟩ = true := by decide
example : shareholdersMeetingConvenerSatisfied ⟨true, false⟩ = false := by decide

-- nodes: KR:act:010513:20261209#201-2
def majorityOfAttendingShareholdersVotingRightsThreshold (affirmativeVotingRights attendingShareholdersVotingRights : Nat) : Bool :=
  decide (affirmativeVotingRights * 2 > attendingShareholdersVotingRights)

example : majorityOfAttendingShareholdersVotingRightsThreshold 51 100 = true := by decide
example : majorityOfAttendingShareholdersVotingRightsThreshold 50 100 = false := by decide

-- nodes: KR:act:010513:20261209#201-2
def quarterOfTotalIssuedSharesThreshold (affirmativeShares totalIssuedShares : Nat) : Bool :=
  decide (0 < totalIssuedShares ∧ affirmativeShares * 4 ≥ totalIssuedShares)

example : quarterOfTotalIssuedSharesThreshold 25 100 = true := by decide
example : quarterOfTotalIssuedSharesThreshold 24 100 = false := by decide
example : quarterOfTotalIssuedSharesThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#201-2
def fifthOfTotalIssuedSharesThreshold (affirmativeShares totalIssuedShares : Nat) : Bool :=
  decide (0 < totalIssuedShares ∧ affirmativeShares * 5 ≥ totalIssuedShares)

example : fifthOfTotalIssuedSharesThreshold 20 100 = true := by decide
example : fifthOfTotalIssuedSharesThreshold 19 100 = false := by decide
example : fifthOfTotalIssuedSharesThreshold 0 0 = false := by decide

-- nodes: KR:act:010513:20261209#201-2
structure ShareholdersMeetingResolutionFacts where
  resolutionMatterPrescribedInThisAct : Bool
  resolutionMatterPrescribedInCollectiveInvestmentRules : Bool
  affirmativeVotesMajorityOfAttendingShareholdersVotingRights : Bool
  affirmativeSharesAtLeastQuarterOfTotalIssuedShares : Bool
  affirmativeSharesAtLeastFifthOfTotalIssuedShares : Bool

-- nodes: KR:act:010513:20261209#201-2
def shareholdersMeetingResolutionAdopted (f : ShareholdersMeetingResolutionFacts) : Bool :=
  f.affirmativeVotesMajorityOfAttendingShareholdersVotingRights &&
  (f.affirmativeSharesAtLeastQuarterOfTotalIssuedShares ||
   (!f.resolutionMatterPrescribedInThisAct && f.resolutionMatterPrescribedInCollectiveInvestmentRules &&
    f.affirmativeSharesAtLeastFifthOfTotalIssuedShares))

example : shareholdersMeetingResolutionAdopted ⟨true, false, true, true, true⟩ = true := by decide
example : shareholdersMeetingResolutionAdopted ⟨false, true, true, false, true⟩ = true := by decide
example : shareholdersMeetingResolutionAdopted ⟨true, false, true, false, true⟩ = false := by decide
example : shareholdersMeetingResolutionAdopted ⟨true, true, true, false, true⟩ = false := by decide
example : shareholdersMeetingResolutionAdopted ⟨false, true, false, true, true⟩ = false := by decide

-- nodes: KR:act:010513:20261209#201-3
structure IncorporatedArticle190Facts where
  investmentCompanyShareholdersMeeting : Bool
  article190Para1SatisfiedWithSubstitutedTerms : Bool
  article190Para3SatisfiedWithSubstitutedTerms : Bool
  article190Para6To9SatisfiedWithSubstitutedTermsAndPara8Para5ReadAsPara2 : Bool

-- nodes: KR:act:010513:20261209#201-3
def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  !f.investmentCompanyShareholdersMeeting ||
  (f.article190Para1SatisfiedWithSubstitutedTerms &&
   f.article190Para3SatisfiedWithSubstitutedTerms &&
   f.article190Para6To9SatisfiedWithSubstitutedTermsAndPara8Para5ReadAsPara2)

example : incorporatedArticle190Satisfied ⟨true, true, true, true⟩ = true := by decide
example : incorporatedArticle190Satisfied ⟨false, false, false, false⟩ = true := by decide
example : incorporatedArticle190Satisfied ⟨true, true, false, true⟩ = false := by decide

-- nodes: KR:act:010513:20261209#201-4
structure IncorporatedArticle191Facts where
  shareholderOpposingInvestmentCompanyArticlesAmendmentUnderArticle195Para1ProvisoOrMergerUnderArticle204Para2 : Bool
  article191SatisfiedWithSubstitutedTerms : Bool

-- nodes: KR:act:010513:20261209#201-4
def incorporatedArticle191Satisfied (f : IncorporatedArticle191Facts) : Bool :=
  !f.shareholderOpposingInvestmentCompanyArticlesAmendmentUnderArticle195Para1ProvisoOrMergerUnderArticle204Para2 ||
  f.article191SatisfiedWithSubstitutedTerms

example : incorporatedArticle191Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle191Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle191Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_201
