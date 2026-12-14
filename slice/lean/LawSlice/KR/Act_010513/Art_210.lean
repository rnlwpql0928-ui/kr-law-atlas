/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=210 block_sha256=9077c40692c0680eb60c3ca7c54b1ea40c9a6da81375f4b4ec44d5c937e6963f
투자유한회사의 사원총회: 소집(제1항), 결의 요건(제2항), 제190조 준용(제3항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_210

open LawSlice

structure MeetingConveningFacts where
  generalMeetingOfMembersOfInvestmentLlcConvened : Bool
  convenedByCorporateDirector : Bool

def meetingConveningSatisfied (f : MeetingConveningFacts) : Bool :=
  !f.generalMeetingOfMembersOfInvestmentLlcConvened || f.convenedByCorporateDirector

example : meetingConveningSatisfied ⟨true, true⟩ = true := by decide
example : meetingConveningSatisfied ⟨false, false⟩ = true := by decide
example : meetingConveningSatisfied ⟨true, false⟩ = false := by decide

def majorityOfVotingRightsOfAttendingMembers (affirmativeVotingRights votingRightsOfAttendingMembers : Nat) : Bool :=
  decide (affirmativeVotingRights * 2 > votingRightsOfAttendingMembers)

example : majorityOfVotingRightsOfAttendingMembers 6 10 = true := by decide
example : majorityOfVotingRightsOfAttendingMembers 5 10 = false := by decide

def atLeastOneQuarterOfTotalIssuedEquitySecurities (affirmativeNumber totalIssuedEquitySecurities : Nat) : Bool :=
  decide (0 < totalIssuedEquitySecurities ∧ affirmativeNumber * 4 ≥ totalIssuedEquitySecurities)

example : atLeastOneQuarterOfTotalIssuedEquitySecurities 25 100 = true := by decide
example : atLeastOneQuarterOfTotalIssuedEquitySecurities 24 100 = false := by decide
example : atLeastOneQuarterOfTotalIssuedEquitySecurities 0 0 = false := by decide

def atLeastOneFifthOfTotalIssuedEquitySecurities (affirmativeNumber totalIssuedEquitySecurities : Nat) : Bool :=
  decide (0 < totalIssuedEquitySecurities ∧ affirmativeNumber * 5 ≥ totalIssuedEquitySecurities)

example : atLeastOneFifthOfTotalIssuedEquitySecurities 20 100 = true := by decide
example : atLeastOneFifthOfTotalIssuedEquitySecurities 19 100 = false := by decide
example : atLeastOneFifthOfTotalIssuedEquitySecurities 0 0 = false := by decide

structure ResolutionFacts where
  matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct : Bool
  affirmativeMajorityOfVotingRightsOfAttendingMembers : Bool
  affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities : Bool
  affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities : Bool

def statutoryMatterResolutionAdopted (f : ResolutionFacts) : Bool :=
  f.affirmativeMajorityOfVotingRightsOfAttendingMembers &&
  f.affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities

example : statutoryMatterResolutionAdopted ⟨false, true, true, true⟩ = true := by decide
example : statutoryMatterResolutionAdopted ⟨false, true, false, true⟩ = false := by decide
example : statutoryMatterResolutionAdopted ⟨false, false, true, true⟩ = false := by decide

def articlesMatterResolutionPermitted (f : ResolutionFacts) : Bool :=
  f.matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct &&
  f.affirmativeMajorityOfVotingRightsOfAttendingMembers &&
  f.affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities

example : articlesMatterResolutionPermitted ⟨true, true, false, true⟩ = true := by decide
example : articlesMatterResolutionPermitted ⟨false, true, false, true⟩ = false := by decide
example : articlesMatterResolutionPermitted ⟨true, false, true, true⟩ = false := by decide

def resolutionAdopted (f : ResolutionFacts) : Bool :=
  statutoryMatterResolutionAdopted f || articlesMatterResolutionPermitted f

example : resolutionAdopted ⟨false, true, true, false⟩ = true := by decide
example : resolutionAdopted ⟨true, true, false, true⟩ = true := by decide
example : resolutionAdopted ⟨false, true, false, true⟩ = false := by decide
example : resolutionAdopted ⟨true, false, true, true⟩ = false := by decide

structure IncorporatedArticle190Facts where
  generalMeetingOfMembersOfInvestmentLlc : Bool
  article190Paras1And3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLlcWithSubstitutedTerms : Bool

def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  !f.generalMeetingOfMembersOfInvestmentLlc ||
  f.article190Paras1And3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLlcWithSubstitutedTerms

example : incorporatedArticle190Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle190Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle190Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_210
