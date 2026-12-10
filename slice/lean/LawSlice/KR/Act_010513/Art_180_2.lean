/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=180_2 block_sha256=2e2c5e381edf6f37a3dd15f4ac1925f3942096823834c23a40971cc804cdafc1
@source law_id=010817 mst=292487 ef_yd=20261209 article=208_2 block_sha256=6475825da5c3eb825ce187ef6d92b1303f92934a90e4e96786ae48794137bf63
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_180_2

structure ExcludedTradeFacts where
  nonListedShareSecurityTrade : Bool
  listedShareTrade : Bool
  liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules : Bool
  reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking : Bool
  unavoidableForSmoothMarketOperation : Bool
  minorImpactOnSecuritiesMarket : Bool
  specifiedByFscNotice : Bool
  deriving Inhabited

def excludedLiquidityMarketMakingTrade (f : ExcludedTradeFacts) : Bool :=
  f.listedShareTrade && f.liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules

example : excludedLiquidityMarketMakingTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules := true } : ExcludedTradeFacts) = true := by decide
example : excludedLiquidityMarketMakingTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) = false := by decide
example : excludedLiquidityMarketMakingTrade ({ (default : ExcludedTradeFacts) with liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules := true } : ExcludedTradeFacts) = false := by decide

def excludedHedgingTrade (f : ExcludedTradeFacts) : Bool :=
  f.listedShareTrade && f.reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking

example : excludedHedgingTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking := true } : ExcludedTradeFacts) = true := by decide
example : excludedHedgingTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) = false := by decide
example : excludedHedgingTrade ({ (default : ExcludedTradeFacts) with reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking := true } : ExcludedTradeFacts) = false := by decide

def excludedOtherTrade (f : ExcludedTradeFacts) : Bool :=
  f.listedShareTrade && f.unavoidableForSmoothMarketOperation && f.minorImpactOnSecuritiesMarket && f.specifiedByFscNotice

example : excludedOtherTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, unavoidableForSmoothMarketOperation := true, minorImpactOnSecuritiesMarket := true, specifiedByFscNotice := true } : ExcludedTradeFacts) = true := by decide
example : excludedOtherTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, unavoidableForSmoothMarketOperation := true, minorImpactOnSecuritiesMarket := true } : ExcludedTradeFacts) = false := by decide
example : excludedOtherTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, minorImpactOnSecuritiesMarket := true, specifiedByFscNotice := true } : ExcludedTradeFacts) = false := by decide

def excludedTrade (f : ExcludedTradeFacts) : Bool :=
  f.nonListedShareSecurityTrade || excludedLiquidityMarketMakingTrade f || excludedHedgingTrade f || excludedOtherTrade f

example : excludedTrade ({ (default : ExcludedTradeFacts) with nonListedShareSecurityTrade := true } : ExcludedTradeFacts) = true := by decide
example : excludedTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules := true } : ExcludedTradeFacts) = true := by decide
example : excludedTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, reducesFutureLossPartlyOrFullyFromItemTwoLiquiditySupplyAndMarketMaking := true } : ExcludedTradeFacts) = true := by decide
example : excludedTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true, unavoidableForSmoothMarketOperation := true, minorImpactOnSecuritiesMarket := true, specifiedByFscNotice := true } : ExcludedTradeFacts) = true := by decide
example : excludedTrade (default : ExcludedTradeFacts) = false := by decide
example : excludedTrade ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) = false := by decide

def sellerEligible (shortSoldListedSecurityUnderArticle180Exception : Bool) (f : ExcludedTradeFacts) : Bool :=
  shortSoldListedSecurityUnderArticle180Exception && !excludedTrade f

example : sellerEligible true ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) = true := by decide
example : sellerEligible false ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) = false := by decide
example : sellerEligible true ({ (default : ExcludedTradeFacts) with nonListedShareSecurityTrade := true } : ExcludedTradeFacts) = false := by decide
example : sellerEligible true ({ (default : ExcludedTradeFacts) with listedShareTrade := true, liquiditySupplyAndMarketMakingUnderMarketAndDerivativeMarketRules := true } : ExcludedTradeFacts) = false := by decide

def retentionYears : Nat :=
  5

example : retentionYears = 5 := by decide

def retentionPeriodMet (completedRetentionYears : Nat) : Bool :=
  decide (retentionYears ≤ completedRetentionYears)

example : retentionPeriodMet 5 = true := by decide
example : retentionPeriodMet 6 = true := by decide
example : retentionPeriodMet 4 = false := by decide

structure OwnAccountFacts where
  ownedForOwnAccountRegardlessOfName : Bool
  acquisitionOrDisposalAuthorityExercisedByOtherUnderLawOrContract : Bool
  deriving Inhabited

def ownAccountCountable (f : OwnAccountFacts) : Bool :=
  f.ownedForOwnAccountRegardlessOfName && !f.acquisitionOrDisposalAuthorityExercisedByOtherUnderLawOrContract

example : ownAccountCountable ({ (default : OwnAccountFacts) with ownedForOwnAccountRegardlessOfName := true } : OwnAccountFacts) = true := by decide
example : ownAccountCountable ({ (default : OwnAccountFacts) with ownedForOwnAccountRegardlessOfName := true, acquisitionOrDisposalAuthorityExercisedByOtherUnderLawOrContract := true } : OwnAccountFacts) = false := by decide
example : ownAccountCountable (default : OwnAccountFacts) = false := by decide

structure HoldingAmounts where
  sellerOwnAccountSecurityQuantityAtReferenceTimeRegardlessOfNameExcludingAcquisitionOrDisposalAuthorityExercisedByOthersUnderLawOrContract : Nat
  sellerSecurityQuantityOnLoanToOthersUnderLawOrContractAtReferenceTime : Nat
  sellerSecurityQuantityAtReferenceTimeCorrespondingToAcquisitionOrDisposalAuthorityForOthersUnderLawOrContract : Nat
  sellerOtherSecurityQuantityReceivableUnderLawOrContractAtReferenceTime : Nat
  deriving Inhabited

def holdingTotal (f : HoldingAmounts) : Nat :=
  f.sellerOwnAccountSecurityQuantityAtReferenceTimeRegardlessOfNameExcludingAcquisitionOrDisposalAuthorityExercisedByOthersUnderLawOrContract + f.sellerSecurityQuantityOnLoanToOthersUnderLawOrContractAtReferenceTime +
    f.sellerSecurityQuantityAtReferenceTimeCorrespondingToAcquisitionOrDisposalAuthorityForOthersUnderLawOrContract + f.sellerOtherSecurityQuantityReceivableUnderLawOrContractAtReferenceTime

example : holdingTotal ⟨12, 3, 4, 5⟩ = 24 := by decide
example : holdingTotal ⟨0, 0, 0, 0⟩ = 0 := by decide

structure BorrowedSecurityFacts where
  borrowedBeforeReferenceTime : Bool
  notRepaidAtReferenceTime : Bool
  deriving Inhabited

def unrepaidBorrowingCountable (f : BorrowedSecurityFacts) : Bool :=
  f.borrowedBeforeReferenceTime && f.notRepaidAtReferenceTime

example : unrepaidBorrowingCountable ({ (default : BorrowedSecurityFacts) with borrowedBeforeReferenceTime := true, notRepaidAtReferenceTime := true } : BorrowedSecurityFacts) = true := by decide
example : unrepaidBorrowingCountable ({ (default : BorrowedSecurityFacts) with borrowedBeforeReferenceTime := true } : BorrowedSecurityFacts) = false := by decide
example : unrepaidBorrowingCountable ({ (default : BorrowedSecurityFacts) with notRepaidAtReferenceTime := true } : BorrowedSecurityFacts) = false := by decide

structure BorrowingAmounts where
  quantityBorrowedBeforeAndNotRepaidAtReferenceTime : Nat
  sellerOtherSecurityQuantityOwedForDeliveryUnderLawOrContractAtReferenceTime : Nat
  deriving Inhabited

def borrowingTotal (f : BorrowingAmounts) : Nat :=
  f.quantityBorrowedBeforeAndNotRepaidAtReferenceTime + f.sellerOtherSecurityQuantityOwedForDeliveryUnderLawOrContractAtReferenceTime

example : borrowingTotal ⟨7, 8⟩ = 15 := by decide

def netBalance (h : HoldingAmounts) (b : BorrowingAmounts) : Int :=
  Int.ofNat (holdingTotal h) - Int.ofNat (borrowingTotal b)

example : netBalance ⟨12, 3, 4, 5⟩ ⟨7, 8⟩ = 9 := by decide
example : netBalance ⟨1, 2, 3, 4⟩ ⟨7, 8⟩ = -5 := by decide
example : netBalance ⟨1, 2, 3, 4⟩ ⟨5, 5⟩ = 0 := by decide

def negativeRatio (dailyNetBalance : Int) (listedIssuedCount : Nat) : Bool :=
  decide (dailyNetBalance < 0 ∧ 0 < listedIssuedCount)

example : negativeRatio (-1) 10000 = true := by decide
example : negativeRatio 0 10000 = false := by decide
example : negativeRatio 1 10000 = false := by decide
example : negativeRatio (-1) 0 = false := by decide

def ratioMagnitudeAtLeastOneTenThousandth (dailyNetBalance : Int) (listedIssuedCount : Nat) : Bool :=
  decide (0 < listedIssuedCount ∧ listedIssuedCount ≤ dailyNetBalance.natAbs * 10000)

example : ratioMagnitudeAtLeastOneTenThousandth (-1) 10000 = true := by decide
example : ratioMagnitudeAtLeastOneTenThousandth (-2) 10000 = true := by decide
example : ratioMagnitudeAtLeastOneTenThousandth (-1) 10001 = false := by decide
example : ratioMagnitudeAtLeastOneTenThousandth (-1) 0 = false := by decide

def dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion (dailyValuation : Int) : Bool :=
  decide (100000000 ≤ dailyValuation)

example : dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion 100000000 = true := by decide
example : dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion 100000001 = true := by decide
example : dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion 99999999 = false := by decide

def dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion (dailyValuation : Int) : Bool :=
  decide (1000000000 ≤ dailyValuation)

example : dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion 1000000000 = true := by decide
example : dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion 1000000001 = true := by decide
example : dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion 999999999 = false := by decide

structure ThresholdFacts where
  dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative : Bool
  absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth : Bool
  dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion : Bool
  dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion : Bool
  deriving Inhabited

def reportThresholdItemOne (f : ThresholdFacts) : Bool :=
  f.dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative && f.absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth && f.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion

example : reportThresholdItemOne ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = true := by decide
example : reportThresholdItemOne ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true } : ThresholdFacts) = false := by decide
example : reportThresholdItemOne ({ (default : ThresholdFacts) with absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = false := by decide
example : reportThresholdItemOne ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = false := by decide

def reportThresholdItemTwo (f : ThresholdFacts) : Bool :=
  f.dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative && f.dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion

example : reportThresholdItemTwo ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true } : ThresholdFacts) = true := by decide
example : reportThresholdItemTwo ({ (default : ThresholdFacts) with dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true } : ThresholdFacts) = false := by decide
example : reportThresholdItemTwo ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true } : ThresholdFacts) = false := by decide

def reportThreshold (f : ThresholdFacts) : Bool :=
  reportThresholdItemOne f || reportThresholdItemTwo f

example : reportThreshold ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = true := by decide
example : reportThreshold ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = true := by decide
example : reportThreshold ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true } : ThresholdFacts) = false := by decide
example : reportThreshold ({ (default : ThresholdFacts) with dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = false := by decide

def reportRequired (shortSoldListedSecurityUnderArticle180Exception : Bool) (e : ExcludedTradeFacts) (t : ThresholdFacts) : Bool :=
  sellerEligible shortSoldListedSecurityUnderArticle180Exception e && reportThreshold t

example : reportRequired true ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = true := by decide
example : reportRequired true ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion := true } : ThresholdFacts) = true := by decide
example : reportRequired false ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true } : ThresholdFacts) = false := by decide
example : reportRequired true ({ (default : ExcludedTradeFacts) with nonListedShareSecurityTrade := true } : ExcludedTradeFacts) ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion := true } : ThresholdFacts) = false := by decide
example : reportRequired true ({ (default : ExcludedTradeFacts) with listedShareTrade := true } : ExcludedTradeFacts) ({ (default : ThresholdFacts) with dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative := true, absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth := true } : ThresholdFacts) = false := by decide

structure ReportDeliveryFacts where
  submittedToFsc : Bool
  submittedToExchangeWhereSecurityListed : Bool
  includesSellerNetBalance : Bool
  includesOtherRequiredReportMatters : Bool
  deriving Inhabited

def reportDeliveryComplete (f : ReportDeliveryFacts) : Bool :=
  f.submittedToFsc && f.submittedToExchangeWhereSecurityListed && f.includesSellerNetBalance && f.includesOtherRequiredReportMatters

example : reportDeliveryComplete ({ (default : ReportDeliveryFacts) with submittedToFsc := true, submittedToExchangeWhereSecurityListed := true, includesSellerNetBalance := true, includesOtherRequiredReportMatters := true } : ReportDeliveryFacts) = true := by decide
example : reportDeliveryComplete ({ (default : ReportDeliveryFacts) with submittedToFsc := true, includesSellerNetBalance := true, includesOtherRequiredReportMatters := true } : ReportDeliveryFacts) = false := by decide
example : reportDeliveryComplete ({ (default : ReportDeliveryFacts) with submittedToFsc := true, submittedToExchangeWhereSecurityListed := true, includesSellerNetBalance := true } : ReportDeliveryFacts) = false := by decide

structure CorrectionFacts where
  reportSubmittedUnderParagraphOne : Bool
  falseEntry : Bool
  falseDisplay : Bool
  omittedRequiredEntry : Bool
  correctionReasonPresented : Bool
  deriving Inhabited

def correctionOrderGrounds (f : CorrectionFacts) : Bool :=
  f.reportSubmittedUnderParagraphOne && (f.falseEntry || f.falseDisplay || f.omittedRequiredEntry)

example : correctionOrderGrounds ({ (default : CorrectionFacts) with reportSubmittedUnderParagraphOne := true, falseEntry := true } : CorrectionFacts) = true := by decide
example : correctionOrderGrounds ({ (default : CorrectionFacts) with reportSubmittedUnderParagraphOne := true, falseDisplay := true } : CorrectionFacts) = true := by decide
example : correctionOrderGrounds ({ (default : CorrectionFacts) with reportSubmittedUnderParagraphOne := true, omittedRequiredEntry := true } : CorrectionFacts) = true := by decide
example : correctionOrderGrounds ({ (default : CorrectionFacts) with reportSubmittedUnderParagraphOne := true } : CorrectionFacts) = false := by decide
example : correctionOrderGrounds ({ (default : CorrectionFacts) with falseEntry := true } : CorrectionFacts) = false := by decide

def correctionOrderConditions (f : CorrectionFacts) : Bool :=
  correctionOrderGrounds f && f.correctionReasonPresented

example : correctionOrderConditions ({ (default : CorrectionFacts) with reportSubmittedUnderParagraphOne := true, omittedRequiredEntry := true, correctionReasonPresented := true } : CorrectionFacts) = true := by decide
example : correctionOrderConditions ({ (default : CorrectionFacts) with reportSubmittedUnderParagraphOne := true, falseEntry := true } : CorrectionFacts) = false := by decide
example : correctionOrderConditions ({ (default : CorrectionFacts) with correctionReasonPresented := true } : CorrectionFacts) = false := by decide

structure RetentionFacts where
  professionalInvestor : Bool
  reportDutyUnderParagraphOne : Bool
  calculationRecordsRetainedForPrescribedPeriod : Bool
  fscRequestedCalculationRecords : Bool
  submittedCalculationRecordsWithoutDelay : Bool
  deriving Inhabited

def retentionRequired (f : RetentionFacts) : Bool :=
  f.professionalInvestor && f.reportDutyUnderParagraphOne

example : retentionRequired ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true } : RetentionFacts) = true := by decide
example : retentionRequired ({ (default : RetentionFacts) with professionalInvestor := true } : RetentionFacts) = false := by decide
example : retentionRequired ({ (default : RetentionFacts) with reportDutyUnderParagraphOne := true } : RetentionFacts) = false := by decide

def retentionCompleted (f : RetentionFacts) : Bool :=
  !(retentionRequired f) ||
  f.calculationRecordsRetainedForPrescribedPeriod

example : retentionCompleted ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true, calculationRecordsRetainedForPrescribedPeriod := true } : RetentionFacts) = true := by decide
example : retentionCompleted ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true } : RetentionFacts) = false := by decide
example : retentionCompleted ({ (default : RetentionFacts) with calculationRecordsRetainedForPrescribedPeriod := true } : RetentionFacts) = true := by decide

def recordSubmissionRequired (f : RetentionFacts) : Bool :=
  retentionRequired f && f.fscRequestedCalculationRecords

example : recordSubmissionRequired ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true, fscRequestedCalculationRecords := true } : RetentionFacts) = true := by decide
example : recordSubmissionRequired ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true } : RetentionFacts) = false := by decide
example : recordSubmissionRequired ({ (default : RetentionFacts) with reportDutyUnderParagraphOne := true, fscRequestedCalculationRecords := true } : RetentionFacts) = false := by decide
example : recordSubmissionRequired ({ (default : RetentionFacts) with professionalInvestor := true, fscRequestedCalculationRecords := true } : RetentionFacts) = false := by decide

def promptRecordSubmission (f : RetentionFacts) : Bool :=
  !(recordSubmissionRequired f) ||
  f.submittedCalculationRecordsWithoutDelay

example : promptRecordSubmission ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true, fscRequestedCalculationRecords := true, submittedCalculationRecordsWithoutDelay := true } : RetentionFacts) = true := by decide
example : promptRecordSubmission ({ (default : RetentionFacts) with professionalInvestor := true, reportDutyUnderParagraphOne := true, fscRequestedCalculationRecords := true } : RetentionFacts) = false := by decide
example : promptRecordSubmission ({ (default : RetentionFacts) with professionalInvestor := true, fscRequestedCalculationRecords := true, submittedCalculationRecordsWithoutDelay := true } : RetentionFacts) = true := by decide

end KR.Act_010513.Art_180_2
