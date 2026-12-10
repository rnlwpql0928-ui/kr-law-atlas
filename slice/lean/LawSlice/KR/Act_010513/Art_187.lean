/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=187 block_sha256=f9fdf5618838b3a3b826dfde35d4bd294d66532065923c2b577d285938f2258e
@source law_id=010817 mst=292487 ef_yd=20261209 article=214 block_sha256=e5ca833cfc1f02d7d5541a6971d0a0e96779a46e63e5e3001cdf7e2ae46a4e95
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_187

inductive RecordKind where
  | fundPropertyStatement
  | fundSecurityBasePriceLedger
  | fundPropertyManagementRecord
  | fundInvestorMeetingMinutes
  | boardMinutes
  | otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw
  | other

def tenYearTermSatisfied (retainedCalendarYears : Nat) : Bool :=
  decide (10 ≤ retainedCalendarYears)
example : tenYearTermSatisfied 10 = true := by decide
example : tenYearTermSatisfied 9 = false := by decide

def tenYearRecordKind (k : RecordKind) : Bool :=
  match k with
  | .fundPropertyStatement => true
  | .fundSecurityBasePriceLedger => true
  | .fundPropertyManagementRecord => true
  | .fundInvestorMeetingMinutes => true
  | .boardMinutes => true
  | _ => false
example : tenYearRecordKind .fundPropertyStatement = true := by decide
example : tenYearRecordKind .boardMinutes = true := by decide
example : tenYearRecordKind .other = false := by decide

structure RetentionFacts where
  investmentCompanyEtcBusinessRelatedRecordKind : RecordKind
  recordedAndMaintained : Bool
  retainedForTenYears : Bool
  applicableRecordLegislationSpecifiesPeriod : Bool
  retainedForPeriodSpecifiedByApplicableRecordLegislation : Bool
  retainedForFallbackPeriodNotifiedByFsc : Bool
  fscNotifiedApplicableShortenedPeriod : Bool
  retainedForFscNotifiedShortenedPeriod : Bool

def otherRecordPeriodSatisfied (f : RetentionFacts) : Bool :=
  if f.applicableRecordLegislationSpecifiesPeriod then f.retainedForPeriodSpecifiedByApplicableRecordLegislation
  else f.retainedForFallbackPeriodNotifiedByFsc
example : otherRecordPeriodSatisfied ⟨.otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw, true, false, true, true, false, false, false⟩ = true := by decide
example : otherRecordPeriodSatisfied ⟨.otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw, true, true, true, false, true, false, false⟩ = false := by decide
example : otherRecordPeriodSatisfied ⟨.otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw, true, false, false, false, true, false, false⟩ = true := by decide

def decreeRecordRetentionSatisfied (f : RetentionFacts) : Bool :=
  if tenYearRecordKind f.investmentCompanyEtcBusinessRelatedRecordKind then
    f.recordedAndMaintained &&
    (if f.fscNotifiedApplicableShortenedPeriod then f.retainedForFscNotifiedShortenedPeriod
     else f.retainedForTenYears)
  else
    match f.investmentCompanyEtcBusinessRelatedRecordKind with
    | .otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw =>
        f.recordedAndMaintained &&
        (if f.fscNotifiedApplicableShortenedPeriod then f.retainedForFscNotifiedShortenedPeriod
         else otherRecordPeriodSatisfied f)
    | _ => true
example : decreeRecordRetentionSatisfied ⟨.fundPropertyStatement, true, true, false, false, false, false, false⟩ = true := by decide
example : decreeRecordRetentionSatisfied ⟨.boardMinutes, true, false, false, false, false, true, true⟩ = true := by decide
example : decreeRecordRetentionSatisfied ⟨.boardMinutes, true, true, false, false, false, true, false⟩ = false := by decide
example : decreeRecordRetentionSatisfied ⟨.fundSecurityBasePriceLedger, false, true, false, false, false, false, false⟩ = false := by decide
example : decreeRecordRetentionSatisfied ⟨.otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw, true, false, false, false, false, false, false⟩ = false := by decide

def recordRetentionDutySatisfied (investmentCompanyEtc materialRelatedToItsBusiness : Bool) (f : RetentionFacts) : Bool :=
  !(investmentCompanyEtc && materialRelatedToItsBusiness) || decreeRecordRetentionSatisfied f
example : recordRetentionDutySatisfied true true ⟨.fundPropertyStatement, true, true, false, false, false, false, false⟩ = true := by decide
example : recordRetentionDutySatisfied true true ⟨.fundPropertyStatement, true, false, false, false, false, false, false⟩ = false := by decide

structure PreservationFacts where
  investmentCompanyEtc : Bool
  materialRequiredToBeRecordedAndMaintainedUnderPara1 : Bool
  measuresAgainstLossOrForgeryOrAlterationEstablished : Bool
  measuresAgainstLossOrForgeryOrAlterationImplemented : Bool
  measuresAppropriateToPreventLossForgeryAndAlteration : Bool

def preservationDutySatisfied (f : PreservationFacts) : Bool :=
  !(f.investmentCompanyEtc && f.materialRequiredToBeRecordedAndMaintainedUnderPara1) ||
  (f.measuresAgainstLossOrForgeryOrAlterationEstablished &&
   f.measuresAgainstLossOrForgeryOrAlterationImplemented &&
   f.measuresAppropriateToPreventLossForgeryAndAlteration)
example : preservationDutySatisfied ⟨true, true, true, true, true⟩ = true := by decide
example : preservationDutySatisfied ⟨true, true, true, false, true⟩ = false := by decide
example : preservationDutySatisfied ⟨true, true, true, true, false⟩ = false := by decide

end KR.Act_010513.Art_187
