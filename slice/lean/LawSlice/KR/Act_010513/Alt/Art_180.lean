-- 나 쪽(Gemini 4 Neon. AIS 요청 한도로 6묶음은 웹 제미나이로 받음)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 7묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_180

namespace KR.Act_010513.Art_180.Alt

open LawSlice
open KR.Act_010513.Art_180

def bondSecurity (f : SecurityFacts) : Bool :=
  f.convertibleBond || f.warrantBond || f.profitParticipationBond || f.exchangeableBond

def eligibleDepositaryReceipt (f : SecurityFacts) : Bool :=
  f.depositaryReceipt && f.relatedToItemsOneThroughFour

def prescribedSecurity (f : SecurityFacts) : Bool :=
  bondSecurity f || f.equitySecurity || f.beneficiarySecurity ||
    f.derivativeLinkedSecurity || eligibleDepositaryReceipt f

def prescribedPrice (f : BorrowedMethodFacts) : Bool :=
  if f.atsShortSale then f.priceUnderAtsRules else f.priceUnderExchangeMarketRules

def investorRoute (f : BorrowedMethodFacts) : Bool :=
  f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker || f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker

def investorNotification (f : BorrowedMethodFacts) : Bool :=
  if Alt.investorRoute f then
    f.investorNotifiedBrokerWhetherShort &&
      (!f.investorIsListedIssuerOfficerOrEmployee || f.investorNotifiedBrokerOfficerOrEmployee)
  else
    true

def brokerConfirmation (f : BorrowedMethodFacts) : Bool :=
  if Alt.investorRoute f && f.brokerReceivedInvestorSaleEntrustment then
    let rulesOk :=
      if f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker then
        f.brokerConfirmationUnderAtsRules
      else
        f.brokerConfirmationUnderExchangeRules
    f.brokerConfirmedWhetherShort && f.brokerConfirmedWhetherSettlementPossible && rulesOk
  else
    true

def brokerSettlementGuard (f : BorrowedMethodFacts) : Bool :=
  if Alt.investorRoute f && f.settlementFailureConcern then
    !f.brokerAcceptedShortEntrustment && !f.brokerPlacedShortOrder
  else
    true

def exchangeBrokerNotification (f : BorrowedMethodFacts) : Bool :=
  if f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker && f.brokerReceivedInvestorShortEntrustment then
    f.exchangeBrokerNotifiedExchangeThatSaleWasShort
  else
    true

def atsBrokerNotification (f : BorrowedMethodFacts) : Bool :=
  if f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker && f.atsShortSale && f.brokerReceivedInvestorShortEntrustment then
    f.atsBrokerNotifiedAtsThatSaleWasShort && f.atsNotifiedExchangeOfShortSaleDetails
  else
    true

def investorOrderMethod (f : BorrowedMethodFacts) : Bool :=
  investorRoute f &&
    investorNotification f &&
    brokerConfirmation f &&
    brokerSettlementGuard f &&
    exchangeBrokerNotification f &&
    atsBrokerNotification f

def exchangeMemberOrderMethod (f : BorrowedMethodFacts) : Bool :=
  f.exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder && f.memberNotifiedExchangeThatSaleWasShort

def atsParticipantOrderMethod (f : BorrowedMethodFacts) : Bool :=
  f.atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts &&
  f.participantNotifiedAtsThatSaleWasShort &&
  f.atsNotifiedExchangeOfShortSaleDetails

def prescribedBorrowedMethod (f : BorrowedMethodFacts) : Bool :=
  prescribedPrice f &&
  (investorOrderMethod f || exchangeMemberOrderMethod f || atsParticipantOrderMethod f)

def otherCustodyOrOwnershipSale (f : DecreeNonShortFacts) : Bool :=
  f.listedSecuritySale &&
  (f.heldAtCustodianOtherThanBrokerEntrustedWithSaleOrder || f.ownershipConfirmedByOtherMeans)

def lentSecurityReturnSale (f : DecreeNonShortFacts) : Bool :=
  f.saleOfLentListedSecurity &&
  f.returnConfirmed

def depositaryReceiptAcquisitionSale (f : DecreeNonShortFacts) : Bool :=
  f.saleOfDepositaryReceiptsToAcquireByDeposit
    && f.depositedItemsOneThroughFour

def otherDeliverySale (f : DecreeNonShortFacts) : Bool :=
  f.saleOfListedSecurityToReceiveByContractOrAgreementOrRightsExercise
    && f.prescribedByExchangeMarketRules

def prescribedNonShortCase (f : DecreeNonShortFacts) : Bool :=
  (otherCustodyOrOwnershipSale f
    || f.saleOfFundSecuritiesToReceiveByAdditionalIssuanceOfListedFund
    || f.saleOfListedSecuritiesToReceiveByEtfRedemption
    || f.saleOfListedSecuritiesToAcquireByDepositaryReceiptDepositContractTermination
    || lentSecurityReturnSale f
    || f.saleOfListedSecuritiesToReceiveByOffMarketTrade
    || depositaryReceiptAcquisitionSale f
    || otherDeliverySale f)
    && f.settlementPossibleBySettlementDate

def preSettlementPurchaseSale (f : NonShortFacts) : Bool :=
  f.saleOfListedSecurityWithPurchaseContractOnMarket
    && f.withinPurchasedQuantity
    && f.saleBeforeSettlementDate

def acquisitionRightsSale (f : NonShortFacts) : Bool :=
  f.saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar &&
    f.sharesListedBySettlementDate &&
    f.settlementPossibleBySettlementDate

def otherNonShortCase (f : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  f.noSettlementFailureConcern && prescribedNonShortCase g

def nonShortCase (f : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  preSettlementPurchaseSale f || acquisitionRightsSale f || otherNonShortCase f g

def shortSaleClassified (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  f.onSecuritiesMarketIncludingAts &&
    f.listedSecurity &&
    prescribedSecurity s &&
    (f.saleOfUnownedListedSecurity || f.saleToSettleWithBorrowedListedSecurity) &&
    !nonShortCase n g

def borrowedShortException (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) (m : BorrowedMethodFacts) : Bool :=
  shortSaleClassified f s n g &&
  f.saleToSettleWithBorrowedListedSecurity &&
  prescribedBorrowedMethod m

def shortSaleProhibition (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) (m : BorrowedMethodFacts) : Bool :=
  shortSaleClassified f s n g &&
  (f.sells || f.entrusts || f.acceptsEntrustment) &&
  !borrowedShortException f s n g m

def borrowedRestrictionAuthority (f : RestrictionFacts) : Bool :=
  f.riskToMarketStabilityAndFairPriceFormation &&
  f.exchangeRequested

def borrowedRestrictionConditions (f : RestrictionFacts) : Bool :=
  borrowedRestrictionAuthority f &&
  f.restrictionScopeTradeTypesAndTermEtcSpecified

end KR.Act_010513.Art_180.Alt
