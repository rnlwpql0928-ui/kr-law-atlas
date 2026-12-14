-- 나 쪽(Gemini 4 Neon, 웹 high)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 6묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_192

namespace KR.Act_010513.Art_192.Alt

open LawSlice
open KR.Act_010513.Art_192

def principalBelowFiftyEok (principalWon : Nat) : Bool :=
  decide (principalWon < 5000000000)

def initialMonthNotElapsed (completedCalendarMonthsSinceInitialTrustEstablishment : Nat) : Bool :=
  decide (completedCalendarMonthsSinceInitialTrustEstablishment < 1)

def singleBeneficiaryMonthNotElapsed (completedCalendarMonthsSinceBeneficiaryCountBecameOne : Nat) : Bool :=
  decide (completedCalendarMonthsSinceBeneficiaryCountBecameOne < 1)

def singleBeneficiaryCount (beneficiaryCount : Nat) : Bool :=
  decide (beneficiaryCount = 1)

def smallTrustAtAnniversary (f : SmallTrustFacts) : Bool :=
  f.nonPrivateInvestmentTrust &&
  f.canAdditionallyRaiseInvestmentWhileExisting &&
  f.principalBelowFiftyEokOnFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme

def smallTrustForContinuousMonth (f : SmallTrustFacts) : Bool :=
  f.nonPrivateInvestmentTrust &&
  f.canAdditionallyRaiseInvestmentWhileExisting &&
  f.principalContinuouslyBelowFiftyEokForOneMonthAfterFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme

def decreeApprovalExemption (f : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  (f.allBeneficiariesConsented ||
   f.receivedRedemptionClaimsForAllBeneficiarySecuritiesOfThatTrustAndIntendsToTerminateTrustContract ||
   Alt.smallTrustAtAnniversary s ||
   Alt.smallTrustForContinuousMonth s) &&
  f.satisfiesFscNotifiedCriteria

def voluntaryTerminationWithoutApprovalPermitted (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  f.managerEstablishedInvestmentTrust &&
  f.noRiskOfHarmingBeneficiariesInterests &&
  Alt.decreeApprovalExemption e s

def voluntaryTerminationPermitted (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  f.managerEstablishedInvestmentTrust &&
    (f.obtainedFscApprovalToTerminateInvestmentTrust ||
      voluntaryTerminationWithoutApprovalPermitted f e s)

def approvalExemptTerminationReportSatisfied (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust &&
      voluntaryTerminationWithoutApprovalPermitted f e s &&
      f.terminatedInvestmentTrustWithoutFscApproval then
    f.reportedThatTerminationToFscWithoutDelay
  else
    true

def specialBeneficiaryInvestsInQualifiedTrust (f : SpecialBeneficiaryFacts) : Bool :=
  (f.beneficiaryIsSchoolCorporationUnderPrivateSchoolAct2_2 ||
    f.beneficiaryIsPublicInterestCorporationUnderPublicInterestCorporationAct2 ||
    f.beneficiaryIsInHouseLaborWelfareFundCorporationUnderLaborWelfareAct52_2 ||
    f.beneficiaryIsPersonUnderDecree10_3_13 ||
    f.beneficiaryIsPersonNotifiedByFsc) &&
  f.beneficiaryInvestsInTrustEstablishedUnderFscNotifiedStandardsOnInvestmentStructureManagementEtc

def decreeMandatoryTerminationExemption (f : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  f.beneficiaryIsPersonUnderAnyItemOfAct6_6 ||
  specialBeneficiaryInvestsInQualifiedTrust s ||
  f.beneficiaryIsInvestmentTrustUnderItem1_2 ||
  f.beneficiaryIsInvestmentCompanyEstablishedUnder231_2Item1_2 ||
  f.oneMonthNotElapsedSinceInitialInvestmentTrustEstablishment ||
  f.oneMonthNotElapsedSinceInvestmentTrustBeneficiaryCountBecameOne

def singleBeneficiaryTerminationGround (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  f.beneficiaryCountBecameOne &&
    !((f.recognizedUnderAct6_6 || f.noRiskOfHarmingSoundTradingOrder) &&
      decreeMandatoryTerminationExemption e s)

def mandatoryTerminationGround (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  f.trustContractPeriodSpecifiedInTrustContractEnded ||
    f.beneficiaryMeetingResolvedInvestmentTrustTermination ||
    f.investmentTrustAbsorbedByMerger ||
    f.investmentTrustRegistrationRevoked ||
    singleBeneficiaryTerminationGround f e s ||
    f.receivedTerminationOrderUnder249_9_1ForGeneralPrivateFundThatIsInvestmentTrust

def mandatoryTerminationDutySatisfied (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && mandatoryTerminationGround f e s then
    f.terminatedInvestmentTrustWithoutDelay && f.reportedThatTerminationToFscWithoutDelay
  else
    true

def assetDistributionPermitted (f : AssetDistributionFacts) : Bool :=
  f.managerEstablishedInvestmentTrust &&
    (f.terminatesUnderParagraph1 || f.terminatesUnderParagraph2OtherThanItem3) &&
    f.paysInvestmentTrustPropertyAssetsToRelevantBeneficiaryAccordingToTrustContract

def decreeApplicationContentsSatisfied (f : TerminationApplicationFacts) : Bool :=
  f.statesTargetInvestmentTrustDetails &&
  f.statesInvestmentTrustTerminationReason &&
  f.statesTargetTrustManagerAndTrusteeAndInvestmentTraderAndBrokerDetails &&
  f.statesBeneficiaryDetails &&
  f.statesOtherFscNotifiedMatters

def decreeApplicationAttachmentsSatisfied (f : TerminationApplicationFacts) : Bool :=
  f.attachedDocumentsProvingManagersTerminationDecision &&
  f.attachedFundPropertyStatementAsOfDayBeforeApprovalApplication &&
  f.attachedOtherFscNotifiedDocuments

def terminationApplicationDutySatisfied (f : TerminationApplicationFacts) : Bool :=
  if f.applicantSeekingInvestmentTrustTerminationApprovalUnder192_1 then
    f.submittedTerminationApprovalApplicationToFsc &&
    Alt.decreeApplicationContentsSatisfied f &&
    Alt.decreeApplicationAttachmentsSatisfied f
  else
    true

def decreeReceivableTransferDutySatisfied (f : ReceivableTransferFacts) : Bool :=
  if f.managerTerminatesTrustUnder192_1Or2 && f.hasReceivableClaim then
    f.acquiredThatReceivableClaimOnTrustTerminationDayAtFscNotifiedFairValue ||
    f.tradesThatReceivableClaimUnder87_1_3
  else
    true

def decreePayableTransferDutySatisfied (f : PayableTransferFacts) : Bool :=
  if f.managerTerminatesTrustUnder192_1Or2 && f.hasPayableDebt then
    f.assumedThatPayableDebtOnTrustTerminationDayAtFscNotifiedFairValue ||
      (f.thatPayableDebtIsFinalized && f.tradesThatPayableDebtUnder87_1_3)
  else
    true

def terminationDebtTreatmentSatisfied (r : ReceivableTransferFacts) (p : PayableTransferFacts) : Bool :=
  decreeReceivableTransferDutySatisfied r && Alt.decreePayableTransferDutySatisfied p

def decreePartialTerminationGround (f : PartialTerminationFacts) : Bool :=
  f.issuedBeneficiarySecuritiesRemainUnsold ||
    f.beneficiaryRequestedRedemptionOfBeneficiarySecurities ||
    f.beneficiaryClaimedPurchaseOfBeneficiarySecuritiesUnder191_1

def partialTerminationPermitted (f : PartialTerminationFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && Alt.decreePartialTerminationGround f

end KR.Act_010513.Art_192.Alt
