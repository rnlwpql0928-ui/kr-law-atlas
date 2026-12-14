/-
@source law_id=010513 mst=289411 ef_yd=20261209 article=192 block_sha256=d9da78db00f71035eb59fb04dcec4e393a85e13560fc89292d0d7d5f63612971
@source law_id=010817 mst=292487 ef_yd=20261209 article=223 block_sha256=8ae3a800938f9a53c058494285841c07d9f5751615db752037bac6458263d154
@source law_id=010817 mst=292487 ef_yd=20261209 article=224 block_sha256=ac182010b7d5dcd91aa2a25b1cc8e7c3f223b2e3e8a4f230bf7c94b83631d3b4
@source law_id=010817 mst=292487 ef_yd=20261209 article=224_2 block_sha256=ff3ed530de50c04bd38e6999d52ba13e1e7a3b8667096fabd6d9ce8543d2e91c
@source law_id=010817 mst=292487 ef_yd=20261209 article=225 block_sha256=3209292c3da3848ed3278f2ec070f4595ee4a9713727f23c20a76f44d3d4ec82
-/

import LawSlice.Basic

namespace KR.Act_010513.Art_192

def principalBelowFiftyEok (principalWon : Nat) : Bool :=
  principalWon < 5000000000

example : principalBelowFiftyEok 4999999999 = true := by decide
example : principalBelowFiftyEok 5000000000 = false := by decide

def smallTrustAnniversaryYears (isFundUnder81_3_1 : Bool) : Nat :=
  if isFundUnder81_3_1 then 2 else 1

def initialMonthNotElapsed (completedCalendarMonthsSinceInitialTrustEstablishment : Nat) : Bool :=
  completedCalendarMonthsSinceInitialTrustEstablishment < 1

example : initialMonthNotElapsed 0 = true := by decide
example : initialMonthNotElapsed 1 = false := by decide

def singleBeneficiaryMonthNotElapsed (completedCalendarMonthsSinceBeneficiaryCountBecameOne : Nat) : Bool :=
  completedCalendarMonthsSinceBeneficiaryCountBecameOne < 1

example : singleBeneficiaryMonthNotElapsed 0 = true := by decide
example : singleBeneficiaryMonthNotElapsed 1 = false := by decide

def singleBeneficiaryCount (beneficiaryCount : Nat) : Bool :=
  beneficiaryCount == 1

example : singleBeneficiaryCount 1 = true := by decide
example : singleBeneficiaryCount 2 = false := by decide

structure SmallTrustFacts where
  nonPrivateInvestmentTrust : Bool
  canAdditionallyRaiseInvestmentWhileExisting : Bool
  principalBelowFiftyEokOnFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme : Bool
  principalContinuouslyBelowFiftyEokForOneMonthAfterFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme : Bool

def smallTrustAtAnniversary (f : SmallTrustFacts) : Bool :=
  f.nonPrivateInvestmentTrust && f.canAdditionallyRaiseInvestmentWhileExisting && f.principalBelowFiftyEokOnFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme

example : smallTrustAtAnniversary ⟨true, true, true, false⟩ = true := by decide
example : smallTrustAtAnniversary ⟨true, false, true, false⟩ = false := by decide

def smallTrustForContinuousMonth (f : SmallTrustFacts) : Bool :=
  f.nonPrivateInvestmentTrust && f.canAdditionallyRaiseInvestmentWhileExisting && f.principalContinuouslyBelowFiftyEokForOneMonthAfterFirstAnniversaryOrSecondAnniversaryForDecree81Para3Item1Scheme

example : smallTrustForContinuousMonth ⟨true, true, false, true⟩ = true := by decide
example : smallTrustForContinuousMonth ⟨true, false, false, true⟩ = false := by decide

structure ApprovalExemptionFacts where
  allBeneficiariesConsented : Bool
  receivedRedemptionClaimsForAllBeneficiarySecuritiesOfThatTrustAndIntendsToTerminateTrustContract : Bool
  satisfiesFscNotifiedCriteria : Bool

def decreeApprovalExemption (f : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  f.satisfiesFscNotifiedCriteria && (f.allBeneficiariesConsented || f.receivedRedemptionClaimsForAllBeneficiarySecuritiesOfThatTrustAndIntendsToTerminateTrustContract || smallTrustAtAnniversary s || smallTrustForContinuousMonth s)

example : decreeApprovalExemption ⟨true, false, true⟩ ⟨false, false, false, false⟩ = true := by decide
example : decreeApprovalExemption ⟨true, false, false⟩ ⟨true, true, true, true⟩ = false := by decide

structure VoluntaryTerminationFacts where
  managerEstablishedInvestmentTrust : Bool
  obtainedFscApprovalToTerminateInvestmentTrust : Bool
  noRiskOfHarmingBeneficiariesInterests : Bool
  terminatedInvestmentTrustWithoutFscApproval : Bool
  reportedThatTerminationToFscWithoutDelay : Bool

def voluntaryTerminationWithoutApprovalPermitted (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && f.noRiskOfHarmingBeneficiariesInterests && decreeApprovalExemption e s

example : voluntaryTerminationWithoutApprovalPermitted ⟨true, false, true, false, false⟩ ⟨true, false, true⟩ ⟨false, false, false, false⟩ = true := by decide
example : voluntaryTerminationWithoutApprovalPermitted ⟨true, false, false, false, false⟩ ⟨true, false, true⟩ ⟨false, false, false, false⟩ = false := by decide

def voluntaryTerminationPermitted (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && (f.obtainedFscApprovalToTerminateInvestmentTrust || voluntaryTerminationWithoutApprovalPermitted f e s)

example : voluntaryTerminationPermitted ⟨true, true, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false⟩ = true := by decide
example : voluntaryTerminationPermitted ⟨true, false, false, false, false⟩ ⟨false, false, false⟩ ⟨false, false, false, false⟩ = false := by decide

def approvalExemptTerminationReportSatisfied (f : VoluntaryTerminationFacts) (e : ApprovalExemptionFacts) (s : SmallTrustFacts) : Bool :=
  !(voluntaryTerminationWithoutApprovalPermitted f e s && f.terminatedInvestmentTrustWithoutFscApproval) || f.reportedThatTerminationToFscWithoutDelay

example : approvalExemptTerminationReportSatisfied ⟨true, false, true, true, true⟩ ⟨true, false, true⟩ ⟨false, false, false, false⟩ = true := by decide
example : approvalExemptTerminationReportSatisfied ⟨true, false, true, true, false⟩ ⟨true, false, true⟩ ⟨false, false, false, false⟩ = false := by decide

structure SpecialBeneficiaryFacts where
  beneficiaryIsSchoolCorporationUnderPrivateSchoolAct2_2 : Bool
  beneficiaryIsPublicInterestCorporationUnderPublicInterestCorporationAct2 : Bool
  beneficiaryIsInHouseLaborWelfareFundCorporationUnderLaborWelfareAct52_2 : Bool
  beneficiaryIsPersonUnderDecree10_3_13 : Bool
  beneficiaryIsPersonNotifiedByFsc : Bool
  beneficiaryInvestsInTrustEstablishedUnderFscNotifiedStandardsOnInvestmentStructureManagementEtc : Bool

def specialBeneficiaryInvestsInQualifiedTrust (f : SpecialBeneficiaryFacts) : Bool :=
  (f.beneficiaryIsSchoolCorporationUnderPrivateSchoolAct2_2 || f.beneficiaryIsPublicInterestCorporationUnderPublicInterestCorporationAct2 || f.beneficiaryIsInHouseLaborWelfareFundCorporationUnderLaborWelfareAct52_2 || f.beneficiaryIsPersonUnderDecree10_3_13 || f.beneficiaryIsPersonNotifiedByFsc) && f.beneficiaryInvestsInTrustEstablishedUnderFscNotifiedStandardsOnInvestmentStructureManagementEtc

example : specialBeneficiaryInvestsInQualifiedTrust ⟨true, false, false, false, false, true⟩ = true := by decide
example : specialBeneficiaryInvestsInQualifiedTrust ⟨true, false, false, false, false, false⟩ = false := by decide

structure MandatoryExemptionFacts where
  beneficiaryIsPersonUnderAnyItemOfAct6_6 : Bool
  beneficiaryIsInvestmentTrustUnderItem1_2 : Bool
  beneficiaryIsInvestmentCompanyEstablishedUnder231_2Item1_2 : Bool
  oneMonthNotElapsedSinceInitialInvestmentTrustEstablishment : Bool
  oneMonthNotElapsedSinceInvestmentTrustBeneficiaryCountBecameOne : Bool

def decreeMandatoryTerminationExemption (f : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  f.beneficiaryIsPersonUnderAnyItemOfAct6_6 || specialBeneficiaryInvestsInQualifiedTrust s || f.beneficiaryIsInvestmentTrustUnderItem1_2 || f.beneficiaryIsInvestmentCompanyEstablishedUnder231_2Item1_2 || f.oneMonthNotElapsedSinceInitialInvestmentTrustEstablishment || f.oneMonthNotElapsedSinceInvestmentTrustBeneficiaryCountBecameOne

example : decreeMandatoryTerminationExemption ⟨false, false, false, true, false⟩ ⟨false, false, false, false, false, false⟩ = true := by decide
example : decreeMandatoryTerminationExemption ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = false := by decide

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

def singleBeneficiaryTerminationGround (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  f.beneficiaryCountBecameOne && !((f.recognizedUnderAct6_6 || f.noRiskOfHarmingSoundTradingOrder) && decreeMandatoryTerminationExemption e s)

example : singleBeneficiaryTerminationGround ⟨true, false, false, false, false, true, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = true := by decide
example : singleBeneficiaryTerminationGround ⟨true, false, false, false, false, true, true, false, false, false, false⟩ ⟨true, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = false := by decide
example : singleBeneficiaryTerminationGround ⟨true, false, false, false, false, true, true, true, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = true := by decide

def mandatoryTerminationGround (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  f.trustContractPeriodSpecifiedInTrustContractEnded || f.beneficiaryMeetingResolvedInvestmentTrustTermination || f.investmentTrustAbsorbedByMerger || f.investmentTrustRegistrationRevoked || singleBeneficiaryTerminationGround f e s || f.receivedTerminationOrderUnder249_9_1ForGeneralPrivateFundThatIsInvestmentTrust

example : mandatoryTerminationGround ⟨false, true, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = true := by decide
example : mandatoryTerminationGround ⟨true, false, false, false, false, false, false, false, false, false, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = false := by decide

def mandatoryTerminationDutySatisfied (f : MandatoryTerminationFacts) (e : MandatoryExemptionFacts) (s : SpecialBeneficiaryFacts) : Bool :=
  !(f.managerEstablishedInvestmentTrust && mandatoryTerminationGround f e s) || (f.terminatedInvestmentTrustWithoutDelay && f.reportedThatTerminationToFscWithoutDelay)

example : mandatoryTerminationDutySatisfied ⟨true, true, false, false, false, false, false, false, false, true, true⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = true := by decide
example : mandatoryTerminationDutySatisfied ⟨true, true, false, false, false, false, false, false, false, true, false⟩ ⟨false, false, false, false, false⟩ ⟨false, false, false, false, false, false⟩ = false := by decide

structure AssetDistributionFacts where
  managerEstablishedInvestmentTrust : Bool
  terminatesUnderParagraph1 : Bool
  terminatesUnderParagraph2OtherThanItem3 : Bool
  paysInvestmentTrustPropertyAssetsToRelevantBeneficiaryAccordingToTrustContract : Bool

def assetDistributionPermitted (f : AssetDistributionFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && (f.terminatesUnderParagraph1 || f.terminatesUnderParagraph2OtherThanItem3) && f.paysInvestmentTrustPropertyAssetsToRelevantBeneficiaryAccordingToTrustContract

example : assetDistributionPermitted ⟨true, false, true, true⟩ = true := by decide
example : assetDistributionPermitted ⟨true, false, false, true⟩ = false := by decide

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

def decreeApplicationContentsSatisfied (f : TerminationApplicationFacts) : Bool :=
  f.statesTargetInvestmentTrustDetails && f.statesInvestmentTrustTerminationReason && f.statesTargetTrustManagerAndTrusteeAndInvestmentTraderAndBrokerDetails && f.statesBeneficiaryDetails && f.statesOtherFscNotifiedMatters

example : decreeApplicationContentsSatisfied ⟨true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decreeApplicationContentsSatisfied ⟨true, true, true, true, false, true, true, true, true, true⟩ = false := by decide

def decreeApplicationAttachmentsSatisfied (f : TerminationApplicationFacts) : Bool :=
  f.attachedDocumentsProvingManagersTerminationDecision && f.attachedFundPropertyStatementAsOfDayBeforeApprovalApplication && f.attachedOtherFscNotifiedDocuments

example : decreeApplicationAttachmentsSatisfied ⟨true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : decreeApplicationAttachmentsSatisfied ⟨true, true, true, true, true, true, true, true, false, true⟩ = false := by decide

def terminationApplicationDutySatisfied (f : TerminationApplicationFacts) : Bool :=
  !f.applicantSeekingInvestmentTrustTerminationApprovalUnder192_1 || (f.submittedTerminationApprovalApplicationToFsc && decreeApplicationContentsSatisfied f && decreeApplicationAttachmentsSatisfied f)

example : terminationApplicationDutySatisfied ⟨true, true, true, true, true, true, true, true, true, true⟩ = true := by decide
example : terminationApplicationDutySatisfied ⟨true, false, true, true, true, true, true, true, true, true⟩ = false := by decide

structure ReceivableTransferFacts where
  managerTerminatesTrustUnder192_1Or2 : Bool
  hasReceivableClaim : Bool
  acquiredThatReceivableClaimOnTrustTerminationDayAtFscNotifiedFairValue : Bool
  tradesThatReceivableClaimUnder87_1_3 : Bool

def decreeReceivableTransferDutySatisfied (f : ReceivableTransferFacts) : Bool :=
  !(f.managerTerminatesTrustUnder192_1Or2 && f.hasReceivableClaim) || f.acquiredThatReceivableClaimOnTrustTerminationDayAtFscNotifiedFairValue || f.tradesThatReceivableClaimUnder87_1_3

example : decreeReceivableTransferDutySatisfied ⟨true, true, false, true⟩ = true := by decide
example : decreeReceivableTransferDutySatisfied ⟨true, true, false, false⟩ = false := by decide

structure PayableTransferFacts where
  managerTerminatesTrustUnder192_1Or2 : Bool
  hasPayableDebt : Bool
  assumedThatPayableDebtOnTrustTerminationDayAtFscNotifiedFairValue : Bool
  thatPayableDebtIsFinalized : Bool
  tradesThatPayableDebtUnder87_1_3 : Bool

def decreePayableTransferDutySatisfied (f : PayableTransferFacts) : Bool :=
  !(f.managerTerminatesTrustUnder192_1Or2 && f.hasPayableDebt) || f.assumedThatPayableDebtOnTrustTerminationDayAtFscNotifiedFairValue || (f.thatPayableDebtIsFinalized && f.tradesThatPayableDebtUnder87_1_3)

example : decreePayableTransferDutySatisfied ⟨true, true, false, true, true⟩ = true := by decide
example : decreePayableTransferDutySatisfied ⟨true, true, false, false, true⟩ = false := by decide

def terminationDebtTreatmentSatisfied (r : ReceivableTransferFacts) (p : PayableTransferFacts) : Bool :=
  decreeReceivableTransferDutySatisfied r && decreePayableTransferDutySatisfied p

example : terminationDebtTreatmentSatisfied ⟨true, true, true, false⟩ ⟨true, true, true, false, false⟩ = true := by decide
example : terminationDebtTreatmentSatisfied ⟨true, true, false, false⟩ ⟨true, true, true, false, false⟩ = false := by decide

structure PartialTerminationFacts where
  managerEstablishedInvestmentTrust : Bool
  issuedBeneficiarySecuritiesRemainUnsold : Bool
  beneficiaryRequestedRedemptionOfBeneficiarySecurities : Bool
  beneficiaryClaimedPurchaseOfBeneficiarySecuritiesUnder191_1 : Bool

def decreePartialTerminationGround (f : PartialTerminationFacts) : Bool :=
  f.issuedBeneficiarySecuritiesRemainUnsold || f.beneficiaryRequestedRedemptionOfBeneficiarySecurities || f.beneficiaryClaimedPurchaseOfBeneficiarySecuritiesUnder191_1

example : decreePartialTerminationGround ⟨false, true, false, false⟩ = true := by decide
example : decreePartialTerminationGround ⟨true, false, false, false⟩ = false := by decide

def partialTerminationPermitted (f : PartialTerminationFacts) : Bool :=
  f.managerEstablishedInvestmentTrust && decreePartialTerminationGround f

example : partialTerminationPermitted ⟨true, false, true, false⟩ = true := by decide
example : partialTerminationPermitted ⟨false, false, true, false⟩ = false := by decide

end KR.Act_010513.Art_192
