-- 나 쪽(Gemini 4 Neon, AIS)이 뼈대와 원문만 보고 따로 쓴 본문. 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_173

namespace KR.Act_010513.Art_173.Alt

open LawSlice
open KR.Act_010513.Art_173

def excludedReportDay (art153Day : Bool) : Bool :=
  art153Day

def withinFiveDays (countedDays : Nat) : Bool :=
  decide (countedDays ≤ 5)

def regularReportTimely (days : List Bool) : Bool :=
  withinFiveDays (reportableDayCount days)

def ownershipReportFieldsComplete (f : OwnershipReportFields) : Bool :=
  f.reporter && f.listedIssuer && f.holdingsAndChangesByType

def minorOwnershipChange (a : ChangeAmounts) : Bool :=
  decide (a.specificSecuritiesChangeQuantityCalculatedUnderNotice < 1000) &&
    decide (a.amountWon < 10000000) &&
    !(decide (1000 ≤ a.cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport) ||
      decide (10000000 ≤ a.cumulativeAmountWonSinceLastReport))

def unavoidableReason (f : UnavoidableFacts) : Bool :=
  f.stockDividend || f.reserveCapitalization || f.stockSplitOrConsolidation || f.capitalReduction

def designatedInvestor (f : DesignatedInvestorFacts) : Bool :=
  (f.art10Para1Item1Or2 || f.art10Para3Item1Through14Except5And13) &&
    !f.controlInfluencePurposeArt154

def withinFollowingMonthTenth (referenceMonth reportMonth reportDay : Nat) : Bool :=
  decide (reportMonth ≤ referenceMonth) ||
    (reportMonth == referenceMonth + 1 && decide (reportDay ≤ 10))

def unavoidableExtensionEligible (listedOfficerOrMajor changed : Bool) (f : UnavoidableFacts) : Bool :=
  listedOfficerOrMajor && changed && unavoidableReason f

def unavoidableExtensionTimely (changeMonth reportMonth reportDay : Nat) : Bool :=
  withinFollowingMonthTenth changeMonth reportMonth reportDay

def professionalExtensionEligible (professionalInvestor changed : Bool) (f : DesignatedInvestorFacts) : Bool :=
  professionalInvestor && changed && designatedInvestor f

def professionalExtensionTimely (simpleInvestment : Bool) (changeMonth quarterLastMonth reportMonth reportDay : Nat) : Bool :=
  withinFollowingMonthTenth
    (professionalDeadlineReferenceMonth simpleInvestment changeMonth quarterLastMonth)
    reportMonth reportDay

def reportingSubject (f : ReportingSubject) : Bool :=
  f.listedIssuer && (f.officer || f.commercialActArt401TwoPara1ItemPerson || f.majorShareholder)

def initialReportingRequired (f : InitialReportFacts) : Bool :=
  f.subject && f.becameOfficerOrMajor

def changeReportingRequired (f : OwnershipChangeFacts) (minorChange : Bool) : Bool :=
  f.subject && f.specificSecuritiesOwnAccountChanged && !minorChange

def changeReportingRequiredFromAmounts (f : OwnershipChangeFacts) (a : ChangeAmounts) : Bool :=
  changeReportingRequired f (minorOwnershipChange a)

def changeReportTimely (f : ChangeTimingFacts) : Bool :=
  f.regularTimely ||
    (f.unavoidableEligible && f.unavoidableTimely) ||
    (f.professionalEligible && f.professionalTimely)

def changeReportTimelyFromRules (subject changed professionalInvestor simpleInvestment : Bool) (unavoidable : UnavoidableFacts) (investor : DesignatedInvestorFacts) (days : List Bool) (changeMonth quarterLastMonth reportMonth reportDay : Nat) : Bool :=
  changeReportTimely {
    regularTimely := regularReportTimely days,
    unavoidableEligible := unavoidableExtensionEligible subject changed unavoidable,
    unavoidableTimely := unavoidableExtensionTimely changeMonth reportMonth reportDay,
    professionalEligible := professionalExtensionEligible professionalInvestor changed investor,
    professionalTimely := professionalExtensionTimely simpleInvestment changeMonth quarterLastMonth reportMonth reportDay
  }

def reportSubmissionComplete (f : ReportSubmissionFacts) (fields : OwnershipReportFields) : Bool :=
  f.sentToSecuritiesFuturesCommission &&
    f.sentToExchange &&
    f.includesOwnAccountSpecificSecuritiesSituationOrChange &&
    f.noticeMethodSatisfied &&
    ownershipReportFieldsComplete fields

def retentionDurationSatisfied (retainedFullYears : Nat) : Bool :=
  decide (3 ≤ retainedFullYears)

def registryRequirementsSatisfied (f : RegistryFacts) : Bool :=
  f.commissionRetainedForRequiredPeriod &&
    f.exchangeRetainedForRequiredPeriod &&
    f.commissionDisclosedViaWebsiteOrSimilar &&
    f.exchangeDisclosedViaWebsiteOrSimilar

end KR.Act_010513.Art_173.Alt
