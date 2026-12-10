-- 나 쪽(Gemini 4 Neon, 웹 high)이 뼈대와 원문만 보고 따로 쓴 본문(답이 길어 3묶음으로 나눠 받아 뼈대 순서로 이음). 견주기용이며 LawSlice 본 빌드에는 넣지 않는다.
import LawSlice.KR.Act_010513.Art_188

namespace KR.Act_010513.Art_188.Alt

open LawSlice
open KR.Act_010513.Art_188

def decree215RequiredMattersRecorded (f : Decree215ContractFacts) : Bool :=
  f.investmentTrustKindUnderArt229Recorded &&
  f.investmentTrustNameRecorded &&
  f.investmentTargetAssetsRecorded &&
  (f.mixedAssetCollectiveInvestmentSchemeUnderArt229Item4 ||
    f.principalInvestmentTargetAssetsSeparatelyRecorded) &&
  f.managerAndTrusteeWorkMattersRecorded &&
  f.beneficiaryCertificateAdditionalIssuanceAndCancellationMattersRecorded &&
  (!f.trustContractPeriodFixed || f.fixedTrustContractPeriodRecorded) &&
  f.investmentTrustPropertyValuationAndBasePriceCalculationMattersRecorded &&
  f.distributionOfAssetsOtherThanProfitEtcMattersRecorded &&
  f.managerAndTrusteeChangeMattersIncludingCausesProceduresLossCompensationAndDamagesRecorded &&
  f.trustContractChangeAndTerminationMattersRecorded &&
  f.investmentTrustAccountingPeriodRecorded &&
  f.fscNotifiedBeneficiaryProtectionMattersRecorded

def trustContractFormationSatisfied (managerIntendsToEstablishInvestmentTrust contractConcludedWithTrusteeBasedOnTrustContract : Bool) (f : TrustContractMatters) (d : Decree215ContractFacts) : Bool :=
  if managerIntendsToEstablishInvestmentTrust then
    contractConcludedWithTrusteeBasedOnTrustContract &&
    f.managerAndTrusteeTradeNamesRecorded &&
    f.trustPrincipalValueAndTotalUnitsOfBeneficiaryRightsIssuedUnderArt189Paras1And3Recorded &&
    f.investmentTrustPropertyOperationAndManagementMattersRecorded &&
    f.profitDistributionAndRedemptionMattersRecorded &&
    f.managerTrusteeEtcRemunerationAndOtherFeeCalculationPaymentTimeAndMethodRecorded &&
    (!f.managerOutsourcedBasePriceCalculation ||
      f.outsourcedBasePriceCalculationFeeBorneByRelevantInvestmentTrustPropertyStated) &&
    f.beneficiaryMeetingMattersRecorded &&
    f.disclosureAndReportMattersRecorded &&
    decree215RequiredMattersRecorded d
  else
    true

def twoOrMoreCollectiveInvestmentSchemesThreshold (collectiveInvestmentSchemeCount : Nat) : Bool :=
  decide (2 ≤ collectiveInvestmentSchemeCount)

def decree216TrusteeChangeExemption (f : Decree216TrusteeChangeFacts) : Bool :=
  f.entireTrustContractTransferredByBusinessTransferEtc ||
  (f.partOfTrustContractTransferredToComplyWithArt184Para4Art246Para1EtcRelatedLegislation &&
    f.partialTransferUnavoidableForComplianceWithRelatedLegislation) ||
  f.trusteeChangedByFscMeasuresUnderArt420Para3Items1And2 ||
  f.trusteeChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8 ||
  (f.assetsOfCollectiveInvestmentSchemesTransferredToAnotherMasterSchemeUnderDecree245Para5 &&
    f.numberOfCollectiveInvestmentSchemesWhoseAssetsWereTransferredAtLeastTwo &&
    f.trusteeOfThoseCollectiveInvestmentSchemesChangedDueToSuchAssetTransfer)

def decree217ManagerChangeException (f : Decree217ManagerChangeExceptionFacts) : Bool :=
  f.mergerSplitOrSplitMerger ||
  f.managerChangedByFscMeasuresUnderArt420Para3Items1And2 ||
  f.managerChangedByFscOrderUnderFinancialIndustryStructuralImprovementActArt10Para1Items6To8

def closedEndInvestmentTrust (fixedExistencePeriod beneficiaryCertificateRedemptionCannotBeRequested : Bool) : Bool :=
  fixedExistencePeriod && beneficiaryCertificateRedemptionCannotBeRequested

def decree217AdditionalResolutionMatter (f : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  let item1 :=
    f.investmentTrustKindUnderArt229Changed &&
    !(f.conversionToOtherInvestmentTrustKindPlannedFromEstablishment &&
      f.plannedConversionStatedInTrustContract)
  let item2 :=
    f.principalInvestmentTargetAssetsChanged
  let item2_2 :=
    f.investmentLimitForInvestmentTargetAssetsChanged &&
    f.changeCausedByInvestmentActUnderDecree80Para1Item3_2OutsideSubitems
  let item3 :=
    f.collectiveInvestmentManagerChanged &&
    !(decree217ManagerChangeException e)
  let item4 :=
    f.investmentTrustChanged &&
    !(closedEndInvestmentTrust
      f.priorInvestmentTrustHadFixedExistencePeriod
      f.priorInvestmentTrustBeneficiaryCertificateRedemptionCouldNotBeRequested) &&
    closedEndInvestmentTrust
      f.resultingInvestmentTrustHasFixedExistencePeriod
      f.resultingInvestmentTrustBeneficiaryCertificateRedemptionCannotBeRequested
  let item5 :=
    f.redemptionPaymentDateExtended
  let item6 :=
    f.otherFscNotifiedBeneficiaryProtectionMattersChanged
  let fscLimitedCase :=
    f.noRiskOfHarmToBeneficiaryProtectionAndStableInvestmentTrustPropertyOperation &&
    f.caseNotifiedByFsc
  if fscLimitedCase then
    item3 || item5 || item6
  else
    item1 || item2 || item2_2 || item3 || item4 || item5 || item6

def priorBeneficiaryMeetingResolutionRequired (f : ContractChangeFacts) (d216 : Decree216TrusteeChangeFacts) (d217 : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  let item1 :=
    f.managerTrusteeEtcRemunerationOrOtherFeesIncreased
  let item2 :=
    f.trusteeChanged &&
    !(f.trusteeChangedDueToMergerSplitOrSplitMerger ||
      decree216TrusteeChangeExemption d216)
  let item3 :=
    f.trustContractPeriodChanged &&
    !f.periodChangeStatedInTrustContractAtInvestmentTrustEstablishment
  let item4 :=
    decree217AdditionalResolutionMatter d217 e
  f.managerEstablishedInvestmentTrust &&
  f.intendsToChangeTrustContract &&
  (item1 || item2 || item3 || item4)

def trustContractChangeSatisfied (f : ContractChangeFacts) (d216 : Decree216TrusteeChangeFacts) (d217 : Decree217ChangeFacts) (e : Decree217ManagerChangeExceptionFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust && f.intendsToChangeTrustContract then
    f.changeContractConcludedWithTrustee &&
    (if priorBeneficiaryMeetingResolutionRequired f d216 d217 e then
      f.priorBeneficiaryMeetingResolutionUnderArt190Para5Main
    else
      true)
  else
    true

def trustContractChangeDisclosureSatisfied (f : ContractChangeDisclosureFacts) : Bool :=
  if f.managerEstablishedInvestmentTrust then
    (if f.trustContractChangedUnderPara2 then f.disclosedViaInternetHomepageEtc else true) &&
    (if f.trustContractChangedUnderPara2Latter then
      f.disclosedViaInternetHomepageEtc && f.changeNotifiedToBeneficiaries
    else
      true)
  else
    true

def trustPrincipalPaymentSatisfied (managerEstablishingInvestmentTrustUnderPara1IncludingAdditionalEstablishment fullPrincipalSpecifiedInRelevantTrustContractPaidInMoneyToTrustee : Bool) : Bool :=
  if managerEstablishingInvestmentTrustUnderPara1IncludingAdditionalEstablishment then
    fullPrincipalSpecifiedInRelevantTrustContractPaidInMoneyToTrustee
  else
    true

end KR.Act_010513.Art_188.Alt
