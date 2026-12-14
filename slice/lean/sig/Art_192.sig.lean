import LawSlice.Basic

namespace KR.Act_010513.Art_192

-- nodes: KR:decree:010817:20261209#223-0-3 KR:decree:010817:20261209#223-0-4
def principalBelowFiftyEok (principalWon : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#223-0-3 KR:decree:010817:20261209#223-0-4
def smallTrustAnniversaryYears (isFundUnder81_3_1 : Bool) : Nat :=
  if isFundUnder81_3_1 then 2 else 1

-- nodes: KR:decree:010817:20261209#224_2-0-3
def initialMonthNotElapsed (completedCalendarMonthsSinceInitialTrustEstablishment : Nat) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#224_2-0-4
def singleBeneficiaryMonthNotElapsed (completedCalendarMonthsSinceBeneficiaryCountBecameOne : Nat) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-2-5
def singleBeneficiaryCount (beneficiaryCount : Nat) : Bool :=
  BODY

structure SmallTrustFacts where
  nonPrivateInvestmentTrust : Bool
  canAdditionallyRaiseInvestmentWhileExisting : Bool
  principalBelowFiftyEokOnFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme : Bool
  principalContinuouslyBelowFiftyEokForOneMonthAfterFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme : Bool

-- nodes: KR:decree:010817:20261209#223-0-3
def smallTrustAtAnniversary (f : SmallTrustFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#223-0-3 KR:decree:010817:20261209#223-0-4
def smallTrustForContinuousMonth (f : SmallTrustFacts) : Bool :=
  BODY

structure ApprovalExemptionFacts where
  allBeneficiariesConsented : Bool
  receivedRedemptionClaimsForAllBeneficiarySecuritiesOfThatTrustAndIntendsToTerminateTrustContract : Bool
  satisfiesFscNotifiedCriteria : Bool

-- nodes: KR:decree:010817:20261209#223-0 KR:decree:010817:20261209#223-0-1 KR:decree:010817:20261209#223-0-2 KR:decree:010817:20261209#223-0-3 KR:decree:010817:20261209#223-0-4
def decreeApprovalExemption (f : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  BODY

structure VoluntaryTerminationFacts where
  managerEstablishedInvestmentTrust : Bool
  obtainedFscApprovalToTerminateInvestmentTrust : Bool
  noRiskOfHarmingBeneficiariesInterests : Bool
  terminatedInvestmentTrustWithoutFscApproval : Bool
  reportedThatTerminationToFscWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#192-1 KR:decree:010817:20261209#223-0
def voluntaryTerminationWithoutApprovalPermitted (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-1 KR:decree:010817:20261209#223-0
def voluntaryTerminationPermitted (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-1
def approvalExemptTerminationReportSatisfied (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  BODY

structure SpecialBeneficiaryFacts where
  beneficiaryIsSchoolCorporationUnderPrivateSchoolAct2_2 : Bool
  beneficiaryIsPublicInterestCorporationUnderPublicInterestCorporationAct2 : Bool
  beneficiaryIsInHouseLaborWelfareFundCorporationUnderLaborWelfareAct52_2 : Bool
  beneficiaryIsPersonUnderDecree10_3_13 : Bool
  beneficiaryIsPersonNotifiedByFsc : Bool
  beneficiaryInvestsInTrustEstablishedUnderFscNotifiedStandardsOnInvestmentStructureManagementEtc : Bool

-- nodes: KR:decree:010817:20261209#224_2-0-1_2 KR:decree:010817:20261209#224_2-0-1_2-1 KR:decree:010817:20261209#224_2-0-1_2-2 KR:decree:010817:20261209#224_2-0-1_2-3 KR:decree:010817:20261209#224_2-0-1_2-4 KR:decree:010817:20261209#224_2-0-1_2-5
def specialBeneficiaryInvestsInQualifiedTrust (f : SpecialBeneficiaryFacts) : Bool :=
  BODY

structure MandatoryExemptionFacts where
  beneficiaryIsPersonUnderAnyItemOfAct6_6 : Bool
  beneficiaryIsInvestmentTrustUnderItem1_2 : Bool
  beneficiaryIsInvestmentCompanyEstablishedUnder231_2Item1_2 : Bool
  oneMonthNotElapsedSinceInitialInvestmentTrustEstablishment : Bool
  oneMonthNotElapsedSinceInvestmentTrustBeneficiaryCountBecameOne : Bool

-- nodes: KR:decree:010817:20261209#224_2-0 KR:decree:010817:20261209#224_2-0-1 KR:decree:010817:20261209#224_2-0-1_2 KR:decree:010817:20261209#224_2-0-1_3 KR:decree:010817:20261209#224_2-0-1_4 KR:decree:010817:20261209#224_2-0-3 KR:decree:010817:20261209#224_2-0-4
def decreeMandatoryTerminationExemption (f : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  BODY

structure MandatoryTerminationFacts where
  managerEstablishedInvestmentTrust : Bool
  trustContractPeriodSpecifiedInTrustContractEnded : Bool
  beneficiaryMeetingResolvedInvestmentTrustTermination : Bool
  investmentTrustAbsorbedByMerger : Bool
  investmentTrustRegistrationRevoked : Bool
  beneficiaryCountBecameOne : Bool
  recognizedUnderAct6_6 : Bool
  noRiskOfHarmingSoundTradingOrder : Bool
  receivedTerminationOrderUnder249_9_1ForGeneralPrivateFundThatIsInvestmentTrust : Bool
  terminatedInvestmentTrustWithoutDelay : Bool
  reportedThatTerminationToFscWithoutDelay : Bool

-- nodes: KR:act:010513:20261209#192-2-5 KR:decree:010817:20261209#224_2-0
def singleBeneficiaryTerminationGround (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-2 KR:act:010513:20261209#192-2-1 KR:act:010513:20261209#192-2-2 KR:act:010513:20261209#192-2-3 KR:act:010513:20261209#192-2-4 KR:act:010513:20261209#192-2-5 KR:act:010513:20261209#192-2-6
def mandatoryTerminationGround (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-2
def mandatoryTerminationDutySatisfied (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  BODY

structure AssetDistributionFacts where
  managerEstablishedInvestmentTrust : Bool
  terminatesUnderParagraph1 : Bool
  terminatesUnderParagraph2OtherThanItem3 : Bool
  paysInvestmentTrustPropertyAssetsToRelevantBeneficiaryAccordingToTrustContract : Bool

-- nodes: KR:act:010513:20261209#192-3
def assetDistributionPermitted (f : AssetDistributionFacts) : Bool :=
  BODY

structure TerminationApplicationFacts where
  applicantSeekingInvestmentTrustTerminationApprovalUnder192_1 : Bool
  submittedTerminationApprovalApplicationToFsc : Bool
  statesTargetInvestmentTrustDetails : Bool
  statesInvestmentTrustTerminationReason : Bool
  statesTargetTrustManagerAndTrusteeAndInvestmentTraderAndBrokerDetails : Bool
  statesBeneficiaryDetails : Bool
  statesOtherFscNotifiedMatters : Bool
  attachedDocumentsProvingManagersTerminationDecision : Bool
  attachedFundPropertyStatementAsOfDayBeforeApprovalApplication : Bool
  attachedOtherFscNotifiedDocuments : Bool

-- nodes: KR:decree:010817:20261209#224-1 KR:decree:010817:20261209#224-1-1 KR:decree:010817:20261209#224-1-2 KR:decree:010817:20261209#224-1-3 KR:decree:010817:20261209#224-1-4 KR:decree:010817:20261209#224-1-5
def decreeApplicationContentsSatisfied (f : TerminationApplicationFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#224-2 KR:decree:010817:20261209#224-2-1 KR:decree:010817:20261209#224-2-2 KR:decree:010817:20261209#224-2-3
def decreeApplicationAttachmentsSatisfied (f : TerminationApplicationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-4 KR:decree:010817:20261209#224-1 KR:decree:010817:20261209#224-2
def terminationApplicationDutySatisfied (f : TerminationApplicationFacts) : Bool :=
  BODY

structure ReceivableTransferFacts where
  managerTerminatesTrustUnder192_1Or2 : Bool
  hasReceivableClaim : Bool
  acquiredThatReceivableClaimOnTrustTerminationDayAtFscNotifiedFairValue : Bool
  tradesThatReceivableClaimUnder87_1_3 : Bool

-- nodes: KR:decree:010817:20261209#224-3
def decreeReceivableTransferDutySatisfied (f : ReceivableTransferFacts) : Bool :=
  BODY

structure PayableTransferFacts where
  managerTerminatesTrustUnder192_1Or2 : Bool
  hasPayableDebt : Bool
  assumedThatPayableDebtOnTrustTerminationDayAtFscNotifiedFairValue : Bool
  thatPayableDebtIsFinalized : Bool
  tradesThatPayableDebtUnder87_1_3 : Bool

-- nodes: KR:decree:010817:20261209#224-4
def decreePayableTransferDutySatisfied (f : PayableTransferFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-4 KR:decree:010817:20261209#224-3 KR:decree:010817:20261209#224-4
def terminationDebtTreatmentSatisfied (r : ReceivableTransferFacts) (p : PayableTransferFacts) : Bool :=
  BODY

structure PartialTerminationFacts where
  managerEstablishedInvestmentTrust : Bool
  issuedBeneficiarySecuritiesRemainUnsold : Bool
  beneficiaryRequestedRedemptionOfBeneficiarySecurities : Bool
  beneficiaryClaimedPurchaseOfBeneficiarySecuritiesUnder191_1 : Bool

-- nodes: KR:decree:010817:20261209#225-0 KR:decree:010817:20261209#225-0-1 KR:decree:010817:20261209#225-0-2 KR:decree:010817:20261209#225-0-3
def decreePartialTerminationGround (f : PartialTerminationFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#192-5 KR:decree:010817:20261209#225-0
def partialTerminationPermitted (f : PartialTerminationFacts) : Bool :=
  BODY

end KR.Act_010513.Art_192
