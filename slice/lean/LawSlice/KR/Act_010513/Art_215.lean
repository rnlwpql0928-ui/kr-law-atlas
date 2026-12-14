/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=215 block_sha256=4fca2fd6be75b050b20261a950d5400b51586b3527c9651566fd3edb94e4e250
투자합자회사의 사원총회 구성 및 결의범위(제1항), 소집(제2항), 결의 요건(제3항), 제190조 준용(제4항).
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_215

open LawSlice

structure MeetingCompositionAndScopeFacts where
  investmentLimitedPartnership : Bool
  hasGeneralMeetingComposedOfAllMembers : Bool
  matterPrescribedInThisAct : Bool
  matterPrescribedInArticlesOfIncorporation : Bool

def meetingCompositionSatisfied (f : MeetingCompositionAndScopeFacts) : Bool :=
  !f.investmentLimitedPartnership || f.hasGeneralMeetingComposedOfAllMembers

example : meetingCompositionSatisfied ⟨true, true, false, false⟩ = true := by decide
example : meetingCompositionSatisfied ⟨false, false, false, false⟩ = true := by decide
example : meetingCompositionSatisfied ⟨true, false, false, false⟩ = false := by decide

def meetingResolutionMatterPermitted (f : MeetingCompositionAndScopeFacts) : Bool :=
  f.investmentLimitedPartnership &&
  (f.matterPrescribedInThisAct || f.matterPrescribedInArticlesOfIncorporation)

example : meetingResolutionMatterPermitted ⟨true, true, true, false⟩ = true := by decide
example : meetingResolutionMatterPermitted ⟨true, true, false, true⟩ = true := by decide
example : meetingResolutionMatterPermitted ⟨true, true, false, false⟩ = false := by decide
example : meetingResolutionMatterPermitted ⟨false, true, true, false⟩ = false := by decide

structure MeetingConveningFacts where
  generalMeetingOfMembersOfInvestmentLimitedPartnershipConvened : Bool
  convenedByManagingPartner : Bool

def meetingConveningSatisfied (f : MeetingConveningFacts) : Bool :=
  !f.generalMeetingOfMembersOfInvestmentLimitedPartnershipConvened || f.convenedByManagingPartner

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
  matterPrescribedInThisAct : Bool
  matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct : Bool
  affirmativeMajorityOfVotingRightsOfAttendingMembers : Bool
  affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities : Bool
  affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities : Bool

def statutoryMatterResolutionAdopted (f : ResolutionFacts) : Bool :=
  f.matterPrescribedInThisAct &&
  f.affirmativeMajorityOfVotingRightsOfAttendingMembers &&
  f.affirmativeAtLeastOneQuarterOfTotalIssuedEquitySecurities

example : statutoryMatterResolutionAdopted ⟨true, false, true, true, true⟩ = true := by decide
example : statutoryMatterResolutionAdopted ⟨false, false, true, true, true⟩ = false := by decide
example : statutoryMatterResolutionAdopted ⟨true, false, true, false, true⟩ = false := by decide
example : statutoryMatterResolutionAdopted ⟨true, false, false, true, true⟩ = false := by decide

def articlesMatterResolutionPermitted (f : ResolutionFacts) : Bool :=
  !f.matterPrescribedInThisAct &&
  f.matterForResolutionOfGeneralMeetingOfMembersSetByArticlesOfIncorporationBeyondMattersSetByThisAct &&
  f.affirmativeMajorityOfVotingRightsOfAttendingMembers &&
  f.affirmativeAtLeastOneFifthOfTotalIssuedEquitySecurities

example : articlesMatterResolutionPermitted ⟨false, true, true, false, true⟩ = true := by decide
example : articlesMatterResolutionPermitted ⟨true, true, true, false, true⟩ = false := by decide
example : articlesMatterResolutionPermitted ⟨false, false, true, false, true⟩ = false := by decide
example : articlesMatterResolutionPermitted ⟨false, true, false, true, true⟩ = false := by decide

def resolutionAdopted (f : ResolutionFacts) : Bool :=
  statutoryMatterResolutionAdopted f || articlesMatterResolutionPermitted f

example : resolutionAdopted ⟨true, false, true, true, false⟩ = true := by decide
example : resolutionAdopted ⟨false, true, true, false, true⟩ = true := by decide
example : resolutionAdopted ⟨false, false, true, true, true⟩ = false := by decide
example : resolutionAdopted ⟨true, true, true, false, true⟩ = false := by decide
example : resolutionAdopted ⟨true, false, true, false, true⟩ = false := by decide
example : resolutionAdopted ⟨false, true, false, true, true⟩ = false := by decide

structure IncorporatedArticle190Facts where
  generalMeetingOfMembersOfInvestmentLimitedPartnership : Bool
  article190Paras3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLimitedPartnershipWithSubstitutedTerms : Bool

def incorporatedArticle190Satisfied (f : IncorporatedArticle190Facts) : Bool :=
  !f.generalMeetingOfMembersOfInvestmentLimitedPartnership ||
  f.article190Paras3And4And6To10SatisfiedForGeneralMeetingOfMembersOfInvestmentLimitedPartnershipWithSubstitutedTerms

example : incorporatedArticle190Satisfied ⟨true, true⟩ = true := by decide
example : incorporatedArticle190Satisfied ⟨false, false⟩ = true := by decide
example : incorporatedArticle190Satisfied ⟨true, false⟩ = false := by decide

end KR.Act_010513.Art_215
