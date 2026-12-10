import LawSlice.KR.Act_010513.Art_182_2
import LawSlice.KR.Act_010513.Alt.Art_182_2

namespace KR.Act_010513.Art_182_2.Cmp
open KR.Act_010513.Art_182_2

local instance : Monad List where
  pure x := [x]
  bind xs f := xs.flatMap f

private def allBool : List Bool := [true, false]

private def allAgreementFacts : List AgreementFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  pure ⟨v0, v1, v2⟩

private def renderAgreementFacts (x : AgreementFacts) : String :=
  "{" ++ String.intercalate ", " [
    "memorandumBetweenKoreanAndForeignGovernments=" ++ toString x.memorandumBetweenKoreanAndForeignGovernments,
    "establishesCommonCrossSaleStandardsForFundSecurities=" ++ toString x.establishesCommonCrossSaleStandardsForFundSecurities,
    "memorandumNotifiedByFsc=" ++ toString x.memorandumNotifiedByFsc
  ] ++ "}"

private def allRegistrationSubjectFacts : List RegistrationSubjectFacts := do
  let v0 ← allBool
  let v1 ← allBool
  pure ⟨v0, v1⟩

private def renderRegistrationSubjectFacts (x : RegistrationSubjectFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc=" ++ toString x.investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc,
    "intendsToSellFundSecuritiesInAgreementForeignCountry=" ++ toString x.intendsToSellFundSecuritiesInAgreementForeignCountry
  ] ++ "}"

private def allPersonnelFacts : List PersonnelFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  pure ⟨v0, v1, v2⟩

private def renderPersonnelFacts (x : PersonnelFacts) : String :=
  "{" ++ String.intercalate ", " [
    "representativeDirectorOrInsideDirectorOrEquivalentOfficerOfRelevantTrustOrSilentPartnershipFundManagerOrInvestmentCompanyEtcHasFinancialServicesExperience=" ++ toString x.representativeDirectorOrInsideDirectorOrEquivalentOfficerOfRelevantTrustOrSilentPartnershipFundManagerOrInvestmentCompanyEtcHasFinancialServicesExperience,
    "atLeastOneOfficerOrInvestmentManagementPersonnelWithFinancialServicesExperienceDesignatedWithCrossSaleFundInvestmentDecisionAuthorityOrSupervisoryResponsibility=" ++ toString x.atLeastOneOfficerOrInvestmentManagementPersonnelWithFinancialServicesExperienceDesignatedWithCrossSaleFundInvestmentDecisionAuthorityOrSupervisoryResponsibility,
    "meetsFscNotifiedOfficerAndManagementPersonnelNumberAndExperienceStandards=" ++ toString x.meetsFscNotifiedOfficerAndManagementPersonnelNumberAndExperienceStandards
  ] ++ "}"

private def allOperatorFacts : List OperatorFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  pure ⟨v0, v1, v2, v3, v4⟩

private def renderOperatorFacts (x : OperatorFacts) : String :=
  "{" ++ String.intercalate ", " [
    "isManagerOfTrustOrSilentPartnershipOrInvestmentCompanyEtcOperatingCrossSaleFund=" ++ toString x.isManagerOfTrustOrSilentPartnershipOrInvestmentCompanyEtcOperatingCrossSaleFund,
    "equityAtLeastMillionUsd=" ++ toString x.equityAtLeastMillionUsd,
    "equityMeetsFscNotifiedAmount=" ++ toString x.equityMeetsFscNotifiedAmount,
    "lastFiscalYearEndManagedAssetsAtLeastFiveHundredMillionUsdCalculatedByFscMethod=" ++ toString x.lastFiscalYearEndManagedAssetsAtLeastFiveHundredMillionUsdCalculatedByFscMethod,
    "meetsFscNotifiedOrganizationAndEstablishmentAndOperationStandards=" ++ toString x.meetsFscNotifiedOrganizationAndEstablishmentAndOperationStandards
  ] ++ "}"

private def allGoldCertificateFacts : List GoldCertificateFacts := do
  let v0 ← allBool
  let v1 ← allBool
  pure ⟨v0, v1⟩

private def renderGoldCertificateFacts (x : GoldCertificateFacts) : String :=
  "{" ++ String.intercalate ", " [
    "issuerIsCorporationConductingBankingInKoreaOrForeignCountry=" ++ toString x.issuerIsCorporationConductingBankingInKoreaOrForeignCountry,
    "documentsDutyToProvideSpecifiedGoldAtCertificateHolderDirection=" ++ toString x.documentsDutyToProvideSpecifiedGoldAtCertificateHolderDirection
  ] ++ "}"

private def allAssetOrMethodFacts : List AssetOrMethodFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allGoldCertificateFacts
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  let v7 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6, v7⟩

private def renderAssetOrMethodFacts (x : AssetOrMethodFacts) : String :=
  "{" ++ String.intercalate ", " [
    "currency=" ++ toString x.currency,
    "deposit=" ++ toString x.deposit,
    "security=" ++ toString x.security,
    "goldCertificate=" ++ renderGoldCertificateFacts x.goldCertificate,
    "shortTermFinancialProductNotifiedByFsc=" ++ toString x.shortTermFinancialProductNotifiedByFsc,
    "otherFinancialProductNotifiedByFscConsideringAgreement=" ++ toString x.otherFinancialProductNotifiedByFscConsideringAgreement,
    "derivativeTrading=" ++ toString x.derivativeTrading,
    "securitiesLending=" ++ toString x.securitiesLending
  ] ++ "}"

private def allFundRequirementsFacts : List FundRequirementsFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  pure ⟨v0, v1, v2⟩

private def renderFundRequirementsFacts (x : FundRequirementsFacts) : String :=
  "{" ++ String.intercalate ", " [
    "allFundPropertyManagedUsingPermittedAssetsOrMethods=" ++ toString x.allFundPropertyManagedUsingPermittedAssetsOrMethods,
    "custodianAndAdministratorOfCrossSaleFundPropertyMeetsFscNotifiedEligibility=" ++ toString x.custodianAndAdministratorOfCrossSaleFundPropertyMeetsFscNotifiedEligibility,
    "meetsOtherFscNotifiedInvestorProtectionRequirements=" ++ toString x.meetsOtherFscNotifiedInvestorProtectionRequirements
  ] ++ "}"

private def allChangeExceptionFacts : List ChangeExceptionFacts := do
  let v0 ← allBool
  let v1 ← allBool
  pure ⟨v0, v1⟩

private def renderChangeExceptionFacts (x : ChangeExceptionFacts) : String :=
  "{" ++ String.intercalate ", " [
    "changesRegisteredMatterDueToActAndDecreeRevisionOrFscOrder=" ++ toString x.changesRegisteredMatterDueToActAndDecreeRevisionOrFscOrder,
    "changesMinorRegisteredMatterNotifiedByFsc=" ++ toString x.changesMinorRegisteredMatterNotifiedByFsc
  ] ++ "}"

private def allChangeRegistrationFacts : List ChangeRegistrationFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  pure ⟨v0, v1, v2, v3, v4⟩

private def renderChangeRegistrationFacts (x : ChangeRegistrationFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc=" ++ toString x.investmentTrustOrSilentPartnershipManagerOrInvestmentCompanyEtc,
    "mattersRegisteredUnderPara1Changed=" ++ toString x.mattersRegisteredUnderPara1Changed,
    "noRiskOfHarmingInvestorProtection=" ++ toString x.noRiskOfHarmingInvestorProtection,
    "changedContentsRegisteredWithFsc=" ++ toString x.changedContentsRegisteredWithFsc,
    "registeredWithinTwoWeeks=" ++ toString x.registeredWithinTwoWeeks
  ] ++ "}"

private def allApplicationProcedureFacts : List ApplicationProcedureFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  pure ⟨v0, v1, v2, v3, v4⟩

private def renderApplicationProcedureFacts (x : ApplicationProcedureFacts) : String :=
  "{" ++ String.intercalate ", " [
    "crossSaleFundRegistrationWithFscUnderPara1=" ++ toString x.crossSaleFundRegistrationWithFscUnderPara1,
    "crossSaleFundChangeRegistrationWithFscUnderPara3=" ++ toString x.crossSaleFundChangeRegistrationWithFscUnderPara3,
    "article211InitialRegistrationApplicationMethodAndProcedureSatisfied=" ++ toString x.article211InitialRegistrationApplicationMethodAndProcedureSatisfied,
    "article211ChangeRegistrationApplicationMethodAndProcedureSatisfied=" ++ toString x.article211ChangeRegistrationApplicationMethodAndProcedureSatisfied,
    "article182Para3Through7AsAppliedToCrossSaleFundRegistrationAndChangeRegistrationSatisfied=" ++ toString x.article182Para3Through7AsAppliedToCrossSaleFundRegistrationAndChangeRegistrationSatisfied
  ] ++ "}"

private def nearUniformBits (n : Nat) : List (List Bool) := do
  let base ← allBool
  let indices := List.range n
  let singles := indices.map (fun i => [i])
  let pairs := indices.flatMap (fun i =>
    (indices.filter (fun j => i < j)).map (fun j => [i, j]))
  let flips ← ([] : List Nat) :: (singles ++ pairs)
  pure (indices.map (fun i => if flips.contains i then !base else base))

private abbrev Row := Bool × Bool × String

private def differences (rows : List Row) : List Row :=
  rows.filter (fun r => r.1 != r.2.1)

private def report (name : String) (exhaustive : Bool) (rows : List Row) : IO Unit := do
  let ds := differences rows
  IO.println s!"CMP {name} inputs={rows.length} diff={ds.length} exhaustive={exhaustive}"
  for r in ds.take 5 do
    IO.println s!"DIFF {name} A={r.1} B={r.2.1} input={r.2.2}"

private def rowscrossSaleAgreement : List Row := do
  let x0 ← allAgreementFacts
  let a := KR.Act_010513.Art_182_2.crossSaleAgreement x0
  let b := KR.Act_010513.Art_182_2.Alt.crossSaleAgreement x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderAgreementFacts x0
  ] else ""
  pure (a, b, input)

#eval report "crossSaleAgreement" true rowscrossSaleAgreement

private def rowscrossSaleRegistrationScope : List Row := do
  let x0 ← allRegistrationSubjectFacts
  let x1 ← allAgreementFacts
  let a := KR.Act_010513.Art_182_2.crossSaleRegistrationScope x0 x1
  let b := KR.Act_010513.Art_182_2.Alt.crossSaleRegistrationScope x0 x1
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderRegistrationSubjectFacts x0,
    "agreement=" ++ renderAgreementFacts x1
  ] else ""
  pure (a, b, input)

#eval report "crossSaleRegistrationScope" true rowscrossSaleRegistrationScope

private def rowsequityAtLeastMillionUsd : List Row := do
  let x0 ← ([0, 1, 2, 99, 100, 101, 999999, 1000000, 1000001] : List Nat)
  let a := KR.Act_010513.Art_182_2.equityAtLeastMillionUsd x0
  let b := KR.Act_010513.Art_182_2.Alt.equityAtLeastMillionUsd x0
  let input := if a != b then String.intercalate "; " [
    "equityUsd=" ++ toString x0
  ] else ""
  pure (a, b, input)

#eval report "equityAtLeastMillionUsd" false rowsequityAtLeastMillionUsd

private def rowsdesignatedPersonnelAtLeastOne : List Row := do
  let x0 ← ([0, 1, 2, 3, 181, 182, 183] : List Nat)
  let a := KR.Act_010513.Art_182_2.designatedPersonnelAtLeastOne x0
  let b := KR.Act_010513.Art_182_2.Alt.designatedPersonnelAtLeastOne x0
  let input := if a != b then String.intercalate "; " [
    "qualifiedDesignatedPersonnel=" ++ toString x0
  ] else ""
  pure (a, b, input)

#eval report "designatedPersonnelAtLeastOne" false rowsdesignatedPersonnelAtLeastOne

private def rowsmanagedAssetsAtLeastFiveHundredMillionUsd : List Row := do
  let x0 ← ([0, 2, 3, 4, 5, 6, 499999999, 500000000, 500000001] : List Nat)
  let a := KR.Act_010513.Art_182_2.managedAssetsAtLeastFiveHundredMillionUsd x0
  let b := KR.Act_010513.Art_182_2.Alt.managedAssetsAtLeastFiveHundredMillionUsd x0
  let input := if a != b then String.intercalate "; " [
    "lastFiscalYearEndAssetsUsd=" ++ toString x0
  ] else ""
  pure (a, b, input)

#eval report "managedAssetsAtLeastFiveHundredMillionUsd" false rowsmanagedAssetsAtLeastFiveHundredMillionUsd

private def rowspersonnelRequirements : List Row := do
  let x0 ← allPersonnelFacts
  let a := KR.Act_010513.Art_182_2.personnelRequirements x0
  let b := KR.Act_010513.Art_182_2.Alt.personnelRequirements x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderPersonnelFacts x0
  ] else ""
  pure (a, b, input)

#eval report "personnelRequirements" true rowspersonnelRequirements

private def rowsequityRequirements : List Row := do
  let x0 ← allOperatorFacts
  let a := KR.Act_010513.Art_182_2.equityRequirements x0
  let b := KR.Act_010513.Art_182_2.Alt.equityRequirements x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderOperatorFacts x0
  ] else ""
  pure (a, b, input)

#eval report "equityRequirements" true rowsequityRequirements

private def rowsdecreeOperatorRequirements : List Row := do
  let x0 ← allOperatorFacts
  let x1 ← allPersonnelFacts
  let a := KR.Act_010513.Art_182_2.decreeOperatorRequirements x0 x1
  let b := KR.Act_010513.Art_182_2.Alt.decreeOperatorRequirements x0 x1
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderOperatorFacts x0,
    "p=" ++ renderPersonnelFacts x1
  ] else ""
  pure (a, b, input)

#eval report "decreeOperatorRequirements" true rowsdecreeOperatorRequirements

private def rowsgoldCertificate : List Row := do
  let x0 ← allGoldCertificateFacts
  let a := KR.Act_010513.Art_182_2.goldCertificate x0
  let b := KR.Act_010513.Art_182_2.Alt.goldCertificate x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderGoldCertificateFacts x0
  ] else ""
  pure (a, b, input)

#eval report "goldCertificate" true rowsgoldCertificate

private def rowspermittedAssetOrMethod : List Row := do
  let x0 ← allAssetOrMethodFacts
  let a := KR.Act_010513.Art_182_2.permittedAssetOrMethod x0
  let b := KR.Act_010513.Art_182_2.Alt.permittedAssetOrMethod x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderAssetOrMethodFacts x0
  ] else ""
  pure (a, b, input)

#eval report "permittedAssetOrMethod" true rowspermittedAssetOrMethod

private def rowsdecreeFundRequirements : List Row := do
  let x0 ← allFundRequirementsFacts
  let a := KR.Act_010513.Art_182_2.decreeFundRequirements x0
  let b := KR.Act_010513.Art_182_2.Alt.decreeFundRequirements x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderFundRequirementsFacts x0
  ] else ""
  pure (a, b, input)

#eval report "decreeFundRequirements" true rowsdecreeFundRequirements

private def rowscrossSaleRegistrationRequirements : List Row := do
  let x0 ← allBool
  let x1 ← allOperatorFacts
  let x2 ← allPersonnelFacts
  let x3 ← allFundRequirementsFacts
  let a := KR.Act_010513.Art_182_2.crossSaleRegistrationRequirements x0 x1 x2 x3
  let b := KR.Act_010513.Art_182_2.Alt.crossSaleRegistrationRequirements x0 x1 x2 x3
  let input := if a != b then String.intercalate "; " [
    "registeredUnderArticle182Para1=" ++ toString x0,
    "operator=" ++ renderOperatorFacts x1,
    "personnel=" ++ renderPersonnelFacts x2,
    "fund=" ++ renderFundRequirementsFacts x3
  ] else ""
  pure (a, b, input)

#eval report "crossSaleRegistrationRequirements" true rowscrossSaleRegistrationRequirements

private def rowscrossSaleRegistrationEligible : List Row := do
  let bits ← nearUniformBits 17
  let x0 : RegistrationSubjectFacts := ⟨bits[0]!, bits[1]!⟩
  let x1 : AgreementFacts := ⟨bits[2]!, bits[3]!, bits[4]!⟩
  let x2 : Bool := bits[5]!
  let x3 : OperatorFacts := ⟨bits[6]!, bits[7]!, bits[8]!, bits[9]!, bits[10]!⟩
  let x4 : PersonnelFacts := ⟨bits[11]!, bits[12]!, bits[13]!⟩
  let x5 : FundRequirementsFacts := ⟨bits[14]!, bits[15]!, bits[16]!⟩
  let a := KR.Act_010513.Art_182_2.crossSaleRegistrationEligible x0 x1 x2 x3 x4 x5
  let b := KR.Act_010513.Art_182_2.Alt.crossSaleRegistrationEligible x0 x1 x2 x3 x4 x5
  let input := if a != b then String.intercalate "; " [
    "subject=" ++ renderRegistrationSubjectFacts x0,
    "agreement=" ++ renderAgreementFacts x1,
    "registeredUnderArticle182Para1=" ++ toString x2,
    "operator=" ++ renderOperatorFacts x3,
    "personnel=" ++ renderPersonnelFacts x4,
    "fund=" ++ renderFundRequirementsFacts x5
  ] else ""
  pure (a, b, input)

#eval report "crossSaleRegistrationEligible" false rowscrossSaleRegistrationEligible

private def rowsdecreeChangeException : List Row := do
  let x0 ← allChangeExceptionFacts
  let a := KR.Act_010513.Art_182_2.decreeChangeException x0
  let b := KR.Act_010513.Art_182_2.Alt.decreeChangeException x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderChangeExceptionFacts x0
  ] else ""
  pure (a, b, input)

#eval report "decreeChangeException" true rowsdecreeChangeException

private def rowswithinTwoWeeks : List Row := do
  let x0 ← ([0, 1, 2, 3, 4] : List Nat)
  let a := KR.Act_010513.Art_182_2.withinTwoWeeks x0
  let b := KR.Act_010513.Art_182_2.Alt.withinTwoWeeks x0
  let input := if a != b then String.intercalate "; " [
    "elapsedWeeksRoundedUp=" ++ toString x0
  ] else ""
  pure (a, b, input)

#eval report "withinTwoWeeks" false rowswithinTwoWeeks

private def rowschangeRegistrationRequired : List Row := do
  let x0 ← allChangeRegistrationFacts
  let x1 ← allChangeExceptionFacts
  let a := KR.Act_010513.Art_182_2.changeRegistrationRequired x0 x1
  let b := KR.Act_010513.Art_182_2.Alt.changeRegistrationRequired x0 x1
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderChangeRegistrationFacts x0,
    "e=" ++ renderChangeExceptionFacts x1
  ] else ""
  pure (a, b, input)

#eval report "changeRegistrationRequired" true rowschangeRegistrationRequired

private def rowschangeRegistrationDutySatisfied : List Row := do
  let x0 ← allChangeRegistrationFacts
  let x1 ← allChangeExceptionFacts
  let a := KR.Act_010513.Art_182_2.changeRegistrationDutySatisfied x0 x1
  let b := KR.Act_010513.Art_182_2.Alt.changeRegistrationDutySatisfied x0 x1
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderChangeRegistrationFacts x0,
    "e=" ++ renderChangeExceptionFacts x1
  ] else ""
  pure (a, b, input)

#eval report "changeRegistrationDutySatisfied" true rowschangeRegistrationDutySatisfied

private def rowsdecreeApplicationProcedureSatisfied : List Row := do
  let x0 ← allApplicationProcedureFacts
  let a := KR.Act_010513.Art_182_2.decreeApplicationProcedureSatisfied x0
  let b := KR.Act_010513.Art_182_2.Alt.decreeApplicationProcedureSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderApplicationProcedureFacts x0
  ] else ""
  pure (a, b, input)

#eval report "decreeApplicationProcedureSatisfied" true rowsdecreeApplicationProcedureSatisfied

private def rowscrossSaleProcedureSatisfied : List Row := do
  let x0 ← allApplicationProcedureFacts
  let a := KR.Act_010513.Art_182_2.crossSaleProcedureSatisfied x0
  let b := KR.Act_010513.Art_182_2.Alt.crossSaleProcedureSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderApplicationProcedureFacts x0
  ] else ""
  pure (a, b, input)

#eval report "crossSaleProcedureSatisfied" true rowscrossSaleProcedureSatisfied

private def rowsuniqueRegistrationNumberDutySatisfied : List Row := do
  let x0 ← allBool
  let x1 ← allBool
  let a := KR.Act_010513.Art_182_2.uniqueRegistrationNumberDutySatisfied x0 x1
  let b := KR.Act_010513.Art_182_2.Alt.uniqueRegistrationNumberDutySatisfied x0 x1
  let input := if a != b then String.intercalate "; " [
    "fscRegistersCrossSaleFundUnderPara1=" ++ toString x0,
    "assignsUniqueNumberToFund=" ++ toString x1
  ] else ""
  pure (a, b, input)

#eval report "uniqueRegistrationNumberDutySatisfied" true rowsuniqueRegistrationNumberDutySatisfied

private def allResults : List (List Row) :=
  [rowscrossSaleAgreement, rowscrossSaleRegistrationScope, rowsequityAtLeastMillionUsd, rowsdesignatedPersonnelAtLeastOne, rowsmanagedAssetsAtLeastFiveHundredMillionUsd, rowspersonnelRequirements, rowsequityRequirements, rowsdecreeOperatorRequirements, rowsgoldCertificate, rowspermittedAssetOrMethod, rowsdecreeFundRequirements, rowscrossSaleRegistrationRequirements, rowscrossSaleRegistrationEligible, rowsdecreeChangeException, rowswithinTwoWeeks, rowschangeRegistrationRequired, rowschangeRegistrationDutySatisfied, rowsdecreeApplicationProcedureSatisfied, rowscrossSaleProcedureSatisfied, rowsuniqueRegistrationNumberDutySatisfied]

#eval IO.println s!"CMP_TOTAL functions=20 compared=20 skipped=0 with_diff={(allResults.filter (fun rs => !(differences rs).isEmpty)).length}"

end KR.Act_010513.Art_182_2.Cmp
