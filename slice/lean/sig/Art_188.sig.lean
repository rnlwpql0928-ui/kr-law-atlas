import LawSlice.Basic

namespace KR.Act_010513.Art_188

structure Decree215ContractFacts where
  investmentTrustKindUnderArt229Recorded : Bool
  investmentTrustNameRecorded : Bool
  investmentTargetAssetsRecorded : Bool
  mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 : Bool
  principalInvestmentTargetAssetsSeparatelyRecorded : Bool
  managerAndTrusteeWorkMattersRecorded : Bool
  beneficiaryCertificateAdditionalIssuanceAndCancellationMattersRecorded : Bool
  trustContractPeriodFixed : Bool
  fixedTrustContractPeriodRecorded : Bool
  investmentTrustPropertyValuationAndBasePriceCalculationMattersRecorded : Bool
  distributionOfAssetsOtherThanProfitEtcMattersRecorded : Bool
  managerAndTrusteeChangeMattersIncludingCausesProceduresLossCompensationAndDamagesRecorded : Bool
  trustContractChangeAndTerminationMattersRecorded : Bool
  investmentTrustAccountingPeriodRecorded : Bool
  fscNotifiedBeneficiaryProtectionMattersRecorded : Bool

-- nodes: KR:decree:010817:20261209#215-0 KR:decree:010817:20261209#215-0-1 KR:decree:010817:20261209#215-0-2 KR:decree:010817:20261209#215-0-3 KR:decree:010817:20261209#215-0-4 KR:decree:010817:20261209#215-0-5 KR:decree:010817:20261209#215-0-6 KR:decree:010817:20261209#215-0-7 KR:decree:010817:20261209#215-0-8 KR:decree:010817:20261209#215-0-9 KR:decree:010817:20261209#215-0-10 KR:decree:010817:20261209#215-0-11 KR:decree:010817:20261209#215-0-12
def decree215RequiredMattersRecorded (f : Decree215ContractFacts) : Bool :=
  BODY

structure TrustContractMatters where
  managerAndTrusteeTradeNamesRecorded : Bool
  trustPrincipalValueAndTotalUnitsOfBeneficiaryRightsIssuedUnderArt189Paras1And3Recorded : Bool
  investmentTrustPropertyOperationAndManagementMattersRecorded : Bool
  profitDistributionAndRedemptionMattersRecorded : Bool
  managerTrusteeEtcRemunerationAndOtherFeeCalculationPaymentTimeAndMethodRecorded : Bool
  managerOutsourcedBasePriceCalculation : Bool
  outsourcedBasePriceCalculationFeeBorneByRelevantInvestmentTrustPropertyStated : Bool
  beneficiaryMeetingMattersRecorded : Bool
  disclosureAndReportMattersRecorded : Bool

-- nodes: KR:act:010513:20261209#188-1 KR:act:010513:20261209#188-1-1 KR:act:010513:20261209#188-1-2 KR:act:010513:20261209#188-1-3 KR:act:010513:20261209#188-1-4 KR:act:010513:20261209#188-1-5 KR:act:010513:20261209#188-1-6 KR:act:010513:20261209#188-1-7 KR:act:010513:20261209#188-1-8
def trustContractFormationSatisfied (managerIntendsToEstablishInvestmentTrust contractConcludedWithTrusteeBasedOnTrustContract : Bool) (f : TrustContractMatters) (d : Decree215ContractFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#216-0-5
def twoOrMoreCollectiveInvestmentSchemesThreshold (collectiveInvestmentSchemeCount : Nat) : Bool :=
  BODY

structure Decree216TrusteeChangeFacts where
  entireTrustContractTransferredByBusinessTransferEtc : Bool
  partOfTrustContractTransferredToComplyWithArt184Para4Art246Para1EtcRelatedLegislation : Bool
  partialTransferUnavoidableForComplianceWithRelatedLegislation : Bool
  trusteeChangedByFscMeasuresUnderArt420Para3Items1And2 : Bool
  trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8 : Bool
  assetsOfCollectiveInvestmentSchemesTransferredToAnotherMasterSchemeUnderDecree245Para5 : Bool
  numberOfCollectiveInvestmentSchemesWhoseAssetsWereTransferredAtLeastTwo : Bool
  trusteeOfThoseCollectiveInvestmentSchemesChangedDueToSuchAssetTransfer : Bool

-- nodes: KR:decree:010817:20261209#216-0 KR:decree:010817:20261209#216-0-1 KR:decree:010817:20261209#216-0-2 KR:decree:010817:20261209#216-0-3 KR:decree:010817:20261209#216-0-4 KR:decree:010817:20261209#216-0-5
def decree216TrusteeChangeExemption (f : Decree216TrusteeChangeFacts) : Bool :=
  BODY

structure Decree217ManagerChangeExceptionFacts where
  mergerSplitOrSplitMerger : Bool
  managerChangedByFscMeasuresUnderArt420Para3Items1And2 : Bool
  managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8 : Bool

-- nodes: KR:decree:010817:20261209#217-0-3 KR:decree:010817:20261209#217-0-3-1 KR:decree:010817:20261209#217-0-3-2 KR:decree:010817:20261209#217-0-3-3
def decree217ManagerChangeException (f : Decree217ManagerChangeExceptionFacts) : Bool :=
  BODY

-- nodes: KR:decree:010817:20261209#217-0-4
def closedEndInvestmentTrust (fixedExistencePeriod beneficiaryCertificateRedemptionCannotBeRequested : Bool) : Bool :=
  BODY

structure Decree217ChangeFacts where
  investmentTrustKindUnderArt229Changed : Bool
  conversionToOtherInvestmentTrustKindPlannedFromEstablishment : Bool
  plannedConversionStatedInTrustContract : Bool
  principalInvestmentTargetAssetsChanged : Bool
  investmentLimitForInvestmentTargetAssetsChanged : Bool
  changeCausedByInvestmentActUnderDecree80Para1Item3_2OutsideSubitems : Bool
  collectiveInvestmentManagerChanged : Bool
  investmentTrustChanged : Bool
  priorInvestmentTrustHadFixedExistencePeriod : Bool
  priorInvestmentTrustBeneficiaryCertificateRedemptionCouldNotBeRequested : Bool
  resultingInvestmentTrustHasFixedExistencePeriod : Bool
  resultingInvestmentTrustBeneficiaryCertificateRedemptionCannotBeRequested : Bool
  redemptionPaymentDateExtended : Bool
  otherFscNotifiedBeneficiaryProtectionMattersChanged : Bool
  noRiskOfHarmToBeneficiaryProtectionAndStableInvestmentTrustPropertyOperation : Bool
  caseNotifiedByFsc : Bool

-- nodes: KR:decree:010817:20261209#217-0 KR:decree:010817:20261209#217-0-1 KR:decree:010817:20261209#217-0-2 KR:decree:010817:20261209#217-0-2_2 KR:decree:010817:20261209#217-0-3 KR:decree:010817:20261209#217-0-4 KR:decree:010817:20261209#217-0-5 KR:decree:010817:20261209#217-0-6
def decree217AdditionalResolutionMatter (f : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  BODY

structure ContractChangeFacts where
  managerEstablishedInvestmentTrust : Bool
  intendsToChangeTrustContract : Bool
  changeContractConcludedWithTrustee : Bool
  managerTrusteeEtcRemunerationOrOtherFeesIncreased : Bool
  trusteeChanged : Bool
  trusteeChangedDueToMergerSplitOrSplitMerger : Bool
  trustContractPeriodChanged : Bool
  periodChangeStatedInTrustContractAtInvestmentTrustEstablishment : Bool
  priorBeneficiaryMeetingResolutionUnderArt190Para5Main : Bool

-- nodes: KR:act:010513:20261209#188-2 KR:act:010513:20261209#188-2-1 KR:act:010513:20261209#188-2-2 KR:act:010513:20261209#188-2-3 KR:act:010513:20261209#188-2-4
def priorBeneficiaryMeetingResolutionRequired (f : ContractChangeFacts) (d216 : Decree216TrusteeChangeFacts) (d217 : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#188-2
def trustContractChangeSatisfied (f : ContractChangeFacts) (d216 : Decree216TrusteeChangeFacts) (d217 : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  BODY

structure ContractChangeDisclosureFacts where
  managerEstablishedInvestmentTrust : Bool
  trustContractChangedUnderPara2 : Bool
  disclosedViaInternetHomepageEtc : Bool
  trustContractChangedUnderPara2Latter : Bool
  changeNotifiedToBeneficiaries : Bool

-- nodes: KR:act:010513:20261209#188-3
def trustContractChangeDisclosureSatisfied (f : ContractChangeDisclosureFacts) : Bool :=
  BODY

-- nodes: KR:act:010513:20261209#188-4
def trustPrincipalPaymentSatisfied (managerEstablishingInvestmentTrustUnderPara1IncludingAdditionalEstablishment fullPrincipalSpecifiedInRelevantTrustContractPaidInMoneyToTrustee : Bool) : Bool :=
  BODY

end KR.Act_010513.Art_188
