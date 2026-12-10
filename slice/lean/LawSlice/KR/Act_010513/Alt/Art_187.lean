-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 2묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_187

namespace KR.Act_010513.Art_187.Alt

open LawSlice
open KR.Act_010513.Art_187

def tenYearTermSatisfied (retainedCalendarYears : Nat) : Bool :=
  decide (10 ≤ retainedCalendarYears)

def tenYearRecordKind (k : RecordKind) : Bool :=
  match k with
  | RecordKind.fundPropertyStatement => true
  | RecordKind.fundSecurityBasePriceLedger => true
  | RecordKind.fundPropertyManagementRecord => true
  | RecordKind.fundInvestorMeetingMinutes => true
  | RecordKind.boardMinutes => true
  | RecordKind.otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw => false
  | RecordKind.other => false

def otherRecordPeriodSatisfied (f : RetentionFacts) : Bool :=
  if f.applicableRecordLegislationSpecifiesPeriod then
    f.retainedForPeriodSpecifiedByApplicableRecordLegislation
  else
    f.retainedForFallbackPeriodNotifiedByFsc

def decreeRecordRetentionSatisfied (f : RetentionFacts) : Bool :=
  let kind := f.investmentCompanyEtcBusinessRelatedRecordKind
  if tenYearRecordKind kind then
    let periodSatisfied :=
      if f.fscNotifiedApplicableShortenedPeriod then
        f.retainedForFscNotifiedShortenedPeriod
      else
        f.retainedForTenYears
    f.recordedAndMaintained && periodSatisfied
  else
    match kind with
    | RecordKind.otherBooksAndDocumentsRequiredToBePreparedAndKeptByLaw =>
      let periodSatisfied :=
        if f.fscNotifiedApplicableShortenedPeriod then
          f.retainedForFscNotifiedShortenedPeriod
        else
          otherRecordPeriodSatisfied f
      f.recordedAndMaintained && periodSatisfied
    | _ => true

def recordRetentionDutySatisfied (investmentCompanyEtc materialRelatedToItsBusiness : Bool) (f : RetentionFacts) : Bool :=
  if !investmentCompanyEtc || !materialRelatedToItsBusiness then
    true
  else
    decreeRecordRetentionSatisfied f

def preservationDutySatisfied (f : PreservationFacts) : Bool :=
  if !f.investmentCompanyEtc || !f.materialRequiredToBeRecordedAndMaintainedUnderPara1 then
    true
  else
    f.measuresAgainstLossOrForgeryOrAlterationEstablished &&
    f.measuresAgainstLossOrForgeryOrAlterationImplemented &&
    f.measuresAppropriateToPreventLossForgeryAndAlteration

end KR.Act_010513.Art_187.Alt
