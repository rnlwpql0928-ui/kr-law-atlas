/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=173 block_sha256=024bccd60c89d0699544d057dd56be75036c021228847a730e33d16f21166509
@source law_id=010817 mst=292487 ef_yd=20261209 article=200 block_sha256=74280c42422b74b654abbf4e54af12c1460e1a3532fe209e8e9000a8b6fdd1bd
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_173

def excludedReportDay (art153Day : Bool) : Bool :=
  art153Day

example : excludedReportDay true = true := by decide
example : excludedReportDay false = false := by decide

def reportableDayCount (days : List Bool) : Nat :=
  (days.filter (fun day => !(excludedReportDay day))).length

example : reportableDayCount [false, true, false] = 2 := by decide

def withinFiveDays (countedDays : Nat) : Bool :=
  decide (countedDays ≤ 5)

example : withinFiveDays 5 = true := by decide
example : withinFiveDays 6 = false := by decide

def regularReportTimely (days : List Bool) : Bool :=
  withinFiveDays (reportableDayCount days)

example : regularReportTimely [false, false, true, false, false, false] = true := by decide
example : regularReportTimely [false, false, false, false, false, false] = false := by decide

structure OwnershipReportFields where
  reporter : Bool
  listedIssuer : Bool
  holdingsAndChangesByType : Bool

def ownershipReportFieldsComplete (f : OwnershipReportFields) : Bool :=
  f.reporter && f.listedIssuer && f.holdingsAndChangesByType

example : ownershipReportFieldsComplete ⟨true, true, true⟩ = true := by decide
example : ownershipReportFieldsComplete ⟨false, true, true⟩ = false := by decide
example : ownershipReportFieldsComplete ⟨true, false, true⟩ = false := by decide
example : ownershipReportFieldsComplete ⟨true, true, false⟩ = false := by decide

inductive InitialEvent where
  | electedAtGeneralMeeting (electionDay : Nat)
  | commercialActPosition (positionDay : Nat)
  | becameMajorByAcquisition (acquisitionDay : Nat)
  | issuerListed (listingDay : Nat)
  | unlistedOfficerOrMajorByReorganization (issuedSharesListingDay : Nat)

def initialReferenceDate (event : InitialEvent) : Nat :=
  match event with
  | .electedAtGeneralMeeting day => day
  | .commercialActPosition day => day
  | .becameMajorByAcquisition day => day
  | .issuerListed day => day
  | .unlistedOfficerOrMajorByReorganization day => day

example : initialReferenceDate (.electedAtGeneralMeeting 11) = 11 := by decide
example : initialReferenceDate (.commercialActPosition 12) = 12 := by decide
example : initialReferenceDate (.becameMajorByAcquisition 13) = 13 := by decide
example : initialReferenceDate (.issuerListed 14) = 14 := by decide
example : initialReferenceDate (.unlistedOfficerOrMajorByReorganization 15) = 15 := by decide

def inheritanceChangeDate (heirs confirmationDay divisionEndDay : Nat) : Option Nat :=
  if heirs == 1 then some confirmationDay
  else if 2 ≤ heirs then some divisionEndDay
  else none

example : inheritanceChangeDate 1 11 12 = some 11 := by decide
example : inheritanceChangeDate 2 11 12 = some 12 := by decide
example : inheritanceChangeDate 0 11 12 = none := by decide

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

example : changeReferenceDate (.marketTrade 12) = some 12 := by decide
example : changeReferenceDate (.offMarketBuy 12 14) = some 12 := by decide
example : changeReferenceDate (.offMarketBuy 14 12) = some 12 := by decide
example : changeReferenceDate (.offMarketSell 12 14) = some 12 := by decide
example : changeReferenceDate (.offMarketSell 14 12) = some 12 := by decide
example : changeReferenceDate (.paidCapitalIncrease 12) = some 13 := by decide
example : changeReferenceDate (.borrow 12) = some 12 := by decide
example : changeReferenceDate (.repay 13) = some 13 := by decide
example : changeReferenceDate (.receiveGift 12) = some 12 := by decide
example : changeReferenceDate (.giveGift 13) = some 13 := by decide
example : changeReferenceDate (.inheritance 1 12 13) = some 12 := by decide
example : changeReferenceDate (.inheritance 3 12 13) = some 13 := by decide
example : changeReferenceDate (.other 14) = some 14 := by decide

structure ChangeAmounts where
  specificSecuritiesChangeQuantityCalculatedUnderNotice : Nat
  amountWon : Nat
  cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport : Nat
  cumulativeAmountWonSinceLastReport : Nat

def minorOwnershipChange (a : ChangeAmounts) : Bool :=
  decide (a.specificSecuritiesChangeQuantityCalculatedUnderNotice < 1000) && decide (a.amountWon < 10000000) &&
  decide (a.cumulativeSpecificSecuritiesChangeQuantityCalculatedUnderNoticeSinceLastReport < 1000) &&
  decide (a.cumulativeAmountWonSinceLastReport < 10000000)

example : minorOwnershipChange ⟨999, 9999999, 999, 9999999⟩ = true := by decide
example : minorOwnershipChange ⟨1000, 1, 1000, 1⟩ = false := by decide
example : minorOwnershipChange ⟨1, 10000000, 1, 10000000⟩ = false := by decide
example : minorOwnershipChange ⟨1, 1, 1000, 1⟩ = false := by decide
example : minorOwnershipChange ⟨1, 1, 1, 10000000⟩ = false := by decide

structure UnavoidableFacts where
  stockDividend : Bool
  reserveCapitalization : Bool
  stockSplitOrConsolidation : Bool
  capitalReduction : Bool

def unavoidableReason (f : UnavoidableFacts) : Bool :=
  f.stockDividend || f.reserveCapitalization || f.stockSplitOrConsolidation || f.capitalReduction

example : unavoidableReason ⟨true, false, false, false⟩ = true := by decide
example : unavoidableReason ⟨false, true, false, false⟩ = true := by decide
example : unavoidableReason ⟨false, false, true, false⟩ = true := by decide
example : unavoidableReason ⟨false, false, false, true⟩ = true := by decide
example : unavoidableReason ⟨false, false, false, false⟩ = false := by decide

structure DesignatedInvestorFacts where
  art10Para1Item1Or2 : Bool
  art10Para3Item1Through14Except5And13 : Bool
  controlInfluencePurposeArt154 : Bool

def designatedInvestor (f : DesignatedInvestorFacts) : Bool :=
  (f.art10Para1Item1Or2 || f.art10Para3Item1Through14Except5And13) &&
  !f.controlInfluencePurposeArt154

example : designatedInvestor ⟨true, false, false⟩ = true := by decide
example : designatedInvestor ⟨false, true, false⟩ = true := by decide
example : designatedInvestor ⟨true, true, true⟩ = false := by decide
example : designatedInvestor ⟨false, false, false⟩ = false := by decide

def withinFollowingMonthTenth (referenceMonth reportMonth reportDay : Nat) : Bool :=
  decide (reportMonth < Nat.succ referenceMonth) ||
  (reportMonth == Nat.succ referenceMonth && decide (reportDay ≤ 10))

example : withinFollowingMonthTenth 12 13 10 = true := by decide
example : withinFollowingMonthTenth 12 12 31 = true := by decide
example : withinFollowingMonthTenth 12 13 11 = false := by decide
example : withinFollowingMonthTenth 12 14 1 = false := by decide

def unavoidableExtensionEligible (listedOfficerOrMajor changed : Bool) (f : UnavoidableFacts) : Bool :=
  listedOfficerOrMajor && changed && unavoidableReason f

example : unavoidableExtensionEligible true true ⟨true, false, false, false⟩ = true := by decide
example : unavoidableExtensionEligible true false ⟨true, false, false, false⟩ = false := by decide
example : unavoidableExtensionEligible true true ⟨false, false, false, false⟩ = false := by decide

def unavoidableExtensionTimely (changeMonth reportMonth reportDay : Nat) : Bool :=
  withinFollowingMonthTenth changeMonth reportMonth reportDay

example : unavoidableExtensionTimely 12 13 10 = true := by decide
example : unavoidableExtensionTimely 12 13 11 = false := by decide

def professionalExtensionEligible (professionalInvestor changed : Bool) (f : DesignatedInvestorFacts) : Bool :=
  professionalInvestor && changed && designatedInvestor f

example : professionalExtensionEligible true true ⟨true, false, false⟩ = true := by decide
example : professionalExtensionEligible false true ⟨true, false, false⟩ = false := by decide
example : professionalExtensionEligible true true ⟨true, false, true⟩ = false := by decide

def professionalDeadlineReferenceMonth (simpleInvestment : Bool) (changeMonth quarterLastMonth : Nat) : Nat :=
  if simpleInvestment then quarterLastMonth else changeMonth

example : professionalDeadlineReferenceMonth true 1 3 = 3 := by decide
example : professionalDeadlineReferenceMonth false 1 3 = 1 := by decide

def professionalExtensionTimely (simpleInvestment : Bool) (changeMonth quarterLastMonth reportMonth reportDay : Nat) : Bool :=
  withinFollowingMonthTenth (professionalDeadlineReferenceMonth simpleInvestment changeMonth quarterLastMonth) reportMonth reportDay

example : professionalExtensionTimely true 1 3 4 10 = true := by decide
example : professionalExtensionTimely true 1 3 4 11 = false := by decide
example : professionalExtensionTimely false 1 3 2 10 = true := by decide
example : professionalExtensionTimely false 1 3 2 11 = false := by decide

structure ReportingSubject where
  listedIssuer : Bool
  officer : Bool
  commercialActArt401TwoPara1ItemPerson : Bool
  majorShareholder : Bool

def reportingSubject (f : ReportingSubject) : Bool :=
  f.listedIssuer && (f.officer || f.commercialActArt401TwoPara1ItemPerson || f.majorShareholder)

example : reportingSubject ⟨true, true, false, false⟩ = true := by decide
example : reportingSubject ⟨true, false, true, false⟩ = true := by decide
example : reportingSubject ⟨true, false, false, true⟩ = true := by decide
example : reportingSubject ⟨false, true, false, false⟩ = false := by decide
example : reportingSubject ⟨true, false, false, false⟩ = false := by decide

structure InitialReportFacts where
  subject : Bool
  becameOfficerOrMajor : Bool

def initialReportingRequired (f : InitialReportFacts) : Bool :=
  f.subject && f.becameOfficerOrMajor

example : initialReportingRequired ⟨true, true⟩ = true := by decide
example : initialReportingRequired ⟨true, false⟩ = false := by decide
example : initialReportingRequired ⟨false, true⟩ = false := by decide

structure OwnershipChangeFacts where
  subject : Bool
  specificSecuritiesOwnAccountChanged : Bool

def changeReportingRequired (f : OwnershipChangeFacts) (minorChange : Bool) : Bool :=
  f.subject && f.specificSecuritiesOwnAccountChanged && !minorChange

example : changeReportingRequired ⟨true, true⟩ false = true := by decide
example : changeReportingRequired ⟨true, true⟩ true = false := by decide
example : changeReportingRequired ⟨false, true⟩ false = false := by decide
example : changeReportingRequired ⟨true, false⟩ false = false := by decide

def changeReportingRequiredFromAmounts (f : OwnershipChangeFacts) (a : ChangeAmounts) : Bool :=
  changeReportingRequired f (minorOwnershipChange a)

example : changeReportingRequiredFromAmounts ⟨true, true⟩ ⟨1, 1, 1000, 1⟩ = true := by decide
example : changeReportingRequiredFromAmounts ⟨true, true⟩ ⟨1, 1, 1, 1⟩ = false := by decide

structure ChangeTimingFacts where
  regularTimely : Bool
  unavoidableEligible : Bool
  unavoidableTimely : Bool
  professionalEligible : Bool
  professionalTimely : Bool

def changeReportTimely (f : ChangeTimingFacts) : Bool :=
  f.regularTimely || (f.unavoidableEligible && f.unavoidableTimely) ||
  (f.professionalEligible && f.professionalTimely)

example : changeReportTimely ⟨true, false, false, false, false⟩ = true := by decide
example : changeReportTimely ⟨false, true, true, false, false⟩ = true := by decide
example : changeReportTimely ⟨false, false, false, true, true⟩ = true := by decide
example : changeReportTimely ⟨false, false, true, false, true⟩ = false := by decide
example : changeReportTimely ⟨false, true, false, true, false⟩ = false := by decide

def changeReportTimelyFromRules (subject changed professionalInvestor simpleInvestment : Bool) (unavoidable : UnavoidableFacts) (investor : DesignatedInvestorFacts) (days : List Bool) (changeMonth quarterLastMonth reportMonth reportDay : Nat) : Bool :=
  changeReportTimely ⟨regularReportTimely days,
    unavoidableExtensionEligible subject changed unavoidable,
    unavoidableExtensionTimely changeMonth reportMonth reportDay,
    professionalExtensionEligible (subject && professionalInvestor) changed investor,
    professionalExtensionTimely simpleInvestment changeMonth quarterLastMonth reportMonth reportDay⟩

example : changeReportTimelyFromRules true true false false ⟨false, false, false, false⟩ ⟨false, false, false⟩ [false] 1 3 1 2 = true := by decide
example : changeReportTimelyFromRules true true false false ⟨true, false, false, false⟩ ⟨false, false, false⟩ [false, false, false, false, false, false] 1 3 2 10 = true := by decide
example : changeReportTimelyFromRules true true true true ⟨true, false, false, false⟩ ⟨true, false, false⟩ [false, false, false, false, false, false] 1 3 4 10 = true := by decide
example : changeReportTimelyFromRules true true true true ⟨true, false, false, false⟩ ⟨true, false, false⟩ [false, false, false, false, false, false] 1 3 4 11 = false := by decide
example : changeReportTimelyFromRules true true false false ⟨false, false, false, false⟩ ⟨false, false, false⟩ [false, false, false, false, false, false] 1 3 2 10 = false := by decide


structure ReportSubmissionFacts where
  sentToSecuritiesFuturesCommission : Bool
  sentToExchange : Bool
  includesOwnAccountSpecificSecuritiesSituationOrChange : Bool
  noticeMethodSatisfied : Bool

def reportSubmissionComplete (f : ReportSubmissionFacts) (fields : OwnershipReportFields) : Bool :=
  f.sentToSecuritiesFuturesCommission && f.sentToExchange &&
  f.includesOwnAccountSpecificSecuritiesSituationOrChange &&
  f.noticeMethodSatisfied && ownershipReportFieldsComplete fields

example : reportSubmissionComplete ⟨true, true, true, true⟩ ⟨true, true, true⟩ = true := by decide
example : reportSubmissionComplete ⟨true, false, true, true⟩ ⟨true, true, true⟩ = false := by decide
example : reportSubmissionComplete ⟨true, true, true, false⟩ ⟨true, true, true⟩ = false := by decide
example : reportSubmissionComplete ⟨true, true, true, true⟩ ⟨true, false, true⟩ = false := by decide

def retentionDurationSatisfied (retainedFullYears : Nat) : Bool :=
  decide (3 ≤ retainedFullYears)

example : retentionDurationSatisfied 3 = true := by decide
example : retentionDurationSatisfied 2 = false := by decide

structure RegistryFacts where
  commissionRetainedForRequiredPeriod : Bool
  exchangeRetainedForRequiredPeriod : Bool
  commissionDisclosedViaWebsiteOrSimilar : Bool
  exchangeDisclosedViaWebsiteOrSimilar : Bool

def registryRequirementsSatisfied (f : RegistryFacts) : Bool :=
  f.commissionRetainedForRequiredPeriod && f.exchangeRetainedForRequiredPeriod &&
  f.commissionDisclosedViaWebsiteOrSimilar && f.exchangeDisclosedViaWebsiteOrSimilar

example : registryRequirementsSatisfied ⟨true, true, true, true⟩ = true := by decide
example : registryRequirementsSatisfied ⟨true, false, true, true⟩ = false := by decide
example : registryRequirementsSatisfied ⟨true, true, false, true⟩ = false := by decide

end KR.Act_010513.Art_173
