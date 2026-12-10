/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=172 block_sha256=dff5a37dbef248b3d8d238eb25b93a982debe9dbeabc31930d006c3fbeab080c
@source law_id=010817 mst=292487 ef_yd=20261209 article=194 block_sha256=9a08dd88d160e93c7fc0a819989979e716322973d1ea0b1e8c5d86c6425a5538
@source law_id=010817 mst=292487 ef_yd=20261209 article=195 block_sha256=540fe76ebb558b02feb90a677f974f3f2e2de72e24862e7629fd3ecb1cc3ef3e
@source law_id=010817 mst=292487 ef_yd=20261209 article=196 block_sha256=3e5e1451ff0cf665039a9929245b4ae5c84c8771c520070d0acc81fdd1ca53df
@source law_id=010817 mst=292487 ef_yd=20261209 article=197 block_sha256=4e67a8f550497bc56d68b842d369893312e0d0ed701b88abd8a5c20d1b78dc7c
@source law_id=010817 mst=292487 ef_yd=20261209 article=198 block_sha256=72770fd63535fec27fcf5894fb3d7f41a31840e04c0be32ad59fcdb5e55f8694
@source law_id=010817 mst=292487 ef_yd=20261209 article=199 block_sha256=4f34ef8a3889e8f40ab2887f92ef3a280f36986eb27f672960d919b25b3bcca0
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_172

open LawSlice

structure EmployeeFacts where
  engagedInIssuerArticle161Paragraph1MatterPreparationChangePromotionDisclosureOrRelatedWork : Bool
  engagedInIssuerFinanceAccountingPlanningOrResearchAndDevelopmentWork : Bool
  recognizedBySfc : Bool

def employeeEligible (f : EmployeeFacts) : Bool :=
  (f.engagedInIssuerArticle161Paragraph1MatterPreparationChangePromotionDisclosureOrRelatedWork || f.engagedInIssuerFinanceAccountingPlanningOrResearchAndDevelopmentWork) && f.recognizedBySfc

example : employeeEligible ⟨true, false, true⟩ = true := by decide
example : employeeEligible ⟨false, true, true⟩ = true := by decide
example : employeeEligible ⟨true, true, false⟩ = false := by decide
example : employeeEligible ⟨false, false, true⟩ = false := by decide

inductive Subject where
  | officer
  | employee (facts : EmployeeFacts)
  | majorShareholder (atBuy atSell : Bool)
  | other

def subjectEligible (listedIssuer : Bool) (subject : Subject) : Bool :=
  listedIssuer && (match subject with
  | .officer => true
  | .employee f => employeeEligible f
  | .majorShareholder _ _ => true
  | .other => false)

example : subjectEligible true .officer = true := by decide
example : subjectEligible true (.employee ⟨false, true, true⟩) = true := by decide
example : subjectEligible true (.majorShareholder true true) = true := by decide
example : subjectEligible true .other = false := by decide
example : subjectEligible false .officer = false := by decide

inductive DebtForm where
  | convertible
  | warrant
  | profitParticipation
  | exchangeable (issuerEquityOrDepositary itemABCOrDepositary : Bool)
  | other

inductive SecurityForm where
  | debt (form : DebtForm)
  | beneficiary
  | derivativeLinked
  | other

def excludedBy196 (form : SecurityForm) (onlyUnderlyingItems123 : Bool) : Bool :=
  match form with
  | .debt .convertible => false
  | .debt .warrant => false
  | .debt .profitParticipation => false
  | .debt (.exchangeable issuerEquityOrDepositary itemABCOrDepositary) =>
      !(issuerEquityOrDepositary || itemABCOrDepositary)
  | .debt .other => true
  | .beneficiary => true
  | .derivativeLinked => !onlyUnderlyingItems123
  | .other => false

example : excludedBy196 (.debt .other) false = true := by decide
example : excludedBy196 (.debt .convertible) false = false := by decide
example : excludedBy196 (.debt .warrant) false = false := by decide
example : excludedBy196 (.debt .profitParticipation) false = false := by decide
example : excludedBy196 (.debt (.exchangeable false false)) false = true := by decide
example : excludedBy196 (.debt (.exchangeable true false)) false = false := by decide
example : excludedBy196 (.debt (.exchangeable false true)) false = false := by decide
example : excludedBy196 .beneficiary false = true := by decide
example : excludedBy196 .derivativeLinked false = true := by decide
example : excludedBy196 .derivativeLinked true = false := by decide

structure SecurityFacts where
  issuerIssuedSecurity : Bool
  form : SecurityForm
  depositaryRelatedToItem1 : Bool
  otherIssuerExchangeBondForItem1Or2 : Bool
  financialProductOnlyUnderlyingItems123 : Bool

def specificSecurity (f : SecurityFacts) : Bool :=
  (f.issuerIssuedSecurity && !(excludedBy196 f.form f.financialProductOnlyUnderlyingItems123)) ||
  f.depositaryRelatedToItem1 ||
  f.otherIssuerExchangeBondForItem1Or2 ||
  f.financialProductOnlyUnderlyingItems123

example : specificSecurity ⟨true, .other, false, false, false⟩ = true := by decide
example : specificSecurity ⟨false, .other, true, false, false⟩ = true := by decide
example : specificSecurity ⟨false, .other, false, true, false⟩ = true := by decide
example : specificSecurity ⟨false, .derivativeLinked, false, false, true⟩ = true := by decide
example : specificSecurity ⟨true, .beneficiary, false, false, false⟩ = false := by decide
example : specificSecurity ⟨false, .other, false, false, false⟩ = false := by decide

inductive TradeSide where
  | buy
  | sell
  | other

def oppositeWithinSixMonths (first second : TradeSide) (withinSixMonthsIncludingFirstDay : Bool) : Bool :=
  withinSixMonthsIncludingFirstDay && (match first, second with
  | .buy, .sell => true
  | .sell, .buy => true
  | _, _ => false)

example : oppositeWithinSixMonths .buy .sell true = true := by decide
example : oppositeWithinSixMonths .sell .buy true = true := by decide
example : oppositeWithinSixMonths .buy .buy true = false := by decide
example : oppositeWithinSixMonths .buy .sell false = false := by decide

inductive TradeOrder where
  | buyThenSell
  | sellThenBuy

-- The two dates and final prices are supplied by the caller.
def sameKindDifferentIssuePrices (order : TradeOrder) (buyPrice sellPrice
    buyFinalOnSellDate sellFinalOnBuyDate : Money) : Money × Money :=
  match order with
  | .buyThenSell => (buyPrice, buyFinalOnSellDate)
  | .sellThenBuy => (sellFinalOnBuyDate, sellPrice)

example : sameKindDifferentIssuePrices .buyThenSell 100 150 130 90 = (100, 130) := by decide
example : sameKindDifferentIssuePrices .sellThenBuy 100 150 130 90 = (90, 150) := by decide

inductive PriceBasis where
  | supplied (buyPrice sellPrice : Money)
  | sameKindDifferentIssue (order : TradeOrder)
      (buyPrice sellPrice buyFinalOnSellDate sellFinalOnBuyDate : Money)

def unitPrices (p : PriceBasis) : Money × Money :=
  match p with
  | .supplied buyPrice sellPrice => (buyPrice, sellPrice)
  | .sameKindDifferentIssue order buyPrice sellPrice buyFinalOnSellDate sellFinalOnBuyDate =>
      sameKindDifferentIssuePrices order buyPrice sellPrice buyFinalOnSellDate sellFinalOnBuyDate

example : unitPrices (.supplied 100 150) = (100, 150) := by decide
example : unitPrices (.sameKindDifferentIssue .buyThenSell 100 150 130 90) = (100, 130) := by decide

structure ProfitFacts where
  prices : PriceBasis
  buyQuantityConvertedForKindAndAdjustedForExRightsBySfcMethod : Nat
  sellQuantityConvertedForKindAndAdjustedForExRightsBySfcMethod : Nat
  matchedQuantityTradingFees : Money
  matchedQuantitySecuritiesTransactionTax : Money
  matchedQuantityRuralSpecialTax : Money

def profitAmount (f : ProfitFacts) : Money :=
  let (buyPrice, sellPrice) := unitPrices f.prices
  (sellPrice - buyPrice) * Int.ofNat (min f.buyQuantityConvertedForKindAndAdjustedForExRightsBySfcMethod f.sellQuantityConvertedForKindAndAdjustedForExRightsBySfcMethod) -
  f.matchedQuantityTradingFees - f.matchedQuantitySecuritiesTransactionTax - f.matchedQuantityRuralSpecialTax

example : profitAmount ⟨.supplied 100 150, 4, 3, 10, 5, 2⟩ = 133 := by decide
example : profitAmount ⟨.supplied 100 100, 2, 2, 1, 0, 0⟩ = -1 := by decide
example : profitAmount ⟨.sameKindDifferentIssue .buyThenSell 100 150 130 90,
    4, 3, 10, 5, 2⟩ = 73 := by decide

-- The caller supplies the pairs in the statutory matching order, including residual quantities.
-- Prices and quantities requiring a notice-based conversion are supplied after conversion.
structure ProfitCalculation where
  pairsMatchedWithinSixMonthsEarliestFirstForMultipleOppositeTradesWithResidualRematching : List ProfitFacts

def calculatedProfit (f : ProfitCalculation) : Money :=
  f.pairsMatchedWithinSixMonthsEarliestFirstForMultipleOppositeTradesWithResidualRematching.foldl (fun total pair => total + max 0 (profitAmount pair)) 0

example : calculatedProfit ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩,
    ⟨.supplied 100 100, 2, 2, 1, 0, 0⟩]⟩ = 133 := by decide
example : calculatedProfit ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩,
    ⟨.supplied 100 120, 1, 1, 0, 0, 0⟩]⟩ = 153 := by decide

def hasProfit (f : ProfitCalculation) : Bool :=
  decide (0 < calculatedProfit f)

example : hasProfit ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩]⟩ = true := by decide
example : hasProfit ⟨[⟨.supplied 100 100, 2, 2, 1, 0, 0⟩]⟩ = false := by decide

-- Each field supplies the facts of the corresponding item of Decree Art. 198.
inductive ExceptionCase where
  | inevitableByLaw
  | tradePursuantToGovernmentApprovalOrWrittenGuidanceOrRecommendation
  | stabilizationOrMarketMaking
  | underwritingAcquisitionOrDisposal
  | stockAcquiredByExerciseOfStockOption
  | stockAcquiredByExerciseOfOwnedEquitySecuritiesSubscriptionRightsConvertibleBondsOrBondsWithWarrants
  | item1SecuritiesAcquiredByTerminationOfItem2DepositaryAgreement
  | securitiesAcquiredByExerciseOfItem1Decree196Item1dOrItem3ExchangeBonds
  | specificSecuritiesAcquiredBySubscriptionToPublicOrSecondaryOffering
  | employeeShareholding
  | appraisalRights
  | stockEtcDisposedByTenderingInTenderOffer
  | sfcRecognizedNoRisk
  deriving DecidableEq, Repr

structure ExceptionFacts where
  inevitableByLaw : Bool
  tradePursuantToGovernmentApprovalOrWrittenGuidanceOrRecommendation : Bool
  stabilizationOrMarketMaking : Bool
  underwritingAcquisitionOrDisposal : Bool
  stockAcquiredByExerciseOfStockOption : Bool
  stockAcquiredByExerciseOfOwnedEquitySecuritiesSubscriptionRightsConvertibleBondsOrBondsWithWarrants : Bool
  item1SecuritiesAcquiredByTerminationOfItem2DepositaryAgreement : Bool
  securitiesAcquiredByExerciseOfItem1Decree196Item1dOrItem3ExchangeBonds : Bool
  specificSecuritiesAcquiredBySubscriptionToPublicOrSecondaryOffering : Bool
  companySharesAcquiredByEmployeeShareAssociationMemberThroughAssociationUnderLaborWelfareActArticles36To39Or44 : Bool
  employeeSharesHeldThroughTrusteeUnderLaborWelfareActArticle43 : Bool
  appraisalRights : Bool
  stockEtcDisposedByTenderingInTenderOffer : Bool
  noRiskOfUsingMaterialUndisclosedInformation : Bool
  recognizedBySfc : Bool

def exceptionCaseHolds (f : ExceptionFacts) (c : ExceptionCase) : Bool :=
  match c with
  | .inevitableByLaw => f.inevitableByLaw
  | .tradePursuantToGovernmentApprovalOrWrittenGuidanceOrRecommendation => f.tradePursuantToGovernmentApprovalOrWrittenGuidanceOrRecommendation
  | .stabilizationOrMarketMaking => f.stabilizationOrMarketMaking
  | .underwritingAcquisitionOrDisposal => f.underwritingAcquisitionOrDisposal
  | .stockAcquiredByExerciseOfStockOption => f.stockAcquiredByExerciseOfStockOption
  | .stockAcquiredByExerciseOfOwnedEquitySecuritiesSubscriptionRightsConvertibleBondsOrBondsWithWarrants => f.stockAcquiredByExerciseOfOwnedEquitySecuritiesSubscriptionRightsConvertibleBondsOrBondsWithWarrants
  | .item1SecuritiesAcquiredByTerminationOfItem2DepositaryAgreement => f.item1SecuritiesAcquiredByTerminationOfItem2DepositaryAgreement
  | .securitiesAcquiredByExerciseOfItem1Decree196Item1dOrItem3ExchangeBonds => f.securitiesAcquiredByExerciseOfItem1Decree196Item1dOrItem3ExchangeBonds
  | .specificSecuritiesAcquiredBySubscriptionToPublicOrSecondaryOffering => f.specificSecuritiesAcquiredBySubscriptionToPublicOrSecondaryOffering
  | .employeeShareholding => f.companySharesAcquiredByEmployeeShareAssociationMemberThroughAssociationUnderLaborWelfareActArticles36To39Or44 && f.employeeSharesHeldThroughTrusteeUnderLaborWelfareActArticle43
  | .appraisalRights => f.appraisalRights
  | .stockEtcDisposedByTenderingInTenderOffer => f.stockEtcDisposedByTenderingInTenderOffer
  | .sfcRecognizedNoRisk => f.noRiskOfUsingMaterialUndisclosedInformation && f.recognizedBySfc

def excludedBy198 (f : ExceptionFacts) : Bool :=
  [.inevitableByLaw, .tradePursuantToGovernmentApprovalOrWrittenGuidanceOrRecommendation, .stabilizationOrMarketMaking, .underwritingAcquisitionOrDisposal, .stockAcquiredByExerciseOfStockOption, .stockAcquiredByExerciseOfOwnedEquitySecuritiesSubscriptionRightsConvertibleBondsOrBondsWithWarrants, .item1SecuritiesAcquiredByTerminationOfItem2DepositaryAgreement, .securitiesAcquiredByExerciseOfItem1Decree196Item1dOrItem3ExchangeBonds, .specificSecuritiesAcquiredBySubscriptionToPublicOrSecondaryOffering, .employeeShareholding, .appraisalRights, .stockEtcDisposedByTenderingInTenderOffer, .sfcRecognizedNoRisk].any (exceptionCaseHolds f)

private def noExceptionFacts : ExceptionFacts :=
  ⟨false, false, false, false, false, false, false, false, false, false, false, false, false, false, false⟩

example : exceptionCaseHolds { noExceptionFacts with stockAcquiredByExerciseOfStockOption := true } .stockAcquiredByExerciseOfStockOption = true := by decide
example : exceptionCaseHolds noExceptionFacts .stockAcquiredByExerciseOfStockOption = false := by decide

example : excludedBy198 { noExceptionFacts with inevitableByLaw := true } = true := by decide
example : excludedBy198 { noExceptionFacts with tradePursuantToGovernmentApprovalOrWrittenGuidanceOrRecommendation := true } = true := by decide
example : excludedBy198 { noExceptionFacts with stabilizationOrMarketMaking := true } = true := by decide
example : excludedBy198 { noExceptionFacts with underwritingAcquisitionOrDisposal := true } = true := by decide
example : excludedBy198 { noExceptionFacts with stockAcquiredByExerciseOfStockOption := true } = true := by decide
example : excludedBy198 { noExceptionFacts with stockAcquiredByExerciseOfOwnedEquitySecuritiesSubscriptionRightsConvertibleBondsOrBondsWithWarrants := true } = true := by decide
example : excludedBy198 { noExceptionFacts with item1SecuritiesAcquiredByTerminationOfItem2DepositaryAgreement := true } = true := by decide
example : excludedBy198 { noExceptionFacts with securitiesAcquiredByExerciseOfItem1Decree196Item1dOrItem3ExchangeBonds := true } = true := by decide
example : excludedBy198 { noExceptionFacts with specificSecuritiesAcquiredBySubscriptionToPublicOrSecondaryOffering := true } = true := by decide
example : excludedBy198 { noExceptionFacts with appraisalRights := true } = true := by decide
example : excludedBy198 { noExceptionFacts with stockEtcDisposedByTenderingInTenderOffer := true } = true := by decide
example : excludedBy198
  { noExceptionFacts with companySharesAcquiredByEmployeeShareAssociationMemberThroughAssociationUnderLaborWelfareActArticles36To39Or44 := true, employeeSharesHeldThroughTrusteeUnderLaborWelfareActArticle43 := true } = true := by decide
example : excludedBy198 { noExceptionFacts with companySharesAcquiredByEmployeeShareAssociationMemberThroughAssociationUnderLaborWelfareActArticles36To39Or44 := true } = false := by decide
example : excludedBy198 { noExceptionFacts with employeeSharesHeldThroughTrusteeUnderLaborWelfareActArticle43 := true } = false := by decide
example : excludedBy198
  { noExceptionFacts with noRiskOfUsingMaterialUndisclosedInformation := true, recognizedBySfc := true } = true := by decide
example : excludedBy198 { noExceptionFacts with noRiskOfUsingMaterialUndisclosedInformation := true } = false := by decide
example : excludedBy198 { noExceptionFacts with recognizedBySfc := true } = false := by decide
example : excludedBy198 noExceptionFacts = false := by decide

def majorShareholderExcluded (subject : Subject) : Bool :=
  match subject with
  | .majorShareholder atBuy atSell => !(atBuy && atSell)
  | _ => false

example : majorShareholderExcluded (.majorShareholder true false) = true := by decide
example : majorShareholderExcluded (.majorShareholder false true) = true := by decide
example : majorShareholderExcluded (.majorShareholder true true) = false := by decide
example : majorShareholderExcluded .officer = false := by decide

def excludedFromParagraph1 (subject : Subject) (facts : ExceptionFacts) : Bool :=
  excludedBy198 facts || majorShareholderExcluded subject

example : excludedFromParagraph1 .officer { noExceptionFacts with stockAcquiredByExerciseOfStockOption := true } = true := by decide
example : excludedFromParagraph1 (.majorShareholder false true) noExceptionFacts = true := by decide
example : excludedFromParagraph1 .officer noExceptionFacts = false := by decide

structure DealerFacts where
  isInvestmentDealer : Bool
  underwroteOfferedSpecificSecurities : Bool
  withinThreeMonthsOfContract : Bool
  stabilizationOrMarketMaking : Bool
  withinStabilizationOrMarketMakingPeriod : Bool

-- The two exception facts explicitly named by Art. 199 are kept separate from its period facts.
def dealerExtension (f : DealerFacts) (listedIssuer : Bool)
    (first second : TradeSide) (withinSixMonthsIncludingFirstDay : Bool) (exceptions : ExceptionFacts) : Bool :=
  listedIssuer && f.isInvestmentDealer && f.underwroteOfferedSpecificSecurities &&
  oppositeWithinSixMonths first second withinSixMonthsIncludingFirstDay &&
  (if f.stabilizationOrMarketMaking then
    f.withinStabilizationOrMarketMakingPeriod && !(exceptionCaseHolds exceptions .stabilizationOrMarketMaking)
  else
    f.withinThreeMonthsOfContract && !(exceptionCaseHolds exceptions .underwritingAcquisitionOrDisposal))

example : dealerExtension ⟨true, true, true, false, false⟩ true .buy .sell true noExceptionFacts = true := by decide
example : dealerExtension ⟨true, true, true, false, false⟩ true .buy .sell true
    { noExceptionFacts with underwritingAcquisitionOrDisposal := true } = false := by decide
example : dealerExtension ⟨true, true, false, true, true⟩ true .sell .buy true noExceptionFacts = true := by decide
example : dealerExtension ⟨true, true, false, true, true⟩ true .sell .buy true
    { noExceptionFacts with stabilizationOrMarketMaking := true } = false := by decide
example : dealerExtension ⟨true, true, true, false, false⟩ true .buy .sell false noExceptionFacts = false := by decide

inductive ClaimSubject where
  | insider (subject : Subject)
  | dealer (facts : DealerFacts)

structure ClaimFacts where
  listedIssuer : Bool
  subject : ClaimSubject
  buySecurity : SecurityFacts
  sellSecurity : SecurityFacts
  firstSideIncludingDeemedBuyFromRightsExerciseCounterpartySale : TradeSide
  secondSideIncludingDeemedSellFromPurchaseWithExercisableRights : TradeSide
  withinSixMonthsIncludingFirstDay : Bool
  profit : ProfitCalculation
  exceptions : ExceptionFacts

def claimRequirements (f : ClaimFacts) : Bool :=
  (match f.subject with
    | .insider subject =>
      subjectEligible f.listedIssuer subject && !(excludedFromParagraph1 subject f.exceptions)
    | .dealer facts =>
      dealerExtension facts f.listedIssuer f.firstSideIncludingDeemedBuyFromRightsExerciseCounterpartySale f.secondSideIncludingDeemedSellFromPurchaseWithExercisableRights f.withinSixMonthsIncludingFirstDay f.exceptions) &&
  specificSecurity f.buySecurity &&
  specificSecurity f.sellSecurity &&
  oppositeWithinSixMonths f.firstSideIncludingDeemedBuyFromRightsExerciseCounterpartySale f.secondSideIncludingDeemedSellFromPurchaseWithExercisableRights f.withinSixMonthsIncludingFirstDay &&
  hasProfit f.profit

example : claimRequirements
  ⟨true, .insider .officer,
    ⟨true, .other, false, false, false⟩,
    ⟨true, .other, false, false, false⟩,
    .buy, .sell, true, ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩]⟩, noExceptionFacts⟩ = true := by decide

example : claimRequirements
  ⟨true, .insider (.majorShareholder true false),
    ⟨true, .other, false, false, false⟩,
    ⟨true, .other, false, false, false⟩,
    .buy, .sell, true, ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩]⟩, noExceptionFacts⟩ = false := by decide

example : claimRequirements
  ⟨true, .insider .officer,
    ⟨true, .other, false, false, false⟩,
    ⟨true, .beneficiary, false, false, false⟩,
    .buy, .sell, true, ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩]⟩, noExceptionFacts⟩ = false := by decide

def shareholderDemand (shareholder claimBasis : Bool) : Bool :=
  shareholder && claimBasis

example : shareholderDemand true true = true := by decide
example : shareholderDemand true false = false := by decide

def shareholderSubrogation (shareholder claimBasis demandReceived twoMonthsElapsed
    claimedWithinTwoMonths : Bool) : Bool :=
  shareholderDemand shareholder claimBasis && demandReceived &&
  twoMonthsElapsed && !claimedWithinTwoMonths

example : shareholderSubrogation true true true true false = true := by decide
example : shareholderSubrogation true true true false false = false := by decide
example : shareholderSubrogation true true true true true = false := by decide

-- Art. 172(7) reuses the paragraph 1 and 2 functions through the dealer branch.
def dealerClaimRequirements (f : ClaimFacts) : Bool :=
  match f.subject with
  | .dealer _ => claimRequirements f
  | .insider _ => false

def dealerShareholderDemand (f : ClaimFacts) (shareholder : Bool) : Bool :=
  shareholderDemand shareholder (dealerClaimRequirements f)

def dealerShareholderSubrogation (f : ClaimFacts) (shareholder demandReceived
    twoMonthsElapsed claimedWithinTwoMonths : Bool) : Bool :=
  shareholderSubrogation shareholder (dealerClaimRequirements f) demandReceived
    twoMonthsElapsed claimedWithinTwoMonths

private def exampleDealerClaim : ClaimFacts :=
  ⟨true, .dealer ⟨true, true, true, false, false⟩,
    ⟨true, .other, false, false, false⟩, ⟨true, .other, false, false, false⟩,
    .buy, .sell, true, ⟨[⟨.supplied 100 150, 4, 3, 10, 5, 2⟩]⟩, noExceptionFacts⟩

example : dealerClaimRequirements exampleDealerClaim = true := by decide
example : dealerClaimRequirements { exampleDealerClaim with profit := ⟨[]⟩ } = false := by decide
example : dealerClaimRequirements { exampleDealerClaim with
    sellSecurity := ⟨true, .beneficiary, false, false, false⟩ } = false := by decide
example : dealerClaimRequirements { exampleDealerClaim with
    exceptions := { noExceptionFacts with underwritingAcquisitionOrDisposal := true } } = false := by decide
example : dealerClaimRequirements { exampleDealerClaim with subject := .insider .officer } = false := by decide
example : dealerShareholderDemand exampleDealerClaim true = true := by decide
example : dealerShareholderDemand exampleDealerClaim false = false := by decide
example : dealerShareholderSubrogation exampleDealerClaim true true true false = true := by decide
example : dealerShareholderSubrogation exampleDealerClaim true true true true = false := by decide
example : dealerShareholderSubrogation { exampleDealerClaim with profit := ⟨[]⟩ }
    true true true false = false := by decide

def notificationRequired (sfcKnowsOfParagraph1Profit : Bool) : Bool :=
  sfcKnowsOfParagraph1Profit

example : notificationRequired true = true := by decide
example : notificationRequired false = false := by decide

def disclosureRequired (noticeReceived : Bool) : Bool :=
  noticeReceived

example : disclosureRequired true = true := by decide
example : disclosureRequired false = false := by decide

inductive DisclosurePosition where
  | officer
  | employee
  | majorShareholder

structure DisclosureFacts where
  position : Option DisclosurePosition
  aggregatedAmountByPerson : Option Money
  noticeReceivedDate : Option Date
  companyClaimPlan : Option String
  statesShareholderIncludingNonShareEquityOrDepositaryHoldersDemandForShortSwingProfitReturnAndSubrogationIfIssuerDoesNotClaimWithinTwoMonthsOfDemandReceipt : Bool
  withoutDelay : Bool

def disclosureFieldsPresent (f : DisclosureFacts) : Bool :=
  f.position.isSome && f.aggregatedAmountByPerson.isSome &&
  f.noticeReceivedDate.isSome && f.companyClaimPlan.isSome &&
  f.statesShareholderIncludingNonShareEquityOrDepositaryHoldersDemandForShortSwingProfitReturnAndSubrogationIfIssuerDoesNotClaimWithinTwoMonthsOfDemandReceipt

def disclosureRequirements (f : DisclosureFacts) : Bool :=
  disclosureFieldsPresent f && f.withoutDelay

def disclosureViaWebsiteOrSimilar (f : DisclosureFacts) (viaWebsiteOrSimilar : Bool) : Bool :=
  disclosureRequirements f && viaWebsiteOrSimilar

private def exampleDisclosure : DisclosureFacts :=
  ⟨some .officer, some 133, some ⟨2026, 12, 9⟩, some "claim plan", true, true⟩

example : disclosureFieldsPresent exampleDisclosure = true := by decide
example : disclosureFieldsPresent { exampleDisclosure with position := none } = false := by decide
example : disclosureFieldsPresent { exampleDisclosure with aggregatedAmountByPerson := none } = false := by decide
example : disclosureFieldsPresent { exampleDisclosure with noticeReceivedDate := none } = false := by decide
example : disclosureFieldsPresent { exampleDisclosure with companyClaimPlan := none } = false := by decide
example : disclosureFieldsPresent { exampleDisclosure with statesShareholderIncludingNonShareEquityOrDepositaryHoldersDemandForShortSwingProfitReturnAndSubrogationIfIssuerDoesNotClaimWithinTwoMonthsOfDemandReceipt := false } = false := by decide
example : disclosureRequirements exampleDisclosure = true := by decide
example : disclosureRequirements { exampleDisclosure with withoutDelay := false } = false := by decide
example : disclosureViaWebsiteOrSimilar exampleDisclosure true = true := by decide
example : disclosureViaWebsiteOrSimilar exampleDisclosure false = false := by decide

def litigationCostsClaimable (shareholderFiled paragraph2Claim prevailed : Bool) : Bool :=
  shareholderFiled && paragraph2Claim && prevailed

example : litigationCostsClaimable true true true = true := by decide
example : litigationCostsClaimable false true true = false := by decide
example : litigationCostsClaimable true false true = false := by decide
example : litigationCostsClaimable true true false = false := by decide

def rightExtinguished (existingRight twoYearsElapsed exercisedWithinTwoYears : Bool) : Bool :=
  existingRight && twoYearsElapsed && !exercisedWithinTwoYears

example : rightExtinguished true true false = true := by decide
example : rightExtinguished true false false = false := by decide
example : rightExtinguished true true true = false := by decide

end KR.Act_010513.Art_172
