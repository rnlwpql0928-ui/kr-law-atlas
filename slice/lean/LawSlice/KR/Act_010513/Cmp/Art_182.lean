import LawSlice.KR.Act_010513.Art_182
import LawSlice.KR.Act_010513.Alt.Art_182

namespace KR.Act_010513.Art_182.Cmp

-- Enumerate finite domains; sample only the functions whose input product exceeds the limit
-- or whose input type has no finite domain.
set_option maxRecDepth 4096
set_option maxHeartbeats 0

private def allBool : List Bool := [true, false]
private def allFundForm : List FundForm := [.trust, .company, .limitedCompany, .limitedPartnershipCompany, .limitedLiabilityCompany, .limitedPartnership, .anonymousPartnership]

private def allRegistrant : List Registrant :=
  allFundForm.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.map (fun v2 =>
        ⟨v0, v1, v2⟩)))

private def showRegistrant (x : Registrant) : String :=
  "{form=" ++ reprStr x.form ++
  ", isCollectiveInvestmentManagerOfFund=" ++ toString x.isCollectiveInvestmentManagerOfFund ++
  ", isRelevantInvestmentCompanyEtc=" ++ toString x.isRelevantInvestmentCompanyEtc ++ "}"

private def allSuspensionFacts : List SuspensionFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.map (fun v3 =>
          ⟨v0, v1, v2, v3⟩))))

private def showSuspensionFacts (x : SuspensionFacts) : String :=
  "{fundAssetManagingCollectiveInvestmentManagerSuspended=" ++ toString x.fundAssetManagingCollectiveInvestmentManagerSuspended ++
  ", fundAssetHoldingAndManagingTrusteeSuspended=" ++ toString x.fundAssetHoldingAndManagingTrusteeSuspended ++
  ", fundSecuritiesSellingDealerOrBrokerSuspended=" ++ toString x.fundSecuritiesSellingDealerOrBrokerSuspended ++
  ", generalAdministratorDelegatedArticle184Paragraph6WorkByThatInvestmentCompanySuspended=" ++ toString x.generalAdministratorDelegatedArticle184Paragraph6WorkByThatInvestmentCompanySuspended ++ "}"

private def allOtherFundRatioFacts : List OtherFundRatioFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.flatMap (fun v3 =>
          allBool.flatMap (fun v4 =>
            allBool.map (fun v5 =>
              ⟨v0, v1, v2, v3, v4, v5⟩))))))

private def showOtherFundRatioFacts (x : OtherFundRatioFacts) : String :=
  "{otherFundManagedBySameManager=" ++ toString x.otherFundManagedBySameManager ++
  ", canRaiseAdditionalInvestmentDuringExistence=" ++ toString x.canRaiseAdditionalInvestmentDuringExistence ++
  ", isPrivateCollectiveInvestmentScheme=" ++ toString x.isPrivateCollectiveInvestmentScheme ++
  ", oneYearHasPassedSinceSetupOrEstablishment=" ++ toString x.oneYearHasPassedSinceSetupOrEstablishment ++
  ", principalBelowFiftyEok=" ++ toString x.principalBelowFiftyEok ++
  ", fundDesignatedByFscNotice=" ++ toString x.fundDesignatedByFscNotice ++ "}"

private def allPurchasePlanFacts : List PurchasePlanFacts :=
  allBool.flatMap (fun v0 =>
    allBool.map (fun v1 =>
      ⟨v0, v1⟩))

private def showPurchasePlanFacts (x : PurchasePlanFacts) : String :=
  "{purchasePlanForSecuritiesOfFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers=" ++ toString x.purchasePlanForSecuritiesOfFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers ++
  ", purchasePlanMeetsFscNoticeScaleAndPeriodEtc=" ++ toString x.purchasePlanMeetsFscNoticeScaleAndPeriodEtc ++ "}"

private def allContributionPlanFacts : List ContributionPlanFacts :=
  allBool.flatMap (fun v0 =>
    allBool.map (fun v1 =>
      ⟨v0, v1⟩))

private def showContributionPlanFacts (x : ContributionPlanFacts) : String :=
  "{contributionPlanForFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers=" ++ toString x.contributionPlanForFundToBeRegisteredEstablishedByThatManagerOrItsMajorShareholdersAffiliatesOrProspectusSpecifiedFundAssetManagers ++
  ", contributionPlanMeetsFscNoticeScaleAndPeriodEtc=" ++ toString x.contributionPlanMeetsFscNoticeScaleAndPeriodEtc ++ "}"

private def allRatioExceptionFacts : List RatioExceptionFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.map (fun v2 =>
        ⟨v0, v1, v2⟩)))

private def showRatioExceptionFacts (x : RatioExceptionFacts) : String :=
  "{lowRiskOfHarmingSoundTradingOrderAndInvestorProtection=" ++ toString x.lowRiskOfHarmingSoundTradingOrderAndInvestorProtection ++
  ", fscNoticeCase=" ++ toString x.fscNoticeCase ++
  ", fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred=" ++ toString x.fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred ++ "}"

private def allDecree209Facts : List Decree209Facts :=
  allBool.flatMap (fun v0 =>
    allPurchasePlanFacts.flatMap (fun v1 =>
      allContributionPlanFacts.flatMap (fun v2 =>
        allRatioExceptionFacts.flatMap (fun v3 =>
          allBool.flatMap (fun v4 =>
            allBool.flatMap (fun v5 =>
              allBool.map (fun v6 =>
                ⟨v0, v1, v2, v3, v4, v5, v6⟩)))))))

private def showDecree209Facts (x : Decree209Facts) : String :=
  "{foreignFundRegisteredUnderAct279Paragraph2Item1=" ++ toString x.foreignFundRegisteredUnderAct279Paragraph2Item1 ++
  ", purchasePlan=" ++ showPurchasePlanFacts x.purchasePlan ++
  ", contributionPlan=" ++ showContributionPlanFacts x.contributionPlan ++
  ", ratio=" ++ showRatioExceptionFacts x.ratio ++
  ", supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1=" ++ toString x.supervisoryDirectorDisqualifiedUnderGovernanceActArticle5Paragraph1 ++
  ", companyCapitalRequirementMet=" ++ toString x.companyCapitalRequirementMet ++
  ", otherCapitalOrContributionRequirementMet=" ++ toString x.otherCapitalOrContributionRequirementMet ++ "}"

private def allRegistrationRequirementsFacts : List RegistrationRequirementsFacts :=
  allSuspensionFacts.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.flatMap (fun v3 =>
          allDecree209Facts.map (fun v4 =>
            ⟨v0, v1, v2, v3, v4⟩)))))

private def showRegistrationRequirementsFacts (x : RegistrationRequirementsFacts) : String :=
  "{suspension=" ++ showSuspensionFacts x.suspension ++
  ", fundLawfullySetUpOrEstablishedUnderAct=" ++ toString x.fundLawfullySetUpOrEstablishedUnderAct ++
  ", fundRulesViolateLawOrRegulations=" ++ toString x.fundRulesViolateLawOrRegulations ++
  ", fundRulesClearlyHarmInvestorInterests=" ++ toString x.fundRulesClearlyHarmInvestorInterests ++
  ", decree=" ++ showDecree209Facts x.decree ++ "}"

private def allReviewPeriodFacts : List ReviewPeriodFacts :=
  allBool.flatMap (fun v0 =>
    allBool.map (fun v1 =>
      ⟨v0, v1⟩))

private def showReviewPeriodFacts (x : ReviewPeriodFacts) : String :=
  "{waitingForNecessaryDataFromOtherInstitutionsEtcToCheckRegistrationRequirements=" ++ toString x.waitingForNecessaryDataFromOtherInstitutionsEtcToCheckRegistrationRequirements ++
  ", periodForCorrectionOfApplicationDefectsRequestedUnder182Paragraph4=" ++ toString x.periodForCorrectionOfApplicationDefectsRequestedUnder182Paragraph4 ++ "}"

private def allDecisionNoticeFacts : List DecisionNoticeFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.flatMap (fun v3 =>
          allBool.flatMap (fun v4 =>
            allBool.flatMap (fun v5 =>
              allBool.map (fun v6 =>
                ⟨v0, v1, v2, v3, v4, v5, v6⟩)))))))

private def showDecisionNoticeFacts (x : DecisionNoticeFacts) : String :=
  "{isFsc=" ++ toString x.isFsc ++
  ", receivedRegistrationApplication=" ++ toString x.receivedRegistrationApplication ++
  ", reviewedRegistrationApplicationContents=" ++ toString x.reviewedRegistrationApplicationContents ++
  ", decidedWhetherToRegister=" ++ toString x.decidedWhetherToRegister ++
  ", withinTwentyCountedReviewDaysExcludingRule19Periods=" ++ toString x.withinTwentyCountedReviewDaysExcludingRule19Periods ++
  ", notifiedApplicantInWritingOfResultAndReasons=" ++ toString x.notifiedApplicantInWritingOfResultAndReasons ++
  ", withoutDelay=" ++ toString x.withoutDelay ++ "}"

private def allRefusalFacts : List RefusalFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.flatMap (fun v3 =>
          allBool.map (fun v4 =>
            ⟨v0, v1, v2, v3, v4⟩)))))

private def showRefusalFacts (x : RefusalFacts) : String :=
  "{isFsc=" ++ toString x.isFsc ++
  ", decidingWhetherToRegister=" ++ toString x.decidingWhetherToRegister ++
  ", registrationApplicationFalselyPrepared=" ++ toString x.registrationApplicationFalselyPrepared ++
  ", correctionRequestedUnderParagraph4=" ++ toString x.correctionRequestedUnderParagraph4 ++
  ", correctionRequestPerformed=" ++ toString x.correctionRequestPerformed ++ "}"

private def allPublicityFacts : List PublicityFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.map (fun v3 =>
          ⟨v0, v1, v2, v3⟩))))

private def showPublicityFacts (x : PublicityFacts) : String :=
  "{isFsc=" ++ toString x.isFsc ++
  ", decidedRegistrationUnderParagraph4=" ++ toString x.decidedRegistrationUnderParagraph4 ++
  ", enteredNecessaryItemsInFundRegister=" ++ toString x.enteredNecessaryItemsInFundRegister ++
  ", announcedRegistrationContentsOnWebsiteEtc=" ++ toString x.announcedRegistrationContentsOnWebsiteEtc ++ "}"

private def allChangeExceptionFacts : List ChangeExceptionFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.map (fun v2 =>
        ⟨v0, v1, v2⟩)))

private def showChangeExceptionFacts (x : ChangeExceptionFacts) : String :=
  "{changedRegisteredMattersPursuantToActAndDecreeAmendments=" ++ toString x.changedRegisteredMattersPursuantToActAndDecreeAmendments ++
  ", changedRegisteredMattersPursuantToFscOrder=" ++ toString x.changedRegisteredMattersPursuantToFscOrder ++
  ", changedRegisteredMattersMinorAsDesignatedByFscNotice=" ++ toString x.changedRegisteredMattersMinorAsDesignatedByFscNotice ++ "}"

private def allChangeRegistrationFacts : List ChangeRegistrationFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allChangeExceptionFacts.map (fun v2 =>
        ⟨v0, v1, v2⟩)))

private def showChangeRegistrationFacts (x : ChangeRegistrationFacts) : String :=
  "{registeredMattersUnderParagraph1Changed=" ++ toString x.registeredMattersUnderParagraph1Changed ++
  ", noRiskOfHarmingInvestorProtection=" ++ toString x.noRiskOfHarmingInvestorProtection ++
  ", exceptionFacts=" ++ showChangeExceptionFacts x.exceptionFacts ++ "}"

private def allApplicationEntries : List ApplicationEntries :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.flatMap (fun v3 =>
          allBool.flatMap (fun v4 =>
            allBool.flatMap (fun v5 =>
              allBool.flatMap (fun v6 =>
                allBool.flatMap (fun v7 =>
                  allBool.flatMap (fun v8 =>
                    allBool.flatMap (fun v9 =>
                      allBool.flatMap (fun v10 =>
                        allBool.flatMap (fun v11 =>
                          allBool.flatMap (fun v12 =>
                            allBool.flatMap (fun v13 =>
                              allBool.flatMap (fun v14 =>
                                allBool.flatMap (fun v15 =>
                                  allBool.flatMap (fun v16 =>
                                    allBool.flatMap (fun v17 =>
                                      allBool.map (fun v18 =>
                                        ⟨v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, v16, v17, v18⟩)))))))))))))))))))

private def showApplicationEntries (x : ApplicationEntries) : String :=
  "{fundNameEnteredInRegistrationApplication=" ++ toString x.fundNameEnteredInRegistrationApplication ++
  ", investmentPurposeAndPolicyAndStrategyEnteredInRegistrationApplication=" ++ toString x.investmentPurposeAndPolicyAndStrategyEnteredInRegistrationApplication ++
  ", rightsAndInvestmentRiskFactorsEnteredInRegistrationApplication=" ++ toString x.rightsAndInvestmentRiskFactorsEnteredInRegistrationApplication ++
  ", managementCompensationAndSalesFeesAndSalesCompensationAndOtherCostsEnteredInRegistrationApplication=" ++ toString x.managementCompensationAndSalesFeesAndSalesCompensationAndOtherCostsEnteredInRegistrationApplication ++
  ", contributionDetailsEnteredInRegistrationApplication=" ++ toString x.contributionDetailsEnteredInRegistrationApplication ++
  ", financialDetailsEnteredInRegistrationApplication=" ++ toString x.financialDetailsEnteredInRegistrationApplication ++
  ", collectiveInvestmentManagerDetailsEnteredInRegistrationApplication=" ++ toString x.collectiveInvestmentManagerDetailsEnteredInRegistrationApplication ++
  ", promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication=" ++ toString x.promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication ++
  ", investmentManagementPersonnelDetailsEnteredInRegistrationApplication=" ++ toString x.investmentManagementPersonnelDetailsEnteredInRegistrationApplication ++
  ", fundAssetManagementDetailsEnteredInRegistrationApplication=" ++ toString x.fundAssetManagementDetailsEnteredInRegistrationApplication ++
  ", fundSecuritiesSaleAndRedemptionDetailsEnteredInRegistrationApplication=" ++ toString x.fundSecuritiesSaleAndRedemptionDetailsEnteredInRegistrationApplication ++
  ", fundAssetValuationAndDisclosureEtcEnteredInRegistrationApplication=" ++ toString x.fundAssetValuationAndDisclosureEtcEnteredInRegistrationApplication ++
  ", profitLossDistributionAndTaxationEnteredInRegistrationApplication=" ++ toString x.profitLossDistributionAndTaxationEnteredInRegistrationApplication ++
  ", trusteeDetailsEnteredInRegistrationApplication=" ++ toString x.trusteeDetailsEnteredInRegistrationApplication ++
  ", hasGeneralAdministrator=" ++ toString x.hasGeneralAdministrator ++
  ", generalAdministratorDetailsEnteredInRegistrationApplication=" ++ toString x.generalAdministratorDetailsEnteredInRegistrationApplication ++
  ", hasArticle42Delegation=" ++ toString x.hasArticle42Delegation ++
  ", article42DelegationDetailsEnteredInRegistrationApplication=" ++ toString x.article42DelegationDetailsEnteredInRegistrationApplication ++
  ", additionalItemsDesignatedByFscNoticeEntered=" ++ toString x.additionalItemsDesignatedByFscNoticeEntered ++ "}"

private def allAttachmentFacts : List AttachmentFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.flatMap (fun v3 =>
          allBool.flatMap (fun v4 =>
            allBool.flatMap (fun v5 =>
              allBool.flatMap (fun v6 =>
                allBool.flatMap (fun v7 =>
                  allBool.flatMap (fun v8 =>
                    allBool.flatMap (fun v9 =>
                      allBool.flatMap (fun v10 =>
                        allBool.flatMap (fun v11 =>
                          allBool.flatMap (fun v12 =>
                            allBool.map (fun v13 =>
                              ⟨v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13⟩))))))))))))))

private def showAttachmentFacts (x : AttachmentFacts) : String :=
  "{fundRulesIncludingAnnexesAttachedToRegistrationApplication=" ++ toString x.fundRulesIncludingAnnexesAttachedToRegistrationApplication ++
  ", formationCanBeVerifiedByCorporateRegistryCertificate=" ++ toString x.formationCanBeVerifiedByCorporateRegistryCertificate ++
  ", documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication=" ++ toString x.documentEquivalentToCorporateRegistryCertificateProvingCorporateFormationAttachedToRegistrationApplication ++
  ", proofOfContributionPaymentAttachedToRegistrationApplication=" ++ toString x.proofOfContributionPaymentAttachedToRegistrationApplication ++
  ", managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication=" ++ toString x.managerDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ++
  ", trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication=" ++ toString x.trusteeDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ++
  ", sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear=" ++ toString x.sameTrusteeContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear ++
  ", hasGeneralAdministratorDelegationContract=" ++ toString x.hasGeneralAdministratorDelegationContract ++
  ", generalAdministratorDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication=" ++ toString x.generalAdministratorDelegationContractCopyIncludingAnnexesAttachedToRegistrationApplication ++
  ", sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear=" ++ toString x.sameAdministratorContractCopyIncludingAnnexesAlreadyAttachedAndSubmittedInFiscalYear ++
  ", hasArticle42DelegateContract=" ++ toString x.hasArticle42DelegateContract ++
  ", article42DelegateContractCopyIncludingAnnexesAttached=" ++ toString x.article42DelegateContractCopyIncludingAnnexesAttached ++
  ", applicablePlanDocumentUnder209AttachedToRegistrationApplication=" ++ toString x.applicablePlanDocumentUnder209AttachedToRegistrationApplication ++
  ", additionalDocumentsDesignatedByFscNoticeAttached=" ++ toString x.additionalDocumentsDesignatedByFscNoticeAttached ++ "}"

private def allChangeApplicationDocuments : List ChangeApplicationDocuments :=
  allBool.flatMap (fun v0 =>
    allBool.map (fun v1 =>
      ⟨v0, v1⟩))

private def showChangeApplicationDocuments (x : ChangeApplicationDocuments) : String :=
  "{changeReasonsAndDetailsEnteredInChangeRegistrationApplicationByFscNoticeMethod=" ++ toString x.changeReasonsAndDetailsEnteredInChangeRegistrationApplicationByFscNoticeMethod ++
  ", documentsProvingChangeDetailsAttached=" ++ toString x.documentsProvingChangeDetailsAttached ++ "}"

private def allReviewProcedureFacts : List ReviewProcedureFacts :=
  allBool.flatMap (fun v0 =>
    allBool.flatMap (fun v1 =>
      allBool.flatMap (fun v2 =>
        allBool.map (fun v3 =>
          ⟨v0, v1, v2, v3⟩))))

private def showReviewProcedureFacts (x : ReviewProcedureFacts) : String :=
  "{isFsc=" ++ toString x.isFsc ++
  ", registrationOrChangeRegistrationApplication=" ++ toString x.registrationOrChangeRegistrationApplication ++
  ", registrationOrChangeRegistrationApplicationContentsFactsVerified=" ++ toString x.registrationOrChangeRegistrationApplicationContentsFactsVerified ++
  ", registrationOrChangeRegistrationRequirementsReviewed=" ++ toString x.registrationOrChangeRegistrationRequirementsReviewed ++ "}"

-- A set bit flips its Boolean coordinate from the all-true baseline.
-- Include both baselines and every one- and two-coordinate flip from each.
private def sampledMasks (n : Nat) : List Nat :=
  let top := 2 ^ n - 1
  let singles := (List.range n).map (fun i => 2 ^ i)
  let pairs := (List.range n).flatMap (fun i =>
    ((List.range n).filter (fun j => i < j)).map (fun j => 2 ^ i + 2 ^ j))
  let flips := [0] ++ singles ++ pairs
  (flips ++ flips.map (fun m => top - m)).eraseDups
private def boolAt (mask i : Nat) : Bool := !(mask.testBit i)

private structure Stats where
  inputs : Nat := 0
  diff : Nat := 0
  samples : List String := []

private def addCase (s : Stats) (a b : Bool) (describe : Unit → String) : Stats :=
  if a == b then { s with inputs := s.inputs + 1 }
  else
    { inputs := s.inputs + 1
      diff := s.diff + 1
      samples := if s.diff < 5 then s.samples ++ [s!"A={a} B={b} input={describe ()}"] else s.samples }

private def printCase (name : String) (exhaustive : Bool) (s : Stats) : IO Unit := do
  IO.println s!"CMP {name} inputs={s.inputs} diff={s.diff} exhaustive={exhaustive}"
  for sample in s.samples do
    IO.println s!"DIFF {name} {sample}"

private def result1 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    let aResult := KR.Act_010513.Art_182.registrationActor r
    let bResult := KR.Act_010513.Art_182.Alt.registrationActor r
    s := addCase s aResult bResult (fun _ =>
      "r=" ++ showRegistrant r)
  return s
#eval printCase "registrationActor" true result1

private def result2 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for fundSetUpOrEstablished in allBool do
      let aResult := KR.Act_010513.Art_182.registrationRequired r fundSetUpOrEstablished
      let bResult := KR.Act_010513.Art_182.Alt.registrationRequired r fundSetUpOrEstablished
      s := addCase s aResult bResult (fun _ =>
        "r=" ++ showRegistrant r ++
        ", fundSetUpOrEstablished=" ++ toString fundSetUpOrEstablished)
  return s
#eval printCase "registrationRequired" true result2

private def result3 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for intendsToRegisterFund in allBool do
      let aResult := KR.Act_010513.Art_182.registrationApplicationRequired r intendsToRegisterFund
      let bResult := KR.Act_010513.Art_182.Alt.registrationApplicationRequired r intendsToRegisterFund
      s := addCase s aResult bResult (fun _ =>
        "r=" ++ showRegistrant r ++
        ", intendsToRegisterFund=" ++ toString intendsToRegisterFund)
  return s
#eval printCase "registrationApplicationRequired" true result3

private def result4 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for intendsToRegisterFund in allBool do
      for submittedApplicationToFsc in allBool do
        let aResult := KR.Act_010513.Art_182.registrationApplicationSubmissionMet r intendsToRegisterFund submittedApplicationToFsc
        let bResult := KR.Act_010513.Art_182.Alt.registrationApplicationSubmissionMet r intendsToRegisterFund submittedApplicationToFsc
        s := addCase s aResult bResult (fun _ =>
          "r=" ++ showRegistrant r ++
          ", intendsToRegisterFund=" ++ toString intendsToRegisterFund ++
          ", submittedApplicationToFsc=" ++ toString submittedApplicationToFsc)
  return s
#eval printCase "registrationApplicationSubmissionMet" true result4

private def result5 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for submittedRegistrationApplicationWithSecuritiesRegistrationStatement in allBool do
      for securitiesRegistrationStatementEffective in allBool do
        let aResult := KR.Act_010513.Art_182.deemedRegistration r submittedRegistrationApplicationWithSecuritiesRegistrationStatement securitiesRegistrationStatementEffective
        let bResult := KR.Act_010513.Art_182.Alt.deemedRegistration r submittedRegistrationApplicationWithSecuritiesRegistrationStatement securitiesRegistrationStatementEffective
        s := addCase s aResult bResult (fun _ =>
          "r=" ++ showRegistrant r ++
          ", submittedRegistrationApplicationWithSecuritiesRegistrationStatement=" ++ toString submittedRegistrationApplicationWithSecuritiesRegistrationStatement ++
          ", securitiesRegistrationStatementEffective=" ++ toString securitiesRegistrationStatementEffective)
  return s
#eval printCase "deemedRegistration" true result5

private def result6 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for fundSetUpOrEstablished in allBool do
      for registeredWithFsc in allBool do
        for submittedApplicationWithSecuritiesStatement in allBool do
          for securitiesStatementEffective in allBool do
            let aResult := KR.Act_010513.Art_182.registrationDutyMet r fundSetUpOrEstablished registeredWithFsc submittedApplicationWithSecuritiesStatement securitiesStatementEffective
            let bResult := KR.Act_010513.Art_182.Alt.registrationDutyMet r fundSetUpOrEstablished registeredWithFsc submittedApplicationWithSecuritiesStatement securitiesStatementEffective
            s := addCase s aResult bResult (fun _ =>
              "r=" ++ showRegistrant r ++
              ", fundSetUpOrEstablished=" ++ toString fundSetUpOrEstablished ++
              ", registeredWithFsc=" ++ toString registeredWithFsc ++
              ", submittedApplicationWithSecuritiesStatement=" ++ toString submittedApplicationWithSecuritiesStatement ++
              ", securitiesStatementEffective=" ++ toString securitiesStatementEffective)
  return s
#eval printCase "registrationDutyMet" true result6

private def result7 : Stats := Id.run do
  let mut s : Stats := {}
  for form in allFundForm do
    for f in allSuspensionFacts do
      let aResult := KR.Act_010513.Art_182.noRelevantBusinessSuspension form f
      let bResult := KR.Act_010513.Art_182.Alt.noRelevantBusinessSuspension form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showSuspensionFacts f)
  return s
#eval printCase "noRelevantBusinessSuspension" true result7

-- nodes: KR:decree:010817:20261209#209-0-1-2
private def numbers8 : List Nat := [0, 1, 2, 4, 5, 6, 49, 50, 51, 99, 100, 101, 4999999999, 5000000000, 5000000001]

private def result8 : Stats := Id.run do
  let mut s : Stats := {}
  for completedYearsSinceSetupOrEstablishment in numbers8 do
    let aResult := KR.Act_010513.Art_182.oneYearHasPassed completedYearsSinceSetupOrEstablishment
    let bResult := KR.Act_010513.Art_182.Alt.oneYearHasPassed completedYearsSinceSetupOrEstablishment
    s := addCase s aResult bResult (fun _ =>
      "completedYearsSinceSetupOrEstablishment=" ++ toString completedYearsSinceSetupOrEstablishment)
  return s
#eval printCase "oneYearHasPassed" false result8

-- nodes: KR:decree:010817:20261209#209-0-1-2
private def numbers9 : List Nat := [0, 1, 2, 4, 5, 6, 49, 50, 51, 99, 100, 101, 4999999999, 5000000000, 5000000001]

private def result9 : Stats := Id.run do
  let mut s : Stats := {}
  for principalWon in numbers9 do
    let aResult := KR.Act_010513.Art_182.principalBelowFiftyEok principalWon
    let bResult := KR.Act_010513.Art_182.Alt.principalBelowFiftyEok principalWon
    s := addCase s aResult bResult (fun _ =>
      "principalWon=" ++ toString principalWon)
  return s
#eval printCase "principalBelowFiftyEok" false result9

private def result10 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allOtherFundRatioFacts do
    let aResult := KR.Act_010513.Art_182.ratioDenominatorMember f
    let bResult := KR.Act_010513.Art_182.Alt.ratioDenominatorMember f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showOtherFundRatioFacts f)
  return s
#eval printCase "ratioDenominatorMember" true result10

private def result11 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allOtherFundRatioFacts do
    let aResult := KR.Act_010513.Art_182.ratioNumeratorMember f
    let bResult := KR.Act_010513.Art_182.Alt.ratioNumeratorMember f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showOtherFundRatioFacts f)
  return s
#eval printCase "ratioNumeratorMember" true result11

-- nodes: KR:decree:010817:20261209#209-0-1-2
private def numbers12 : List Nat := [0, 1, 2, 4, 5, 6, 19, 20, 21, 49, 50, 51, 99, 100, 101, 4999999999, 5000000000, 5000000001]

private def result12 : Stats := Id.run do
  let mut s : Stats := {}
  for numerator in numbers12 do
    for denominator in numbers12 do
      let aResult := KR.Act_010513.Art_182.fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred numerator denominator
      let bResult := KR.Act_010513.Art_182.Alt.fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred numerator denominator
      s := addCase s aResult bResult (fun _ =>
        "numerator=" ++ toString numerator ++
        ", denominator=" ++ toString denominator)
  return s
#eval printCase "fscDesignatedPrincipalBelowFiftyEokFundRatioAmongSameManagerOtherNonPrivateFundsOpenToAdditionalInvestmentDuringExistenceAfterOneYearSinceSetupOrEstablishmentAtMostFivePerHundred" false result12

private def result13 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allPurchasePlanFacts do
    let aResult := KR.Act_010513.Art_182.purchasePlanRequirementMet f
    let bResult := KR.Act_010513.Art_182.Alt.purchasePlanRequirementMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showPurchasePlanFacts f)
  return s
#eval printCase "purchasePlanRequirementMet" true result13

private def result14 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allContributionPlanFacts do
    let aResult := KR.Act_010513.Art_182.contributionPlanRequirementMet f
    let bResult := KR.Act_010513.Art_182.Alt.contributionPlanRequirementMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showContributionPlanFacts f)
  return s
#eval printCase "contributionPlanRequirementMet" true result14

private def result15 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allRatioExceptionFacts do
    let aResult := KR.Act_010513.Art_182.ratioRequirementOrException f
    let bResult := KR.Act_010513.Art_182.Alt.ratioRequirementOrException f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showRatioExceptionFacts f)
  return s
#eval printCase "ratioRequirementOrException" true result15

private def result16 : Stats := Id.run do
  let mut s : Stats := {}
  for plan in allPurchasePlanFacts do
    for ratio in allRatioExceptionFacts do
      let aResult := KR.Act_010513.Art_182.trustRequirements209 plan ratio
      let bResult := KR.Act_010513.Art_182.Alt.trustRequirements209 plan ratio
      s := addCase s aResult bResult (fun _ =>
        "plan=" ++ showPurchasePlanFacts plan ++
        ", ratio=" ++ showRatioExceptionFacts ratio)
  return s
#eval printCase "trustRequirements209" true result16

-- nodes: KR:decree:010817:20261209#209-0-1_2-2
private def numbers17 : List Nat := [0, 1, 2, 99999999, 100000000, 100000001]

private def result17 : Stats := Id.run do
  let mut s : Stats := {}
  for capitalAtApplicationWon in numbers17 do
    for fscNoticeAmountWon in numbers17 do
      let aResult := KR.Act_010513.Art_182.companyCapitalRequirement capitalAtApplicationWon fscNoticeAmountWon
      let bResult := KR.Act_010513.Art_182.Alt.companyCapitalRequirement capitalAtApplicationWon fscNoticeAmountWon
      s := addCase s aResult bResult (fun _ =>
        "capitalAtApplicationWon=" ++ toString capitalAtApplicationWon ++
        ", fscNoticeAmountWon=" ++ toString fscNoticeAmountWon)
  return s
#eval printCase "companyCapitalRequirement" false result17

-- nodes: KR:decree:010817:20261209#209-0-2-1
private def numbers18 : List Nat := [0, 1, 2, 99999999, 100000000, 100000001]

private def result18 : Stats := Id.run do
  let mut s : Stats := {}
  for capitalOrContributionAtApplicationWon in numbers18 do
    for fscNoticeAmountWon in numbers18 do
      let aResult := KR.Act_010513.Art_182.otherCapitalOrContributionRequirement capitalOrContributionAtApplicationWon fscNoticeAmountWon
      let bResult := KR.Act_010513.Art_182.Alt.otherCapitalOrContributionRequirement capitalOrContributionAtApplicationWon fscNoticeAmountWon
      s := addCase s aResult bResult (fun _ =>
        "capitalOrContributionAtApplicationWon=" ++ toString capitalOrContributionAtApplicationWon ++
        ", fscNoticeAmountWon=" ++ toString fscNoticeAmountWon)
  return s
#eval printCase "otherCapitalOrContributionRequirement" false result18

private def result19 : Stats := Id.run do
  let mut s : Stats := {}
  for plan in allContributionPlanFacts do
    for ratio in allRatioExceptionFacts do
      let aResult := KR.Act_010513.Art_182.contributionAndRatioRequirements plan ratio
      let bResult := KR.Act_010513.Art_182.Alt.contributionAndRatioRequirements plan ratio
      s := addCase s aResult bResult (fun _ =>
        "plan=" ++ showContributionPlanFacts plan ++
        ", ratio=" ++ showRatioExceptionFacts ratio)
  return s
#eval printCase "contributionAndRatioRequirements" true result19

private def result20 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allDecree209Facts do
    let aResult := KR.Act_010513.Art_182.companyRequirements209 f
    let bResult := KR.Act_010513.Art_182.Alt.companyRequirements209 f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showDecree209Facts f)
  return s
#eval printCase "companyRequirements209" true result20

private def result21 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allDecree209Facts do
    let aResult := KR.Act_010513.Art_182.otherFormRequirements209 f
    let bResult := KR.Act_010513.Art_182.Alt.otherFormRequirements209 f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showDecree209Facts f)
  return s
#eval printCase "otherFormRequirements209" true result21

private def result22 : Stats := Id.run do
  let mut s : Stats := {}
  for form in allFundForm do
    for f in allDecree209Facts do
      let aResult := KR.Act_010513.Art_182.decree209Requirements form f
      let bResult := KR.Act_010513.Art_182.Alt.decree209Requirements form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showDecree209Facts f)
  return s
#eval printCase "decree209Requirements" true result22

private def result23 : Stats := Id.run do
  let mut s : Stats := {}
  for fundRulesViolateLawOrRegulations in allBool do
    for fundRulesClearlyHarmInvestorInterests in allBool do
      let aResult := KR.Act_010513.Art_182.fundRulesRequirementMet fundRulesViolateLawOrRegulations fundRulesClearlyHarmInvestorInterests
      let bResult := KR.Act_010513.Art_182.Alt.fundRulesRequirementMet fundRulesViolateLawOrRegulations fundRulesClearlyHarmInvestorInterests
      s := addCase s aResult bResult (fun _ =>
        "fundRulesViolateLawOrRegulations=" ++ toString fundRulesViolateLawOrRegulations ++
        ", fundRulesClearlyHarmInvestorInterests=" ++ toString fundRulesClearlyHarmInvestorInterests)
  return s
#eval printCase "fundRulesRequirementMet" true result23

private def result24 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 18 do
      let form : FundForm := enum0
      let f : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let aResult := KR.Act_010513.Art_182.registrationRequirements form f
      let bResult := KR.Act_010513.Art_182.Alt.registrationRequirements form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showRegistrationRequirementsFacts f)
  return s
#eval printCase "registrationRequirements" false result24

private def result25 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allReviewPeriodFacts do
    let aResult := KR.Act_010513.Art_182.rule19ExcludedPeriod f
    let bResult := KR.Act_010513.Art_182.Alt.rule19ExcludedPeriod f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showReviewPeriodFacts f)
  return s
#eval printCase "rule19ExcludedPeriod" true result25

private def result26 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allReviewPeriodFacts do
    let aResult := KR.Act_010513.Art_182.excludedFromReviewPeriod f
    let bResult := KR.Act_010513.Art_182.Alt.excludedFromReviewPeriod f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showReviewPeriodFacts f)
  return s
#eval printCase "excludedFromReviewPeriod" true result26

-- nodes: KR:act:010513:20261209#182-4
private def numbers27 : List Nat := [0, 1, 2, 3, 4, 19, 20, 21, 28, 29, 30, 2007, 2008, 2009]

private def result27 : Stats := Id.run do
  let mut s : Stats := {}
  for countedReviewDays in numbers27 do
    let aResult := KR.Act_010513.Art_182.reviewPeriodWithinTwentyDays countedReviewDays
    let bResult := KR.Act_010513.Art_182.Alt.reviewPeriodWithinTwentyDays countedReviewDays
    s := addCase s aResult bResult (fun _ =>
      "countedReviewDays=" ++ toString countedReviewDays)
  return s
#eval printCase "reviewPeriodWithinTwentyDays" false result27

private def result28 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allDecisionNoticeFacts do
    let aResult := KR.Act_010513.Art_182.reviewDecisionNoticeDutyMet f
    let bResult := KR.Act_010513.Art_182.Alt.reviewDecisionNoticeDutyMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showDecisionNoticeFacts f)
  return s
#eval printCase "reviewDecisionNoticeDutyMet" true result28

private def result29 : Stats := Id.run do
  let mut s : Stats := {}
  for isFsc in allBool do
    for receivedRegistrationApplication in allBool do
      for applicationHasDefects in allBool do
        let aResult := KR.Act_010513.Art_182.correctionMayBeRequested isFsc receivedRegistrationApplication applicationHasDefects
        let bResult := KR.Act_010513.Art_182.Alt.correctionMayBeRequested isFsc receivedRegistrationApplication applicationHasDefects
        s := addCase s aResult bResult (fun _ =>
          "isFsc=" ++ toString isFsc ++
          ", receivedRegistrationApplication=" ++ toString receivedRegistrationApplication ++
          ", applicationHasDefects=" ++ toString applicationHasDefects)
  return s
#eval printCase "correctionMayBeRequested" true result29

private def result30 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 23 do
      let form : FundForm := enum0
      let requirements : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let f : RefusalFacts := ⟨(boolAt mask 18), (boolAt mask 19), (boolAt mask 20), (boolAt mask 21), (boolAt mask 22)⟩
      let aResult := KR.Act_010513.Art_182.registrationRefusalGroundExists form requirements f
      let bResult := KR.Act_010513.Art_182.Alt.registrationRefusalGroundExists form requirements f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", requirements=" ++ showRegistrationRequirementsFacts requirements ++
        ", f=" ++ showRefusalFacts f)
  return s
#eval printCase "registrationRefusalGroundExists" false result30

private def result31 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 23 do
      let form : FundForm := enum0
      let requirements : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let f : RefusalFacts := ⟨(boolAt mask 18), (boolAt mask 19), (boolAt mask 20), (boolAt mask 21), (boolAt mask 22)⟩
      let aResult := KR.Act_010513.Art_182.registrationRefusalProhibited form requirements f
      let bResult := KR.Act_010513.Art_182.Alt.registrationRefusalProhibited form requirements f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", requirements=" ++ showRegistrationRequirementsFacts requirements ++
        ", f=" ++ showRefusalFacts f)
  return s
#eval printCase "registrationRefusalProhibited" false result31

private def result32 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 24 do
      let form : FundForm := enum0
      let requirements : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let f : RefusalFacts := ⟨(boolAt mask 18), (boolAt mask 19), (boolAt mask 20), (boolAt mask 21), (boolAt mask 22)⟩
      let refusedRegistration : Bool := (boolAt mask 23)
      let aResult := KR.Act_010513.Art_182.refusalConstraintMet form requirements f refusedRegistration
      let bResult := KR.Act_010513.Art_182.Alt.refusalConstraintMet form requirements f refusedRegistration
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", requirements=" ++ showRegistrationRequirementsFacts requirements ++
        ", f=" ++ showRefusalFacts f ++
        ", refusedRegistration=" ++ toString refusedRegistration)
  return s
#eval printCase "refusalConstraintMet" false result32

private def result33 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allPublicityFacts do
    let aResult := KR.Act_010513.Art_182.registrationPublicityDutyMet f
    let bResult := KR.Act_010513.Art_182.Alt.registrationPublicityDutyMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showPublicityFacts f)
  return s
#eval printCase "registrationPublicityDutyMet" true result33

private def result34 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allChangeExceptionFacts do
    let aResult := KR.Act_010513.Art_182.decree210Exception f
    let bResult := KR.Act_010513.Art_182.Alt.decree210Exception f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showChangeExceptionFacts f)
  return s
#eval printCase "decree210Exception" true result34

private def result35 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for f in allChangeRegistrationFacts do
      let aResult := KR.Act_010513.Art_182.changeRegistrationRequired r f
      let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationRequired r f
      s := addCase s aResult bResult (fun _ =>
        "r=" ++ showRegistrant r ++
        ", f=" ++ showChangeRegistrationFacts f)
  return s
#eval printCase "changeRegistrationRequired" true result35

-- nodes: KR:act:010513:20261209#182-8
private def numbers36 : List Nat := [0, 1, 2, 3, 6, 7, 8, 13, 14, 15, 28, 29, 30, 2007, 2008, 2009]

private def result36 : Stats := Id.run do
  let mut s : Stats := {}
  for statutorilyCountedElapsedDays in numbers36 do
    let aResult := KR.Act_010513.Art_182.changeWithinTwoWeeks statutorilyCountedElapsedDays
    let bResult := KR.Act_010513.Art_182.Alt.changeWithinTwoWeeks statutorilyCountedElapsedDays
    s := addCase s aResult bResult (fun _ =>
      "statutorilyCountedElapsedDays=" ++ toString statutorilyCountedElapsedDays)
  return s
#eval printCase "changeWithinTwoWeeks" false result36

private def result37 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for submittedCorrectionStatementUnder122Paragraph1 in allBool do
      let aResult := KR.Act_010513.Art_182.deemedChangeApplicationSubmitted r submittedCorrectionStatementUnder122Paragraph1
      let bResult := KR.Act_010513.Art_182.Alt.deemedChangeApplicationSubmitted r submittedCorrectionStatementUnder122Paragraph1
      s := addCase s aResult bResult (fun _ =>
        "r=" ++ showRegistrant r ++
        ", submittedCorrectionStatementUnder122Paragraph1=" ++ toString submittedCorrectionStatementUnder122Paragraph1)
  return s
#eval printCase "deemedChangeApplicationSubmitted" true result37

private def result38 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for submittedCorrectionStatementUnder122Paragraph1 in allBool do
      for correctionStatementEffective in allBool do
        let aResult := KR.Act_010513.Art_182.deemedChangeRegistered r submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffective
        let bResult := KR.Act_010513.Art_182.Alt.deemedChangeRegistered r submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffective
        s := addCase s aResult bResult (fun _ =>
          "r=" ++ showRegistrant r ++
          ", submittedCorrectionStatementUnder122Paragraph1=" ++ toString submittedCorrectionStatementUnder122Paragraph1 ++
          ", correctionStatementEffective=" ++ toString correctionStatementEffective)
  return s
#eval printCase "deemedChangeRegistered" true result38

private def result39 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for f in allChangeRegistrationFacts do
      for registeredChangeWithFscWithinTwoWeeks in allBool do
        for submittedCorrectionStatementUnder122Paragraph1 in allBool do
          for correctionStatementEffectiveWithinTwoWeeks in allBool do
            let aResult := KR.Act_010513.Art_182.changeRegistrationDutyMet r f registeredChangeWithFscWithinTwoWeeks submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks
            let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationDutyMet r f registeredChangeWithFscWithinTwoWeeks submittedCorrectionStatementUnder122Paragraph1 correctionStatementEffectiveWithinTwoWeeks
            s := addCase s aResult bResult (fun _ =>
              "r=" ++ showRegistrant r ++
              ", f=" ++ showChangeRegistrationFacts f ++
              ", registeredChangeWithFscWithinTwoWeeks=" ++ toString registeredChangeWithFscWithinTwoWeeks ++
              ", submittedCorrectionStatementUnder122Paragraph1=" ++ toString submittedCorrectionStatementUnder122Paragraph1 ++
              ", correctionStatementEffectiveWithinTwoWeeks=" ++ toString correctionStatementEffectiveWithinTwoWeeks)
  return s
#eval printCase "changeRegistrationDutyMet" true result39

private def result40 : Stats := Id.run do
  let mut s : Stats := {}
  for form in allFundForm do
    for contributionDetailsEnteredInRegistrationApplication in allBool do
      let aResult := KR.Act_010513.Art_182.contributionEntryMet form contributionDetailsEnteredInRegistrationApplication
      let bResult := KR.Act_010513.Art_182.Alt.contributionEntryMet form contributionDetailsEnteredInRegistrationApplication
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", contributionDetailsEnteredInRegistrationApplication=" ++ toString contributionDetailsEnteredInRegistrationApplication)
  return s
#eval printCase "contributionEntryMet" true result40

private def result41 : Stats := Id.run do
  let mut s : Stats := {}
  for form in allFundForm do
    for managerDetailsEntered in allBool do
      for promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication in allBool do
        let aResult := KR.Act_010513.Art_182.managerEntryMet form managerDetailsEntered promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication
        let bResult := KR.Act_010513.Art_182.Alt.managerEntryMet form managerDetailsEntered promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication
        s := addCase s aResult bResult (fun _ =>
          "form=" ++ reprStr form ++
          ", managerDetailsEntered=" ++ toString managerDetailsEntered ++
          ", promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication=" ++ toString promotersAndSupervisoryDirectorsDetailsEnteredInRegistrationApplication)
  return s
#eval printCase "managerEntryMet" true result41

private def result42 : Stats := Id.run do
  let mut s : Stats := {}
  for trusteeDetailsEnteredInRegistrationApplication in allBool do
    for hasGeneralAdministrator in allBool do
      for generalAdministratorDetailsEnteredInRegistrationApplication in allBool do
        let aResult := KR.Act_010513.Art_182.trusteeAndAdministratorEntryMet trusteeDetailsEnteredInRegistrationApplication hasGeneralAdministrator generalAdministratorDetailsEnteredInRegistrationApplication
        let bResult := KR.Act_010513.Art_182.Alt.trusteeAndAdministratorEntryMet trusteeDetailsEnteredInRegistrationApplication hasGeneralAdministrator generalAdministratorDetailsEnteredInRegistrationApplication
        s := addCase s aResult bResult (fun _ =>
          "trusteeDetailsEnteredInRegistrationApplication=" ++ toString trusteeDetailsEnteredInRegistrationApplication ++
          ", hasGeneralAdministrator=" ++ toString hasGeneralAdministrator ++
          ", generalAdministratorDetailsEnteredInRegistrationApplication=" ++ toString generalAdministratorDetailsEnteredInRegistrationApplication)
  return s
#eval printCase "trusteeAndAdministratorEntryMet" true result42

private def result43 : Stats := Id.run do
  let mut s : Stats := {}
  for hasArticle42Delegation in allBool do
    for article42DelegationDetailsEnteredInRegistrationApplication in allBool do
      let aResult := KR.Act_010513.Art_182.delegationEntryMet hasArticle42Delegation article42DelegationDetailsEnteredInRegistrationApplication
      let bResult := KR.Act_010513.Art_182.Alt.delegationEntryMet hasArticle42Delegation article42DelegationDetailsEnteredInRegistrationApplication
      s := addCase s aResult bResult (fun _ =>
        "hasArticle42Delegation=" ++ toString hasArticle42Delegation ++
        ", article42DelegationDetailsEnteredInRegistrationApplication=" ++ toString article42DelegationDetailsEnteredInRegistrationApplication)
  return s
#eval printCase "delegationEntryMet" true result43

private def result44 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 19 do
      let form : FundForm := enum0
      let f : ApplicationEntries := ⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13), (boolAt mask 14), (boolAt mask 15), (boolAt mask 16), (boolAt mask 17), (boolAt mask 18)⟩
      let aResult := KR.Act_010513.Art_182.applicationEntriesComplete form f
      let bResult := KR.Act_010513.Art_182.Alt.applicationEntriesComplete form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showApplicationEntries f)
  return s
#eval printCase "applicationEntriesComplete" false result44

private def result45 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 14 do
      let form : FundForm := enum0
      let f : AttachmentFacts := ⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13)⟩
      let aResult := KR.Act_010513.Art_182.formationProofAttachmentMet form f
      let bResult := KR.Act_010513.Art_182.Alt.formationProofAttachmentMet form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showAttachmentFacts f)
  return s
#eval printCase "formationProofAttachmentMet" false result45

private def result46 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 14 do
      let form : FundForm := enum0
      let f : AttachmentFacts := ⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13)⟩
      let aResult := KR.Act_010513.Art_182.contributionPaymentProofMet form f
      let bResult := KR.Act_010513.Art_182.Alt.contributionPaymentProofMet form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showAttachmentFacts f)
  return s
#eval printCase "contributionPaymentProofMet" false result46

private def result47 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 14 do
      let form : FundForm := enum0
      let f : AttachmentFacts := ⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13)⟩
      let aResult := KR.Act_010513.Art_182.managerContractAttachmentMet form f
      let bResult := KR.Act_010513.Art_182.Alt.managerContractAttachmentMet form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showAttachmentFacts f)
  return s
#eval printCase "managerContractAttachmentMet" false result47

private def result48 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allAttachmentFacts do
    let aResult := KR.Act_010513.Art_182.trusteeContractAttachmentMet f
    let bResult := KR.Act_010513.Art_182.Alt.trusteeContractAttachmentMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showAttachmentFacts f)
  return s
#eval printCase "trusteeContractAttachmentMet" true result48

private def result49 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allAttachmentFacts do
    let aResult := KR.Act_010513.Art_182.administratorContractAttachmentMet f
    let bResult := KR.Act_010513.Art_182.Alt.administratorContractAttachmentMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showAttachmentFacts f)
  return s
#eval printCase "administratorContractAttachmentMet" true result49

private def result50 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allAttachmentFacts do
    let aResult := KR.Act_010513.Art_182.delegateContractAttachmentMet f
    let bResult := KR.Act_010513.Art_182.Alt.delegateContractAttachmentMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showAttachmentFacts f)
  return s
#eval printCase "delegateContractAttachmentMet" true result50

private def result51 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 14 do
      let form : FundForm := enum0
      let f : AttachmentFacts := ⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13)⟩
      let aResult := KR.Act_010513.Art_182.delegationContractAttachmentsMet form f
      let bResult := KR.Act_010513.Art_182.Alt.delegationContractAttachmentsMet form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showAttachmentFacts f)
  return s
#eval printCase "delegationContractAttachmentsMet" false result51

private def result52 : Stats := Id.run do
  let mut s : Stats := {}
  for form in allFundForm do
    for foreignFundRegisteredUnderAct279Paragraph2Item1 in allBool do
      let aResult := KR.Act_010513.Art_182.planRequiredUnder209 form foreignFundRegisteredUnderAct279Paragraph2Item1
      let bResult := KR.Act_010513.Art_182.Alt.planRequiredUnder209 form foreignFundRegisteredUnderAct279Paragraph2Item1
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", foreignFundRegisteredUnderAct279Paragraph2Item1=" ++ toString foreignFundRegisteredUnderAct279Paragraph2Item1)
  return s
#eval printCase "planRequiredUnder209" true result52

private def result53 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 15 do
      let form : FundForm := enum0
      let foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool := (boolAt mask 0)
      let f : AttachmentFacts := ⟨(boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩
      let aResult := KR.Act_010513.Art_182.planAttachmentRequirementMet form foreignFundRegisteredUnderAct279Paragraph2Item1 f
      let bResult := KR.Act_010513.Art_182.Alt.planAttachmentRequirementMet form foreignFundRegisteredUnderAct279Paragraph2Item1 f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", foreignFundRegisteredUnderAct279Paragraph2Item1=" ++ toString foreignFundRegisteredUnderAct279Paragraph2Item1 ++
        ", f=" ++ showAttachmentFacts f)
  return s
#eval printCase "planAttachmentRequirementMet" false result53

private def result54 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 15 do
      let form : FundForm := enum0
      let foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool := (boolAt mask 0)
      let f : AttachmentFacts := ⟨(boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩
      let aResult := KR.Act_010513.Art_182.applicationAttachmentsComplete form foreignFundRegisteredUnderAct279Paragraph2Item1 f
      let bResult := KR.Act_010513.Art_182.Alt.applicationAttachmentsComplete form foreignFundRegisteredUnderAct279Paragraph2Item1 f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", foreignFundRegisteredUnderAct279Paragraph2Item1=" ++ toString foreignFundRegisteredUnderAct279Paragraph2Item1 ++
        ", f=" ++ showAttachmentFacts f)
  return s
#eval printCase "applicationAttachmentsComplete" false result54

private def result55 : Stats := Id.run do
  let mut s : Stats := {}
  for isFsc in allBool do
    for registrationApplicationUnderParagraph1 in allBool do
      for checkedCorporateRegistryCertificateViaAdministrativeInformationSharing in allBool do
        let aResult := KR.Act_010513.Art_182.registryCertificateCheckDutyMet isFsc registrationApplicationUnderParagraph1 checkedCorporateRegistryCertificateViaAdministrativeInformationSharing
        let bResult := KR.Act_010513.Art_182.Alt.registryCertificateCheckDutyMet isFsc registrationApplicationUnderParagraph1 checkedCorporateRegistryCertificateViaAdministrativeInformationSharing
        s := addCase s aResult bResult (fun _ =>
          "isFsc=" ++ toString isFsc ++
          ", registrationApplicationUnderParagraph1=" ++ toString registrationApplicationUnderParagraph1 ++
          ", checkedCorporateRegistryCertificateViaAdministrativeInformationSharing=" ++ toString checkedCorporateRegistryCertificateViaAdministrativeInformationSharing)
  return s
#eval printCase "registryCertificateCheckDutyMet" true result55

private def result56 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allChangeApplicationDocuments do
    let aResult := KR.Act_010513.Art_182.changeApplicationDocumentsComplete f
    let bResult := KR.Act_010513.Art_182.Alt.changeApplicationDocumentsComplete f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showChangeApplicationDocuments f)
  return s
#eval printCase "changeApplicationDocumentsComplete" true result56

private def result57 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allReviewProcedureFacts do
    let aResult := KR.Act_010513.Art_182.decree211ReviewDutyMet f
    let bResult := KR.Act_010513.Art_182.Alt.decree211ReviewDutyMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showReviewProcedureFacts f)
  return s
#eval printCase "decree211ReviewDutyMet" true result57

private def result58 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 18 do
      let form : FundForm := enum0
      let requirements : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let aResult := KR.Act_010513.Art_182.reviewedRequirementsResult form requirements
      let bResult := KR.Act_010513.Art_182.Alt.reviewedRequirementsResult form requirements
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", requirements=" ++ showRegistrationRequirementsFacts requirements)
  return s
#eval printCase "reviewedRequirementsResult" false result58

private def result59 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 34 do
      let form : FundForm := enum0
      let foreignFundRegisteredUnderAct279Paragraph2Item1 : Bool := (boolAt mask 0)
      let entries : ApplicationEntries := ⟨(boolAt mask 1), (boolAt mask 2), (boolAt mask 3), (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), (boolAt mask 7), (boolAt mask 8), (boolAt mask 9), (boolAt mask 10), (boolAt mask 11), (boolAt mask 12), (boolAt mask 13), (boolAt mask 14), (boolAt mask 15), (boolAt mask 16), (boolAt mask 17), (boolAt mask 18), (boolAt mask 19)⟩
      let attachments : AttachmentFacts := ⟨(boolAt mask 20), (boolAt mask 21), (boolAt mask 22), (boolAt mask 23), (boolAt mask 24), (boolAt mask 25), (boolAt mask 26), (boolAt mask 27), (boolAt mask 28), (boolAt mask 29), (boolAt mask 30), (boolAt mask 31), (boolAt mask 32), (boolAt mask 33)⟩
      let aResult := KR.Act_010513.Art_182.registrationApplicationFormComplete form foreignFundRegisteredUnderAct279Paragraph2Item1 entries attachments
      let bResult := KR.Act_010513.Art_182.Alt.registrationApplicationFormComplete form foreignFundRegisteredUnderAct279Paragraph2Item1 entries attachments
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", foreignFundRegisteredUnderAct279Paragraph2Item1=" ++ toString foreignFundRegisteredUnderAct279Paragraph2Item1 ++
        ", entries=" ++ showApplicationEntries entries ++
        ", attachments=" ++ showAttachmentFacts attachments)
  return s
#eval printCase "registrationApplicationFormComplete" false result59

private def result60 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allChangeApplicationDocuments do
    let aResult := KR.Act_010513.Art_182.changeRegistrationApplicationFormComplete f
    let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationApplicationFormComplete f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showChangeApplicationDocuments f)
  return s
#eval printCase "changeRegistrationApplicationFormComplete" true result60

private def result61 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allReviewProcedureFacts do
    let aResult := KR.Act_010513.Art_182.registrationReviewProcedureMet f
    let bResult := KR.Act_010513.Art_182.Alt.registrationReviewProcedureMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showReviewProcedureFacts f)
  return s
#eval printCase "registrationReviewProcedureMet" true result61

private def result62 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 18 do
      let form : FundForm := enum0
      let f : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let aResult := KR.Act_010513.Art_182.changeRegistrationRequirements form f
      let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationRequirements form f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", f=" ++ showRegistrationRequirementsFacts f)
  return s
#eval printCase "changeRegistrationRequirements" false result62

private def result63 : Stats := Id.run do
  let mut s : Stats := {}
  for r in allRegistrant do
    for intendsToRegisterChange in allBool do
      for submittedChangeApplicationToFsc in allBool do
        for submittedCorrectionStatementUnder122Paragraph1 in allBool do
          let aResult := KR.Act_010513.Art_182.changeRegistrationSubmissionDutyMet r intendsToRegisterChange submittedChangeApplicationToFsc submittedCorrectionStatementUnder122Paragraph1
          let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationSubmissionDutyMet r intendsToRegisterChange submittedChangeApplicationToFsc submittedCorrectionStatementUnder122Paragraph1
          s := addCase s aResult bResult (fun _ =>
            "r=" ++ showRegistrant r ++
            ", intendsToRegisterChange=" ++ toString intendsToRegisterChange ++
            ", submittedChangeApplicationToFsc=" ++ toString submittedChangeApplicationToFsc ++
            ", submittedCorrectionStatementUnder122Paragraph1=" ++ toString submittedCorrectionStatementUnder122Paragraph1)
  return s
#eval printCase "changeRegistrationSubmissionDutyMet" true result63

private def result64 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allDecisionNoticeFacts do
    let aResult := KR.Act_010513.Art_182.changeRegistrationReviewDecisionNoticeDutyMet f
    let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationReviewDecisionNoticeDutyMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showDecisionNoticeFacts f)
  return s
#eval printCase "changeRegistrationReviewDecisionNoticeDutyMet" true result64

private def result65 : Stats := Id.run do
  let mut s : Stats := {}
  for isFsc in allBool do
    for receivedChangeRegistrationApplication in allBool do
      for applicationHasDefects in allBool do
        let aResult := KR.Act_010513.Art_182.changeRegistrationCorrectionMayBeRequested isFsc receivedChangeRegistrationApplication applicationHasDefects
        let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationCorrectionMayBeRequested isFsc receivedChangeRegistrationApplication applicationHasDefects
        s := addCase s aResult bResult (fun _ =>
          "isFsc=" ++ toString isFsc ++
          ", receivedChangeRegistrationApplication=" ++ toString receivedChangeRegistrationApplication ++
          ", applicationHasDefects=" ++ toString applicationHasDefects)
  return s
#eval printCase "changeRegistrationCorrectionMayBeRequested" true result65

private def result66 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allReviewPeriodFacts do
    let aResult := KR.Act_010513.Art_182.changeRegistrationReviewPeriodExcluded f
    let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationReviewPeriodExcluded f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showReviewPeriodFacts f)
  return s
#eval printCase "changeRegistrationReviewPeriodExcluded" true result66

private def result67 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 23 do
      let form : FundForm := enum0
      let requirements : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let f : RefusalFacts := ⟨(boolAt mask 18), (boolAt mask 19), (boolAt mask 20), (boolAt mask 21), (boolAt mask 22)⟩
      let aResult := KR.Act_010513.Art_182.changeRegistrationRefusalProhibited form requirements f
      let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationRefusalProhibited form requirements f
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", requirements=" ++ showRegistrationRequirementsFacts requirements ++
        ", f=" ++ showRefusalFacts f)
  return s
#eval printCase "changeRegistrationRefusalProhibited" false result67

private def result68 : Stats := Id.run do
  let mut s : Stats := {}
  for enum0 in allFundForm do
    for mask in sampledMasks 24 do
      let form : FundForm := enum0
      let requirements : RegistrationRequirementsFacts := ⟨⟨(boolAt mask 0), (boolAt mask 1), (boolAt mask 2), (boolAt mask 3)⟩, (boolAt mask 4), (boolAt mask 5), (boolAt mask 6), ⟨(boolAt mask 7), ⟨(boolAt mask 8), (boolAt mask 9)⟩, ⟨(boolAt mask 10), (boolAt mask 11)⟩, ⟨(boolAt mask 12), (boolAt mask 13), (boolAt mask 14)⟩, (boolAt mask 15), (boolAt mask 16), (boolAt mask 17)⟩⟩
      let f : RefusalFacts := ⟨(boolAt mask 18), (boolAt mask 19), (boolAt mask 20), (boolAt mask 21), (boolAt mask 22)⟩
      let refusedChangeRegistration : Bool := (boolAt mask 23)
      let aResult := KR.Act_010513.Art_182.changeRegistrationRefusalConstraintMet form requirements f refusedChangeRegistration
      let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationRefusalConstraintMet form requirements f refusedChangeRegistration
      s := addCase s aResult bResult (fun _ =>
        "form=" ++ reprStr form ++
        ", requirements=" ++ showRegistrationRequirementsFacts requirements ++
        ", f=" ++ showRefusalFacts f ++
        ", refusedChangeRegistration=" ++ toString refusedChangeRegistration)
  return s
#eval printCase "changeRegistrationRefusalConstraintMet" false result68

private def result69 : Stats := Id.run do
  let mut s : Stats := {}
  for f in allPublicityFacts do
    let aResult := KR.Act_010513.Art_182.changeRegistrationPublicityDutyMet f
    let bResult := KR.Act_010513.Art_182.Alt.changeRegistrationPublicityDutyMet f
    s := addCase s aResult bResult (fun _ =>
      "f=" ++ showPublicityFacts f)
  return s
#eval printCase "changeRegistrationPublicityDutyMet" true result69

#eval IO.println s!"CMP_TOTAL functions=69 compared=69 skipped=0 with_diff={([result1, result2, result3, result4, result5, result6, result7, result8, result9, result10, result11, result12, result13, result14, result15, result16, result17, result18, result19, result20, result21, result22, result23, result24, result25, result26, result27, result28, result29, result30, result31, result32, result33, result34, result35, result36, result37, result38, result39, result40, result41, result42, result43, result44, result45, result46, result47, result48, result49, result50, result51, result52, result53, result54, result55, result56, result57, result58, result59, result60, result61, result62, result63, result64, result65, result66, result67, result68, result69].filter (fun s => s.diff > 0)).length}"

end KR.Act_010513.Art_182.Cmp
