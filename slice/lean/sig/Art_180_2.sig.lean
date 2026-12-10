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

-- nodes: KR:decree:010817:20261209#208_2-1-2
def excludedLiquidityMarketMakingTrade (f : ExcludedTradeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-1-3
def excludedHedgingTrade (f : ExcludedTradeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-1-4
def excludedOtherTrade (f : ExcludedTradeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-1 KR:decree:010817:20261209#208_2-1-1 KR:decree:010817:20261209#208_2-1-2 KR:decree:010817:20261209#208_2-1-3 KR:decree:010817:20261209#208_2-1-4
def excludedTrade (f : ExcludedTradeFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_2-1 KR:decree:010817:20261209#208_2-1
def sellerEligible (shortSoldListedSecurityUnderArticle180Exception : Bool) (f : ExcludedTradeFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-2
def retentionYears : Nat :=
  5

-- nodes: KR:act:010513:20261209#180_2-3 KR:decree:010817:20261209#208_2-2
def retentionPeriodMet (completedRetentionYears : Nat) : Bool :=
  BODY

structure OwnAccountFacts where
  ownedForOwnAccountRegardlessOfName : Bool
  acquisitionOrDisposalAuthorityExercisedByOtherUnderLawOrContract : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208_2-3-1-1
def ownAccountCountable (f : OwnAccountFacts) : Bool :=
  BODY

structure HoldingAmounts where
  sellerOwnAccountSecurityQuantityAtReferenceTimeRegardlessOfNameExcludingAcquisitionOrDisposalAuthorityExercisedByOthersUnderLawOrContract : Nat
  sellerSecurityQuantityOnLoanToOthersUnderLawOrContractAtReferenceTime : Nat
  sellerSecurityQuantityAtReferenceTimeCorrespondingToAcquisitionOrDisposalAuthorityForOthersUnderLawOrContract : Nat
  sellerOtherSecurityQuantityReceivableUnderLawOrContractAtReferenceTime : Nat
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208_2-3-1 KR:decree:010817:20261209#208_2-3-1-1 KR:decree:010817:20261209#208_2-3-1-2 KR:decree:010817:20261209#208_2-3-1-3 KR:decree:010817:20261209#208_2-3-1-4
def holdingTotal (f : HoldingAmounts) : Nat :=
  f.sellerOwnAccountSecurityQuantityAtReferenceTimeRegardlessOfNameExcludingAcquisitionOrDisposalAuthorityExercisedByOthersUnderLawOrContract + f.sellerSecurityQuantityOnLoanToOthersUnderLawOrContractAtReferenceTime +
    f.sellerSecurityQuantityAtReferenceTimeCorrespondingToAcquisitionOrDisposalAuthorityForOthersUnderLawOrContract + f.sellerOtherSecurityQuantityReceivableUnderLawOrContractAtReferenceTime

structure BorrowedSecurityFacts where
  borrowedBeforeReferenceTime : Bool
  notRepaidAtReferenceTime : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208_2-3-2-1
def unrepaidBorrowingCountable (f : BorrowedSecurityFacts) : Bool :=
  BODY

structure BorrowingAmounts where
  quantityBorrowedBeforeAndNotRepaidAtReferenceTime : Nat
  sellerOtherSecurityQuantityOwedForDeliveryUnderLawOrContractAtReferenceTime : Nat
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208_2-3-2 KR:decree:010817:20261209#208_2-3-2-1 KR:decree:010817:20261209#208_2-3-2-2
def borrowingTotal (f : BorrowingAmounts) : Nat :=
  f.quantityBorrowedBeforeAndNotRepaidAtReferenceTime + f.sellerOtherSecurityQuantityOwedForDeliveryUnderLawOrContractAtReferenceTime

-- nodes: KR:decree:010817:20261209#208_2-3 KR:decree:010817:20261209#208_2-3-1 KR:decree:010817:20261209#208_2-3-2
def netBalance (h : HoldingAmounts) (b : BorrowingAmounts) : Int :=
  Int.ofNat (holdingTotal h) - Int.ofNat (borrowingTotal b)

-- nodes: KR:decree:010817:20261209#208_2-4-1 KR:decree:010817:20261209#208_2-4-2
def negativeRatio (dailyNetBalance : Int) (listedIssuedCount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-4-1
def ratioMagnitudeAtLeastOneTenThousandth (dailyNetBalance : Int) (listedIssuedCount : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-4-1
def dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion (dailyValuation : Int) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-4-2
def dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion (dailyValuation : Int) : Bool :=
  BODY

structure ThresholdFacts where
  dailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeIsNegative : Bool
  absoluteDailyNetBalanceRatioToIssueSpecificIssuedCountListedAtReferenceTimeAtLeastOneTenThousandth : Bool
  dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneHundredMillion : Bool
  dailyNetBalanceValuationUnderFscNotifiedMethodAtLeastOneBillion : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208_2-4-1
def reportThresholdItemOne (f : ThresholdFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-4-2
def reportThresholdItemTwo (f : ThresholdFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208_2-4 KR:decree:010817:20261209#208_2-4-1 KR:decree:010817:20261209#208_2-4-2
def reportThreshold (f : ThresholdFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_2-1 KR:act:010513:20261209#180_2-4 KR:decree:010817:20261209#208_2-1 KR:decree:010817:20261209#208_2-4
def reportRequired (shortSoldListedSecurityUnderArticle180Exception : Bool) (e : ExcludedTradeFacts) (t : ThresholdFacts) : Bool :=
  BODY

structure ReportDeliveryFacts where
  submittedToFsc : Bool
  submittedToExchangeWhereSecurityListed : Bool
  includesSellerNetBalance : Bool
  includesOtherRequiredReportMatters : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180_2-1 KR:decree:010817:20261209#208_2-4
def reportDeliveryComplete (f : ReportDeliveryFacts) : Bool :=
  BODY

structure CorrectionFacts where
  reportSubmittedUnderParagraphOne : Bool
  falseEntry : Bool
  falseDisplay : Bool
  omittedRequiredEntry : Bool
  correctionReasonPresented : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180_2-2
def correctionOrderGrounds (f : CorrectionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_2-2
def correctionOrderConditions (f : CorrectionFacts) : Bool :=
  BODY

structure RetentionFacts where
  professionalInvestor : Bool
  reportDutyUnderParagraphOne : Bool
  calculationRecordsRetainedForPrescribedPeriod : Bool
  fscRequestedCalculationRecords : Bool
  submittedCalculationRecordsWithoutDelay : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180_2-3
def retentionRequired (f : RetentionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_2-3 KR:decree:010817:20261209#208_2-2
def retentionCompleted (f : RetentionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_2-3
def recordSubmissionRequired (f : RetentionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180_2-3
def promptRecordSubmission (f : RetentionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_180_2
