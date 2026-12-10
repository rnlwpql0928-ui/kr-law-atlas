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

-- nodes: KR:decree:010817:20261209#214-1-1 KR:decree:010817:20261209#214-1-2 KR:decree:010817:20261209#214-1-3 KR:decree:010817:20261209#214-1-4
def tenYearTermSatisfied (retainedCalendarYears : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#214-1-1 KR:decree:010817:20261209#214-1-2 KR:decree:010817:20261209#214-1-3 KR:decree:010817:20261209#214-1-4
def tenYearRecordKind (k : RecordKind) : Bool :=
  BODY

structure RetentionFacts where
  investmentCompanyEtcBusinessRelatedRecordKind : RecordKind
  recordedAndMaintained : Bool
  retainedForTenYears : Bool
  applicableRecordLegislationSpecifiesPeriod : Bool
  retainedForPeriodSpecifiedByApplicableRecordLegislation : Bool
  retainedForFallbackPeriodNotifiedByFsc : Bool
  fscNotifiedApplicableShortenedPeriod : Bool
  retainedForFscNotifiedShortenedPeriod : Bool

-- nodes: KR:decree:010817:20261209#214-1-5
def otherRecordPeriodSatisfied (f : RetentionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#214-1 KR:decree:010817:20261209#214-1-1 KR:decree:010817:20261209#214-1-2 KR:decree:010817:20261209#214-1-3 KR:decree:010817:20261209#214-1-4 KR:decree:010817:20261209#214-1-5
def decreeRecordRetentionSatisfied (f : RetentionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#187-1
def recordRetentionDutySatisfied (investmentCompanyEtc materialRelatedToItsBusiness : Bool) (f : RetentionFacts) : Bool :=
  BODY

structure PreservationFacts where
  investmentCompanyEtc : Bool
  materialRequiredToBeRecordedAndMaintainedUnderPara1 : Bool
  measuresAgainstLossOrForgeryOrAlterationEstablished : Bool
  measuresAgainstLossOrForgeryOrAlterationImplemented : Bool
  measuresAppropriateToPreventLossForgeryAndAlteration : Bool

-- nodes: KR:act:010513:20261209#187-2
def preservationDutySatisfied (f : PreservationFacts) : Bool :=
  BODY

end KR.Act_010513.Art_187
