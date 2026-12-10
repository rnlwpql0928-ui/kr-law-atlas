-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 3묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 6묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_180_2

namespace KR.Act_010513.Art_180_2.Alt

open LawSlice
open KR.Act_010513.Art_180_2

def excludedLiquidityMarketMakingTrade (f : ExcludedTradeFacts) : Bool :=
  f.listedShareTrade && f.liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules

def excludedHedgingTrade (f : ExcludedTradeFacts) : Bool :=
  f.listedShareTrade && f.reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking

def excludedOtherTrade (f : ExcludedTradeFacts) : Bool :=
  f.listedShareTrade && f.unavoidableForSmoothMarketOperation &&
    f.minorImpactOnSecuritiesMarket && f.specifiedByFscNotice

def excludedTrade (f : ExcludedTradeFacts) : Bool :=
  f.nonListedShareSecurityTrade || excludedLiquidityMarketMakingTrade f ||
    excludedHedgingTrade f || excludedOtherTrade f

def sellerEligible (shortSoldListedSecurityUnderArticle180Exception : Bool) (f : ExcludedTradeFacts) : Bool :=
  shortSoldListedSecurityUnderArticle180Exception && !(excludedTrade f)

def retentionPeriodMet (completedRetentionYears : Nat) : Bool :=
  decide (retentionYears <= completedRetentionYears)

def ownAccountCountable (f : OwnAccountFacts) : Bool :=
  f.ownedForOwnAccountRegardlessOfName &&
    !f.acquisitionOrDisposalAuthorityExercisedByOtherUnderLawOrContract

def unrepaidBorrowingCountable (f : BorrowedSecurityFacts) : Bool :=
  f.borrowedBeforeReferenceTime && f.notRepaidAtReferenceTime

def negativeRatio (dailyNetBalance : Int) (listedIssuedCount : Nat) : Bool :=
  decide (0 < listedIssuedCount) && decide (dailyNetBalance < 0)

def ratioMagnitudeAtLeastOneTenThousandth (dailyNetBalance : Int) (listedIssuedCount : Nat) : Bool :=
  decide (0 < listedIssuedCount) && decide (listedIssuedCount ≤ Int.natAbs dailyNetBalance * 10000)

def dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion (dailyValuation : Int) : Bool :=
  decide ((100000000 : Int) ≤ dailyValuation)

def dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion (dailyValuation : Int) : Bool :=
  decide ((1000000000 : Int) ≤ dailyValuation)

def reportThresholdItemOne (f : ThresholdFacts) : Bool :=
  f.dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative && f.absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth && f.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion

def reportThresholdItemTwo (f : ThresholdFacts) : Bool :=
  f.dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative && f.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion

def reportThreshold (f : ThresholdFacts) : Bool :=
  reportThresholdItemOne f || reportThresholdItemTwo f

def reportRequired (shortSoldListedSecurityUnderArticle180Exception : Bool) (e : ExcludedTradeFacts) (t : ThresholdFacts) : Bool :=
  sellerEligible shortSoldListedSecurityUnderArticle180Exception e && reportThreshold t

def reportDeliveryComplete (f : ReportDeliveryFacts) : Bool :=
  f.submittedToFsc && f.submittedToExchangeWhereSecurityListed && f.includesSellerNetBalance &&
    f.includesOtherRequiredReportMatters

def correctionOrderGrounds (f : CorrectionFacts) : Bool :=
  f.falseEntry || f.falseDisplay || f.omittedRequiredEntry

def correctionOrderConditions (f : CorrectionFacts) : Bool :=
  f.reportSubmittedUnderParagraphOne && correctionOrderGrounds f && f.correctionReasonPresented

def retentionRequired (f : RetentionFacts) : Bool :=
  f.professionalInvestor && f.reportDutyUnderParagraphOne

def retentionCompleted (f : RetentionFacts) : Bool :=
  retentionRequired f && f.calculationRecordsRetainedForPrescribedPeriod

def recordSubmissionRequired (f : RetentionFacts) : Bool :=
  retentionRequired f && f.fscRequestedCalculationRecords

def promptRecordSubmission (f : RetentionFacts) : Bool :=
  recordSubmissionRequired f && f.submittedCalculationRecordsWithoutDelay

end KR.Act_010513.Art_180_2.Alt
