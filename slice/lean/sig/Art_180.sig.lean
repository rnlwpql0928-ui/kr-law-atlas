import LawSlice.Basic

namespace KR.Act_010513.Art_180

structure SecurityFacts where
  convertibleBond : Bool
  warrantBond : Bool
  profitParticipationBond : Bool
  exchangeableBond : Bool
  equitySecurity : Bool
  beneficiarySecurity : Bool
  derivativeLinkedSecurity : Bool
  depositaryReceipt : Bool
  relatedToItemsOneThroughFour : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208-1-1
def bondSecurity (f : SecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-1-5
def eligibleDepositaryReceipt (f : SecurityFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-1 KR:decree:010817:20261209#208-1-1 KR:decree:010817:20261209#208-1-2 KR:decree:010817:20261209#208-1-3 KR:decree:010817:20261209#208-1-4 KR:decree:010817:20261209#208-1-5
def prescribedSecurity (f : SecurityFacts) : Bool :=
  BODY

structure BorrowedMethodFacts where
  atsShortSale : Bool
  priceUnderExchangeMarketRules : Bool
  priceUnderAtsRules : Bool
  investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker : Bool
  investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker : Bool
  investorNotifiedBrokerWhetherShort : Bool
  investorIsListedIssuerOfficerOrEmployee : Bool
  investorNotifiedBrokerOfficerOrEmployee : Bool
  brokerReceivedInvestorSaleEntrustment : Bool
  brokerConfirmedWhetherShort : Bool
  brokerConfirmedWhetherSettlementPossible : Bool
  brokerConfirmationUnderExchangeRules : Bool
  brokerConfirmationUnderAtsRules : Bool
  settlementFailureConcern : Bool
  brokerAcceptedShortEntrustment : Bool
  brokerPlacedShortOrder : Bool
  brokerReceivedInvestorShortEntrustment : Bool
  exchangeBrokerNotifiedExchangeThatSaleWasShort : Bool
  atsBrokerNotifiedAtsThatSaleWasShort : Bool
  atsNotifiedExchangeOfShortSaleDetails : Bool
  exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder : Bool
  memberNotifiedExchangeThatSaleWasShort : Bool
  atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts : Bool
  participantNotifiedAtsThatSaleWasShort : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208-2
def prescribedPrice (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1
def investorRoute (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1-1 KR:decree:010817:20261209#208-2-1
def investorNotification (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1-2 KR:decree:010817:20261209#208-2-1
def brokerConfirmation (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1-3 KR:decree:010817:20261209#208-2-1
def brokerSettlementGuard (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1-4 KR:decree:010817:20261209#208-2-1
def exchangeBrokerNotification (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1-5 KR:decree:010817:20261209#208-2-1
def atsBrokerNotification (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-1 KR:decree:010817:20261209#208-2-1-1 KR:decree:010817:20261209#208-2-1-2 KR:decree:010817:20261209#208-2-1-3 KR:decree:010817:20261209#208-2-1-4 KR:decree:010817:20261209#208-2-1-5
def investorOrderMethod (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-2
def exchangeMemberOrderMethod (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2-3
def atsParticipantOrderMethod (f : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-2 KR:decree:010817:20261209#208-2-1 KR:decree:010817:20261209#208-2-2 KR:decree:010817:20261209#208-2-3
def prescribedBorrowedMethod (f : BorrowedMethodFacts) : Bool :=
  BODY

structure DecreeNonShortFacts where
  settlementPossibleBySettlementDate : Bool
  listedSecuritySale : Bool
  heldAtCustodianOtherThanBrokerEntrustedWithSaleOrder : Bool
  ownershipConfirmedByOtherMeans : Bool
  saleOfFundSecuritiesToReceiveByAdditionalIssuanceOfListedFund : Bool
  saleOfListedSecuritiesToReceiveByEtfRedemption : Bool
  saleOfListedSecuritiesToAcquireByDepositaryReceiptDepositContractTermination : Bool
  saleOfLentListedSecurity : Bool
  returnConfirmed : Bool
  saleOfListedSecuritiesToReceiveByOffMarketTrade : Bool
  saleOfDepositaryReceiptsToAcquireByDeposit : Bool
  depositedItemsOneThroughFour : Bool
  saleOfListedSecurityToReceiveByContractOrAgreementOrRightsExercise : Bool
  prescribedByExchangeMarketRules : Bool
  deriving Inhabited

-- nodes: KR:decree:010817:20261209#208-3-1
def otherCustodyOrOwnershipSale (f : DecreeNonShortFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-3-5
def lentSecurityReturnSale (f : DecreeNonShortFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-3-7
def depositaryReceiptAcquisitionSale (f : DecreeNonShortFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-3-8
def otherDeliverySale (f : DecreeNonShortFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#208-3 KR:decree:010817:20261209#208-3-1 KR:decree:010817:20261209#208-3-2 KR:decree:010817:20261209#208-3-3 KR:decree:010817:20261209#208-3-4 KR:decree:010817:20261209#208-3-5 KR:decree:010817:20261209#208-3-6 KR:decree:010817:20261209#208-3-7 KR:decree:010817:20261209#208-3-8
def prescribedNonShortCase (f : DecreeNonShortFacts) : Bool :=
  BODY

structure NonShortFacts where
  saleOfListedSecurityWithPurchaseContractOnMarket : Bool
  withinPurchasedQuantity : Bool
  saleBeforeSettlementDate : Bool
  saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar : Bool
  sharesListedBySettlementDate : Bool
  settlementPossibleBySettlementDate : Bool
  noSettlementFailureConcern : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180-2-1
def preSettlementPurchaseSale (f : NonShortFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180-2-2
def acquisitionRightsSale (f : NonShortFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180-2-3 KR:decree:010817:20261209#208-3
def otherNonShortCase (f : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180-2 KR:act:010513:20261209#180-2-1 KR:act:010513:20261209#180-2-2 KR:act:010513:20261209#180-2-3
def nonShortCase (f : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  BODY

structure ShortSaleFacts where
  onSecuritiesMarketIncludingAts : Bool
  listedSecurity : Bool
  saleOfUnownedListedSecurity : Bool
  saleToSettleWithBorrowedListedSecurity : Bool
  sells : Bool
  entrusts : Bool
  acceptsEntrustment : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180-1 KR:act:010513:20261209#180-1-1 KR:act:010513:20261209#180-1-2 KR:act:010513:20261209#180-2 KR:decree:010817:20261209#208-1
def shortSaleClassified (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180-1 KR:act:010513:20261209#180-1-2 KR:decree:010817:20261209#208-2
def borrowedShortException (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) (m : BorrowedMethodFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180-1 KR:act:010513:20261209#180-1-1 KR:act:010513:20261209#180-1-2 KR:act:010513:20261209#180-2 KR:decree:010817:20261209#208-1 KR:decree:010817:20261209#208-2 KR:decree:010817:20261209#208-3
def shortSaleProhibition (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) (m : BorrowedMethodFacts) : Bool :=
  BODY

structure RestrictionFacts where
  riskToMarketStabilityAndFairPriceFormation : Bool
  exchangeRequested : Bool
  restrictionScopeTradeTypesAndTermEtcSpecified : Bool
  deriving Inhabited

-- nodes: KR:act:010513:20261209#180-3
def borrowedRestrictionAuthority (f : RestrictionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#180-3
def borrowedRestrictionConditions (f : RestrictionFacts) : Bool :=
  BODY

end KR.Act_010513.Art_180
