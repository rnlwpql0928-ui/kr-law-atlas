import LawSlice.Basic

namespace KR.Act_010513.Art_173

-- nodes: KR:decree:010817:20261209#200-1
def excludedReportDay (art153Day : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-1
def reportableDayCount (days : List Bool) : Nat :=
  (days.filter (fun day => !(excludedReportDay day))).length

-- nodes: KR:act:010513:20261209#173-1
def withinFiveDays (countedDays : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-1
def regularReportTimely (days : List Bool) : Bool :=
  BODY

structure OwnershipReportFields where
  reporter : Bool
  listedIssuer : Bool
  holdingsAndChangesByType : Bool

-- nodes: KR:decree:010817:20261209#200-2 KR:decree:010817:20261209#200-2-1 KR:decree:010817:20261209#200-2-2 KR:decree:010817:20261209#200-2-3
def ownershipReportFieldsComplete (f : OwnershipReportFields) : Bool :=
  BODY

inductive InitialEvent where
  | electedAtGeneralMeeting (electionDay : Nat)
  | commercialActPosition (positionDay : Nat)
  | becameMajorByAcquisition (acquisitionDay : Nat)
  | issuerListed (listingDay : Nat)
  | unlistedOfficerOrMajorByReorganization (issuedSharesListingDay : Nat)

-- nodes: KR:decree:010817:20261209#200-3 KR:decree:010817:20261209#200-3-1 KR:decree:010817:20261209#200-3-2 KR:decree:010817:20261209#200-3-3 KR:decree:010817:20261209#200-3-4 KR:decree:010817:20261209#200-3-5
def initialReferenceDate (event : InitialEvent) : Nat :=
  match event with
  | .electedAtGeneralMeeting day => day
  | .commercialActPosition day => day
  | .becameMajorByAcquisition day => day
  | .issuerListed day => day
  | .unlistedOfficerOrMajorByReorganization day => day

-- nodes: KR:decree:010817:20261209#200-4-7
def inheritanceChangeDate (heirs confirmationDay divisionEndDay : Nat) : Option Nat :=
  if heirs == 1 then some confirmationDay
  else if 2 ≤ heirs then some divisionEndDay
  else none

inductive ChangeEvent where
  | marketTrade (settlementDay : Nat)
  | offMarketBuy (paymentDay deliveryReceivedDay : Nat)
  | offMarketSell (receiptDay deliveryGivenDay : Nat)
  | paidCapitalIncrease (paymentDay : Nat)
  | borrow (deliveryReceivedDay : Nat)
  | repay (deliveryGivenDay : Nat)
  | receiveGift (deliveryReceivedDay : Nat)
  | giveGift (deliveryGivenDay : Nat)
  | inheritance (heirs confirmationDay divisionEndDay : Nat)
  | other (legalEffectiveDay : Nat)

-- nodes: KR:decree:010817:20261209#200-4 KR:decree:010817:20261209#200-4-1 KR:decree:010817:20261209#200-4-2 KR:decree:010817:20261209#200-4-3 KR:decree:010817:20261209#200-4-4 KR:decree:010817:20261209#200-4-5 KR:decree:010817:20261209#200-4-6 KR:decree:010817:20261209#200-4-7 KR:decree:010817:20261209#200-4-8
def changeReferenceDate (event : ChangeEvent) : Option Nat :=
  match event with
  | .marketTrade day => some day
  | .offMarketBuy payment delivery => some (min payment delivery)
  | .offMarketSell receipt delivery => some (min receipt delivery)
  | .paidCapitalIncrease payment => some (Nat.succ payment)
  | .borrow day => some day
  | .repay day => some day
  | .receiveGift day => some day
  | .giveGift day => some day
  | .inheritance heirs confirmation divisionEnd => inheritanceChangeDate heirs confirmation divisionEnd
  | .other day => some day

structure ChangeAmounts where
  specificSecuritiesChangeQuantityCalculatedUnderNotice : Nat
  amountWon : Nat
  cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport : Nat
  cumulativeAmountWonSinceLastReport : Nat

-- nodes: KR:decree:010817:20261209#200-5
def minorOwnershipChange (a : ChangeAmounts) : Bool :=
  BODY

structure UnavoidableFacts where
  stockDividend : Bool
  reserveCapitalization : Bool
  stockSplitOrConsolidation : Bool
  capitalReduction : Bool

-- nodes: KR:decree:010817:20261209#200-6 KR:decree:010817:20261209#200-6-1 KR:decree:010817:20261209#200-6-2 KR:decree:010817:20261209#200-6-3 KR:decree:010817:20261209#200-6-4
def unavoidableReason (f : UnavoidableFacts) : Bool :=
  BODY

structure DesignatedInvestorFacts where
  art10Para1Item1Or2 : Bool
  art10Para3Item1Through14Except5And13 : Bool
  controlInfluencePurposeArt154 : Bool

-- nodes: KR:decree:010817:20261209#200-7 KR:decree:010817:20261209#200-7-1 KR:decree:010817:20261209#200-7-2
def designatedInvestor (f : DesignatedInvestorFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
def withinFollowingMonthTenth (referenceMonth reportMonth reportDay : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-6 KR:act:010513:20261209#173-1
def unavoidableExtensionEligible (listedOfficerOrMajor changed : Bool) (f : UnavoidableFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200-8
def unavoidableExtensionTimely (changeMonth reportMonth reportDay : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-7 KR:act:010513:20261209#173-1
def professionalExtensionEligible (professionalInvestor changed : Bool) (f : DesignatedInvestorFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
def professionalDeadlineReferenceMonth (simpleInvestment : Bool) (changeMonth quarterLastMonth : Nat) : Nat :=
  if simpleInvestment then quarterLastMonth else changeMonth

-- nodes: KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
def professionalExtensionTimely (simpleInvestment : Bool) (changeMonth quarterLastMonth reportMonth reportDay : Nat) : Bool :=
  BODY

structure ReportingSubject where
  listedIssuer : Bool
  officer : Bool
  commercialActArt401TwoPara1ItemPerson : Bool
  majorShareholder : Bool

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-2
def reportingSubject (f : ReportingSubject) : Bool :=
  BODY

structure InitialReportFacts where
  subject : Bool
  becameOfficerOrMajor : Bool

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-3
def initialReportingRequired (f : InitialReportFacts) : Bool :=
  BODY

structure OwnershipChangeFacts where
  subject : Bool
  specificSecuritiesOwnAccountChanged : Bool

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-5
def changeReportingRequired (f : OwnershipChangeFacts) (minorChange : Bool) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-5
def changeReportingRequiredFromAmounts (f : OwnershipChangeFacts) (a : ChangeAmounts) : Bool :=
  BODY

structure ChangeTimingFacts where
  regularTimely : Bool
  unavoidableEligible : Bool
  unavoidableTimely : Bool
  professionalEligible : Bool
  professionalTimely : Bool

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-9
def changeReportTimely (f : ChangeTimingFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-1 KR:decree:010817:20261209#200-6 KR:decree:010817:20261209#200-7 KR:decree:010817:20261209#200-8 KR:decree:010817:20261209#200-9 KR:decree:010817:20261209#200-9-1 KR:decree:010817:20261209#200-9-2
def changeReportTimelyFromRules (subject changed professionalInvestor simpleInvestment : Bool) (unavoidable : UnavoidableFacts) (investor : DesignatedInvestorFacts) (days : List Bool) (changeMonth quarterLastMonth reportMonth reportDay : Nat) : Bool :=
  BODY


structure ReportSubmissionFacts where
  sentToSecuritiesFuturesCommission : Bool
  sentToExchange : Bool
  includesOwnAccountSpecificSecuritiesSituationOrChange : Bool
  noticeMethodSatisfied : Bool

-- nodes: KR:act:010513:20261209#173-1 KR:decree:010817:20261209#200-2 KR:decree:010817:20261209#200-10
def reportSubmissionComplete (f : ReportSubmissionFacts) (fields : OwnershipReportFields) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#173-2
def retentionDurationSatisfied (retainedFullYears : Nat) : Bool :=
  BODY

structure RegistryFacts where
  commissionRetainedForRequiredPeriod : Bool
  exchangeRetainedForRequiredPeriod : Bool
  commissionDisclosedViaWebsiteOrSimilar : Bool
  exchangeDisclosedViaWebsiteOrSimilar : Bool

-- nodes: KR:act:010513:20261209#173-2
def registryRequirementsSatisfied (f : RegistryFacts) : Bool :=
  BODY

end KR.Act_010513.Art_173
