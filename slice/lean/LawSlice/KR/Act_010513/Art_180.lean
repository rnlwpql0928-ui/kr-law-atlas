/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=180 block_sha256=1eeb6a048bbb1efeb8eb57219048de80791e15b63e372f47ee9268761c312434
@source law_id=010817 mst=292487 ef_yd=20261209 article=208 block_sha256=67c42aa08c36f70eb99150d4157e5eb52a549f9621f5679daa9a903a1cc29fa9
-/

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

def bondSecurity (f : SecurityFacts) : Bool :=
  f.convertibleBond || f.warrantBond || f.profitParticipationBond || f.exchangeableBond

example : bondSecurity ({ (default : SecurityFacts) with convertibleBond := true } : SecurityFacts) = true := by decide
example : bondSecurity ({ (default : SecurityFacts) with exchangeableBond := true } : SecurityFacts) = true := by decide
example : bondSecurity (default : SecurityFacts) = false := by decide

def eligibleDepositaryReceipt (f : SecurityFacts) : Bool :=
  f.depositaryReceipt && f.relatedToItemsOneThroughFour

example : eligibleDepositaryReceipt ({ (default : SecurityFacts) with depositaryReceipt := true, relatedToItemsOneThroughFour := true } : SecurityFacts) = true := by decide
example : eligibleDepositaryReceipt ({ (default : SecurityFacts) with depositaryReceipt := true } : SecurityFacts) = false := by decide
example : eligibleDepositaryReceipt ({ (default : SecurityFacts) with relatedToItemsOneThroughFour := true } : SecurityFacts) = false := by decide

def prescribedSecurity (f : SecurityFacts) : Bool :=
  bondSecurity f || f.equitySecurity || f.beneficiarySecurity || f.derivativeLinkedSecurity ||
    eligibleDepositaryReceipt f

example : prescribedSecurity ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) = true := by decide
example : prescribedSecurity ({ (default : SecurityFacts) with beneficiarySecurity := true } : SecurityFacts) = true := by decide
example : prescribedSecurity ({ (default : SecurityFacts) with derivativeLinkedSecurity := true } : SecurityFacts) = true := by decide
example : prescribedSecurity ({ (default : SecurityFacts) with depositaryReceipt := true, relatedToItemsOneThroughFour := true } : SecurityFacts) = true := by decide
example : prescribedSecurity (default : SecurityFacts) = false := by decide
example : prescribedSecurity ({ (default : SecurityFacts) with depositaryReceipt := true } : SecurityFacts) = false := by decide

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

def prescribedPrice (f : BorrowedMethodFacts) : Bool :=
  if f.atsShortSale then f.priceUnderAtsRules else f.priceUnderExchangeMarketRules

example : prescribedPrice ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true } : BorrowedMethodFacts) = true := by decide
example : prescribedPrice ({ (default : BorrowedMethodFacts) with atsShortSale := true, priceUnderAtsRules := true } : BorrowedMethodFacts) = true := by decide
example : prescribedPrice (default : BorrowedMethodFacts) = false := by decide
example : prescribedPrice ({ (default : BorrowedMethodFacts) with atsShortSale := true, priceUnderExchangeMarketRules := true } : BorrowedMethodFacts) = false := by decide

def investorRoute (f : BorrowedMethodFacts) : Bool :=
  f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker || f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker

example : investorRoute ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true } : BorrowedMethodFacts) = true := by decide
example : investorRoute ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true } : BorrowedMethodFacts) = true := by decide
example : investorRoute (default : BorrowedMethodFacts) = false := by decide

def investorNotification (f : BorrowedMethodFacts) : Bool :=
  !(investorRoute f) ||
  (f.investorNotifiedBrokerWhetherShort &&
    (!f.investorIsListedIssuerOfficerOrEmployee || f.investorNotifiedBrokerOfficerOrEmployee))

example : investorNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, investorNotifiedBrokerWhetherShort := true } : BorrowedMethodFacts) = true := by decide
example : investorNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, investorNotifiedBrokerWhetherShort := true, investorIsListedIssuerOfficerOrEmployee := true, investorNotifiedBrokerOfficerOrEmployee := true } : BorrowedMethodFacts) = true := by decide
example : investorNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true } : BorrowedMethodFacts) = false := by decide
example : investorNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, investorNotifiedBrokerWhetherShort := true, investorIsListedIssuerOfficerOrEmployee := true } : BorrowedMethodFacts) = false := by decide
example : investorNotification (default : BorrowedMethodFacts) = true := by decide

def brokerConfirmation (f : BorrowedMethodFacts) : Bool :=
  !(investorRoute f) ||
  (!f.brokerReceivedInvestorSaleEntrustment ||
    (f.brokerConfirmedWhetherShort && f.brokerConfirmedWhetherSettlementPossible &&
      (!f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker || f.brokerConfirmationUnderExchangeRules) &&
      (!f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker || f.brokerConfirmationUnderAtsRules)))

example : brokerConfirmation ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, brokerReceivedInvestorSaleEntrustment := true, brokerConfirmedWhetherShort := true, brokerConfirmedWhetherSettlementPossible := true, brokerConfirmationUnderExchangeRules := true } : BorrowedMethodFacts) = true := by decide
example : brokerConfirmation ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, brokerReceivedInvestorSaleEntrustment := true, brokerConfirmedWhetherShort := true, brokerConfirmedWhetherSettlementPossible := true, brokerConfirmationUnderAtsRules := true } : BorrowedMethodFacts) = true := by decide
example : brokerConfirmation ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, brokerReceivedInvestorSaleEntrustment := true, brokerConfirmedWhetherShort := true, brokerConfirmationUnderExchangeRules := true } : BorrowedMethodFacts) = false := by decide
example : brokerConfirmation ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, brokerReceivedInvestorSaleEntrustment := true, brokerConfirmedWhetherShort := true, brokerConfirmedWhetherSettlementPossible := true, brokerConfirmationUnderExchangeRules := true } : BorrowedMethodFacts) = false := by decide
example : brokerConfirmation (default : BorrowedMethodFacts) = true := by decide

def brokerSettlementGuard (f : BorrowedMethodFacts) : Bool :=
  !(investorRoute f) ||
  (!f.settlementFailureConcern ||
    (!f.brokerAcceptedShortEntrustment && !f.brokerPlacedShortOrder))

example : brokerSettlementGuard ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, settlementFailureConcern := true } : BorrowedMethodFacts) = true := by decide
example : brokerSettlementGuard ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, brokerPlacedShortOrder := true } : BorrowedMethodFacts) = true := by decide
example : brokerSettlementGuard ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, settlementFailureConcern := true, brokerAcceptedShortEntrustment := true } : BorrowedMethodFacts) = false := by decide
example : brokerSettlementGuard ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, settlementFailureConcern := true, brokerPlacedShortOrder := true } : BorrowedMethodFacts) = false := by decide
example : brokerSettlementGuard (default : BorrowedMethodFacts) = true := by decide

def exchangeBrokerNotification (f : BorrowedMethodFacts) : Bool :=
  !(investorRoute f) ||
  (!(f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker &&
    f.brokerReceivedInvestorShortEntrustment) || f.exchangeBrokerNotifiedExchangeThatSaleWasShort)

example : exchangeBrokerNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, brokerReceivedInvestorShortEntrustment := true, exchangeBrokerNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = true := by decide
example : exchangeBrokerNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, brokerReceivedInvestorShortEntrustment := true } : BorrowedMethodFacts) = false := by decide
example : exchangeBrokerNotification (default : BorrowedMethodFacts) = true := by decide

def atsBrokerNotification (f : BorrowedMethodFacts) : Bool :=
  !(investorRoute f) ||
  (!(f.investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker &&
    f.brokerReceivedInvestorShortEntrustment && f.atsShortSale) ||
    (f.atsBrokerNotifiedAtsThatSaleWasShort && f.atsNotifiedExchangeOfShortSaleDetails))

example : atsBrokerNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, brokerReceivedInvestorShortEntrustment := true, atsShortSale := true, atsBrokerNotifiedAtsThatSaleWasShort := true, atsNotifiedExchangeOfShortSaleDetails := true } : BorrowedMethodFacts) = true := by decide
example : atsBrokerNotification ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToAtsParticipantBroker := true, brokerReceivedInvestorShortEntrustment := true, atsShortSale := true, atsBrokerNotifiedAtsThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide
example : atsBrokerNotification (default : BorrowedMethodFacts) = true := by decide

def investorOrderMethod (f : BorrowedMethodFacts) : Bool :=
  investorRoute f && investorNotification f && brokerConfirmation f &&
    brokerSettlementGuard f && exchangeBrokerNotification f && atsBrokerNotification f

example : investorOrderMethod ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, investorNotifiedBrokerWhetherShort := true, brokerReceivedInvestorSaleEntrustment := true, brokerConfirmedWhetherShort := true, brokerConfirmedWhetherSettlementPossible := true, brokerConfirmationUnderExchangeRules := true, brokerReceivedInvestorShortEntrustment := true, exchangeBrokerNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = true := by decide
example : investorOrderMethod ({ (default : BorrowedMethodFacts) with investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, investorNotifiedBrokerWhetherShort := true, brokerReceivedInvestorShortEntrustment := true } : BorrowedMethodFacts) = false := by decide

def exchangeMemberOrderMethod (f : BorrowedMethodFacts) : Bool :=
  f.exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder && f.memberNotifiedExchangeThatSaleWasShort

example : exchangeMemberOrderMethod ({ (default : BorrowedMethodFacts) with exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = true := by decide
example : exchangeMemberOrderMethod ({ (default : BorrowedMethodFacts) with exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true } : BorrowedMethodFacts) = false := by decide
example : exchangeMemberOrderMethod ({ (default : BorrowedMethodFacts) with memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide

def atsParticipantOrderMethod (f : BorrowedMethodFacts) : Bool :=
  f.atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts && f.participantNotifiedAtsThatSaleWasShort && f.atsNotifiedExchangeOfShortSaleDetails

example : atsParticipantOrderMethod ({ (default : BorrowedMethodFacts) with atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts := true, participantNotifiedAtsThatSaleWasShort := true, atsNotifiedExchangeOfShortSaleDetails := true } : BorrowedMethodFacts) = true := by decide
example : atsParticipantOrderMethod ({ (default : BorrowedMethodFacts) with atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts := true, participantNotifiedAtsThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide

def prescribedBorrowedMethod (f : BorrowedMethodFacts) : Bool :=
  prescribedPrice f &&
    (investorRoute f || f.exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder || f.atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts) &&
    (!investorRoute f || investorOrderMethod f) &&
    (!f.exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder || exchangeMemberOrderMethod f) &&
    (!f.atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts || atsParticipantOrderMethod f)

example : prescribedBorrowedMethod ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = true := by decide
example : prescribedBorrowedMethod ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true, investorNotifiedBrokerWhetherShort := true, brokerReceivedInvestorSaleEntrustment := true, brokerConfirmedWhetherShort := true, brokerConfirmedWhetherSettlementPossible := true, brokerConfirmationUnderExchangeRules := true, brokerReceivedInvestorShortEntrustment := true, exchangeBrokerNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = true := by decide
example : prescribedBorrowedMethod ({ (default : BorrowedMethodFacts) with atsShortSale := true, priceUnderAtsRules := true, atsParticipantDealerOrBrokerSubmittedSaleBidOrOrderToAts := true, participantNotifiedAtsThatSaleWasShort := true, atsNotifiedExchangeOfShortSaleDetails := true } : BorrowedMethodFacts) = true := by decide
example : prescribedBorrowedMethod ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true } : BorrowedMethodFacts) = false := by decide
example : prescribedBorrowedMethod ({ (default : BorrowedMethodFacts) with exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide
example : prescribedBorrowedMethod ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true, investorIncludingNonMemberNonParticipantDealerOrBrokerEntrustedSaleOrderToExchangeMemberBroker := true } : BorrowedMethodFacts) = false := by decide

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

def otherCustodyOrOwnershipSale (f : DecreeNonShortFacts) : Bool :=
  f.listedSecuritySale && (f.heldAtCustodianOtherThanBrokerEntrustedWithSaleOrder || f.ownershipConfirmedByOtherMeans)

example : otherCustodyOrOwnershipSale ({ (default : DecreeNonShortFacts) with listedSecuritySale := true, heldAtCustodianOtherThanBrokerEntrustedWithSaleOrder := true } : DecreeNonShortFacts) = true := by decide
example : otherCustodyOrOwnershipSale ({ (default : DecreeNonShortFacts) with listedSecuritySale := true, ownershipConfirmedByOtherMeans := true } : DecreeNonShortFacts) = true := by decide
example : otherCustodyOrOwnershipSale ({ (default : DecreeNonShortFacts) with listedSecuritySale := true } : DecreeNonShortFacts) = false := by decide
example : otherCustodyOrOwnershipSale ({ (default : DecreeNonShortFacts) with heldAtCustodianOtherThanBrokerEntrustedWithSaleOrder := true } : DecreeNonShortFacts) = false := by decide

def lentSecurityReturnSale (f : DecreeNonShortFacts) : Bool :=
  f.saleOfLentListedSecurity && f.returnConfirmed

example : lentSecurityReturnSale ({ (default : DecreeNonShortFacts) with saleOfLentListedSecurity := true, returnConfirmed := true } : DecreeNonShortFacts) = true := by decide
example : lentSecurityReturnSale ({ (default : DecreeNonShortFacts) with saleOfLentListedSecurity := true } : DecreeNonShortFacts) = false := by decide

def depositaryReceiptAcquisitionSale (f : DecreeNonShortFacts) : Bool :=
  f.saleOfDepositaryReceiptsToAcquireByDeposit && f.depositedItemsOneThroughFour

example : depositaryReceiptAcquisitionSale ({ (default : DecreeNonShortFacts) with saleOfDepositaryReceiptsToAcquireByDeposit := true, depositedItemsOneThroughFour := true } : DecreeNonShortFacts) = true := by decide
example : depositaryReceiptAcquisitionSale ({ (default : DecreeNonShortFacts) with saleOfDepositaryReceiptsToAcquireByDeposit := true } : DecreeNonShortFacts) = false := by decide

def otherDeliverySale (f : DecreeNonShortFacts) : Bool :=
  f.saleOfListedSecurityToReceiveByContractOrAgreementOrRightsExercise && f.prescribedByExchangeMarketRules

example : otherDeliverySale ({ (default : DecreeNonShortFacts) with saleOfListedSecurityToReceiveByContractOrAgreementOrRightsExercise := true, prescribedByExchangeMarketRules := true } : DecreeNonShortFacts) = true := by decide
example : otherDeliverySale ({ (default : DecreeNonShortFacts) with saleOfListedSecurityToReceiveByContractOrAgreementOrRightsExercise := true } : DecreeNonShortFacts) = false := by decide

def prescribedNonShortCase (f : DecreeNonShortFacts) : Bool :=
  f.settlementPossibleBySettlementDate &&
    (otherCustodyOrOwnershipSale f || f.saleOfFundSecuritiesToReceiveByAdditionalIssuanceOfListedFund ||
     f.saleOfListedSecuritiesToReceiveByEtfRedemption || f.saleOfListedSecuritiesToAcquireByDepositaryReceiptDepositContractTermination ||
     lentSecurityReturnSale f || f.saleOfListedSecuritiesToReceiveByOffMarketTrade ||
     depositaryReceiptAcquisitionSale f || otherDeliverySale f)

example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfFundSecuritiesToReceiveByAdditionalIssuanceOfListedFund := true } : DecreeNonShortFacts) = true := by decide
example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfListedSecuritiesToReceiveByEtfRedemption := true } : DecreeNonShortFacts) = true := by decide
example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfListedSecuritiesToAcquireByDepositaryReceiptDepositContractTermination := true } : DecreeNonShortFacts) = true := by decide
example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfListedSecuritiesToReceiveByOffMarketTrade := true } : DecreeNonShortFacts) = true := by decide
example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfLentListedSecurity := true, returnConfirmed := true } : DecreeNonShortFacts) = true := by decide
example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true } : DecreeNonShortFacts) = false := by decide
example : prescribedNonShortCase ({ (default : DecreeNonShortFacts) with saleOfFundSecuritiesToReceiveByAdditionalIssuanceOfListedFund := true } : DecreeNonShortFacts) = false := by decide

structure NonShortFacts where
  saleOfListedSecurityWithPurchaseContractOnMarket : Bool
  withinPurchasedQuantity : Bool
  saleBeforeSettlementDate : Bool
  saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar : Bool
  sharesListedBySettlementDate : Bool
  settlementPossibleBySettlementDate : Bool
  noSettlementFailureConcern : Bool
  deriving Inhabited

def preSettlementPurchaseSale (f : NonShortFacts) : Bool :=
  f.saleOfListedSecurityWithPurchaseContractOnMarket && f.withinPurchasedQuantity && f.saleBeforeSettlementDate

example : preSettlementPurchaseSale ({ (default : NonShortFacts) with saleOfListedSecurityWithPurchaseContractOnMarket := true, withinPurchasedQuantity := true, saleBeforeSettlementDate := true } : NonShortFacts) = true := by decide
example : preSettlementPurchaseSale ({ (default : NonShortFacts) with saleOfListedSecurityWithPurchaseContractOnMarket := true, saleBeforeSettlementDate := true } : NonShortFacts) = false := by decide
example : preSettlementPurchaseSale ({ (default : NonShortFacts) with saleOfListedSecurityWithPurchaseContractOnMarket := true, withinPurchasedQuantity := true } : NonShortFacts) = false := by decide

def acquisitionRightsSale (f : NonShortFacts) : Bool :=
  f.saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar &&
    f.sharesListedBySettlementDate && f.settlementPossibleBySettlementDate

example : acquisitionRightsSale ({ (default : NonShortFacts) with saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar := true, sharesListedBySettlementDate := true, settlementPossibleBySettlementDate := true } : NonShortFacts) = true := by decide
example : acquisitionRightsSale ({ (default : NonShortFacts) with saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar := true, settlementPossibleBySettlementDate := true } : NonShortFacts) = false := by decide
example : acquisitionRightsSale ({ (default : NonShortFacts) with saleOfSharesToAcquireByBondRightsOrCapitalIncreaseOrStockDividendOrSimilar := true, sharesListedBySettlementDate := true } : NonShortFacts) = false := by decide

def otherNonShortCase (f : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  f.noSettlementFailureConcern && prescribedNonShortCase g

example : otherNonShortCase ({ (default : NonShortFacts) with noSettlementFailureConcern := true } : NonShortFacts) ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfLentListedSecurity := true, returnConfirmed := true } : DecreeNonShortFacts) = true := by decide
example : otherNonShortCase (default : NonShortFacts) ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfLentListedSecurity := true, returnConfirmed := true } : DecreeNonShortFacts) = false := by decide
example : otherNonShortCase ({ (default : NonShortFacts) with noSettlementFailureConcern := true } : NonShortFacts) (default : DecreeNonShortFacts) = false := by decide

def nonShortCase (f : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  preSettlementPurchaseSale f || acquisitionRightsSale f || otherNonShortCase f g

example : nonShortCase ({ (default : NonShortFacts) with saleOfListedSecurityWithPurchaseContractOnMarket := true, withinPurchasedQuantity := true, saleBeforeSettlementDate := true } : NonShortFacts) (default : DecreeNonShortFacts) = true := by decide
example : nonShortCase ({ (default : NonShortFacts) with noSettlementFailureConcern := true } : NonShortFacts) ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfLentListedSecurity := true, returnConfirmed := true } : DecreeNonShortFacts) = true := by decide
example : nonShortCase (default : NonShortFacts) (default : DecreeNonShortFacts) = false := by decide

structure ShortSaleFacts where
  onSecuritiesMarketIncludingAts : Bool
  listedSecurity : Bool
  saleOfUnownedListedSecurity : Bool
  saleToSettleWithBorrowedListedSecurity : Bool
  sells : Bool
  entrusts : Bool
  acceptsEntrustment : Bool
  deriving Inhabited

def shortSaleClassified (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) : Bool :=
  f.onSecuritiesMarketIncludingAts && f.listedSecurity && prescribedSecurity s &&
    (f.saleOfUnownedListedSecurity || f.saleToSettleWithBorrowedListedSecurity) && !nonShortCase n g

example : shortSaleClassified ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleOfUnownedListedSecurity := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) = true := by decide
example : shortSaleClassified ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleToSettleWithBorrowedListedSecurity := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) = true := by decide
example : shortSaleClassified ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) = false := by decide
example : shortSaleClassified ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleOfUnownedListedSecurity := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) ({ (default : NonShortFacts) with saleOfListedSecurityWithPurchaseContractOnMarket := true, withinPurchasedQuantity := true, saleBeforeSettlementDate := true } : NonShortFacts) (default : DecreeNonShortFacts) = false := by decide

def borrowedShortException (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) (m : BorrowedMethodFacts) : Bool :=
  shortSaleClassified f s n g && (f.sells || f.entrusts || f.acceptsEntrustment) &&
    f.saleToSettleWithBorrowedListedSecurity && prescribedBorrowedMethod m

example : borrowedShortException ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleToSettleWithBorrowedListedSecurity := true, sells := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = true := by decide
example : borrowedShortException ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleToSettleWithBorrowedListedSecurity := true, sells := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) (default : BorrowedMethodFacts) = false := by decide
example : borrowedShortException ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleOfUnownedListedSecurity := true, sells := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide
example : borrowedShortException ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleToSettleWithBorrowedListedSecurity := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide

def shortSaleProhibition (f : ShortSaleFacts) (s : SecurityFacts) (n : NonShortFacts) (g : DecreeNonShortFacts) (m : BorrowedMethodFacts) : Bool :=
  shortSaleClassified f s n g && (f.sells || f.entrusts || f.acceptsEntrustment) &&
    !borrowedShortException f s n g m

example : shortSaleProhibition ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleOfUnownedListedSecurity := true, entrusts := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) (default : BorrowedMethodFacts) = true := by decide
example : shortSaleProhibition ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleToSettleWithBorrowedListedSecurity := true, acceptsEntrustment := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) (default : BorrowedMethodFacts) = true := by decide
example : shortSaleProhibition ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleToSettleWithBorrowedListedSecurity := true, saleOfUnownedListedSecurity := true, sells := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) ({ (default : BorrowedMethodFacts) with priceUnderExchangeMarketRules := true, exchangeMemberDealerOrBrokerSubmittedSaleBidOrOrder := true, memberNotifiedExchangeThatSaleWasShort := true } : BorrowedMethodFacts) = false := by decide
example : shortSaleProhibition ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleOfUnownedListedSecurity := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) (default : NonShortFacts) (default : DecreeNonShortFacts) (default : BorrowedMethodFacts) = false := by decide
example : shortSaleProhibition ({ (default : ShortSaleFacts) with onSecuritiesMarketIncludingAts := true, listedSecurity := true, saleOfUnownedListedSecurity := true, sells := true } : ShortSaleFacts) ({ (default : SecurityFacts) with equitySecurity := true } : SecurityFacts) ({ (default : NonShortFacts) with noSettlementFailureConcern := true } : NonShortFacts) ({ (default : DecreeNonShortFacts) with settlementPossibleBySettlementDate := true, saleOfLentListedSecurity := true, returnConfirmed := true } : DecreeNonShortFacts) (default : BorrowedMethodFacts) = false := by decide

structure RestrictionFacts where
  riskToMarketStabilityAndFairPriceFormation : Bool
  exchangeRequested : Bool
  restrictionScopeTradeTypesAndTermEtcSpecified : Bool
  deriving Inhabited

def borrowedRestrictionAuthority (f : RestrictionFacts) : Bool :=
  f.riskToMarketStabilityAndFairPriceFormation && f.exchangeRequested

example : borrowedRestrictionAuthority ({ (default : RestrictionFacts) with riskToMarketStabilityAndFairPriceFormation := true, exchangeRequested := true } : RestrictionFacts) = true := by decide
example : borrowedRestrictionAuthority ({ (default : RestrictionFacts) with riskToMarketStabilityAndFairPriceFormation := true } : RestrictionFacts) = false := by decide
example : borrowedRestrictionAuthority ({ (default : RestrictionFacts) with exchangeRequested := true } : RestrictionFacts) = false := by decide

def borrowedRestrictionConditions (f : RestrictionFacts) : Bool :=
  borrowedRestrictionAuthority f && f.restrictionScopeTradeTypesAndTermEtcSpecified

example : borrowedRestrictionConditions ({ (default : RestrictionFacts) with riskToMarketStabilityAndFairPriceFormation := true, exchangeRequested := true, restrictionScopeTradeTypesAndTermEtcSpecified := true } : RestrictionFacts) = true := by decide
example : borrowedRestrictionConditions ({ (default : RestrictionFacts) with riskToMarketStabilityAndFairPriceFormation := true, exchangeRequested := true } : RestrictionFacts) = false := by decide

end KR.Act_010513.Art_180
