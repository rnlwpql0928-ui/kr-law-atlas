import LawSlice.KR.Act_010513.Art_184
import LawSlice.KR.Act_010513.Alt.Art_184

namespace KR.Act_010513.Art_184.Cmp
open KR.Act_010513.Art_184

local instance : Monad List where
  pure x := [x]
  bind xs f := xs.flatMap f

private def allBool : List Bool := [true, false]

private def allVotingFacts : List VotingFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  let v7 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6, v7⟩

private def renderVotingFacts (x : VotingFacts) : String :=
  "{" ++ String.intercalate ", " [
    "trustOrSilentPartnershipProperty=" ++ toString x.trustOrSilentPartnershipProperty,
    "investmentCompanyEtcProperty=" ++ toString x.investmentCompanyEtcProperty,
    "equitySecurityOrRelatedDepositaryReceipt=" ++ toString x.equitySecurityOrRelatedDepositaryReceipt,
    "votingRightsExercised=" ++ toString x.votingRightsExercised,
    "sameTrustOrSilentPartnershipManagerExercisesRights=" ++ toString x.sameTrustOrSilentPartnershipManagerExercisesRights,
    "sameInvestmentCompanyEtcExercisesRights=" ++ toString x.sameInvestmentCompanyEtcExercisesRights,
    "sameInvestmentCompanyEtcEntrustedRightsToItsManager=" ++ toString x.sameInvestmentCompanyEtcEntrustedRightsToItsManager,
    "itsManagerExercisesRights=" ++ toString x.itsManagerExercisesRights
  ] ++ "}"

private def allManagementFacts : List ManagementFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6⟩

private def renderManagementFacts (x : ManagementFacts) : String :=
  "{" ++ String.intercalate ", " [
    "trustOrSilentPartnershipProperty=" ++ toString x.trustOrSilentPartnershipProperty,
    "investmentCompanyEtcProperty=" ++ toString x.investmentCompanyEtcProperty,
    "managedByItsTrustOrSilentPartnershipManager=" ++ toString x.managedByItsTrustOrSilentPartnershipManager,
    "managedByItsFundManagerAsCorporateDirector=" ++ toString x.managedByItsFundManagerAsCorporateDirector,
    "managedByItsFundManagerAsExecutiveMember=" ++ toString x.managedByItsFundManagerAsExecutiveMember,
    "managedByItsFundManagerAsExecutiveOfficer=" ++ toString x.managedByItsFundManagerAsExecutiveOfficer,
    "managedByItsFundManagerAsExecutivePartner=" ++ toString x.managedByItsFundManagerAsExecutivePartner
  ] ++ "}"

private def allSalesFacts : List SalesFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6⟩

private def renderSalesFacts (x : SalesFacts) : String :=
  "{" ++ String.intercalate ", " [
    "trustOrSilentPartnershipManager=" ++ toString x.trustOrSilentPartnershipManager,
    "investmentCompanyEtc=" ++ toString x.investmentCompanyEtc,
    "intendsToSellFundSecurities=" ++ toString x.intendsToSellFundSecurities,
    "sellsFundSecuritiesAsInvestmentDealer=" ++ toString x.sellsFundSecuritiesAsInvestmentDealer,
    "sellsFundSecuritiesAsInvestmentBroker=" ++ toString x.sellsFundSecuritiesAsInvestmentBroker,
    "salesContractWithInvestmentDealer=" ++ toString x.salesContractWithInvestmentDealer,
    "entrustedSalesContractWithInvestmentBroker=" ++ toString x.entrustedSalesContractWithInvestmentBroker
  ] ++ "}"

private def allDecreeWorkFacts : List DecreeWorkFacts := do
  let v0 ← allBool
  let v1 ← allBool
  pure ⟨v0, v1⟩

private def renderDecreeWorkFacts (x : DecreeWorkFacts) : String :=
  "{" ++ String.intercalate ", " [
    "entrustedWorkUnderArticle238Para8=" ++ toString x.entrustedWorkUnderArticle238Para8,
    "investmentCompanyOperationWork=" ++ toString x.investmentCompanyOperationWork
  ] ++ "}"

private def allAdministrativeWorkFacts : List AdministrativeWorkFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  pure ⟨v0, v1, v2, v3⟩

private def renderAdministrativeWorkFacts (x : AdministrativeWorkFacts) : String :=
  "{" ++ String.intercalate ", " [
    "issuanceAndNameTransferOfInvestmentCompanySharesWork=" ++ toString x.issuanceAndNameTransferOfInvestmentCompanySharesWork,
    "investmentCompanyPropertyCalculationWork=" ++ toString x.investmentCompanyPropertyCalculationWork,
    "noticeAndAnnouncementUnderLawOrArticlesWork=" ++ toString x.noticeAndAnnouncementUnderLawOrArticlesWork,
    "conveningAndHoldingBoardAndShareholderMeetingsAndMinutesWork=" ++ toString x.conveningAndHoldingBoardAndShareholderMeetingsAndMinutesWork
  ] ++ "}"

private def allStaffingAndOfficeFacts : List StaffingAndOfficeFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  pure ⟨v0, v1, v2, v3⟩

private def renderStaffingAndOfficeFacts (x : StaffingAndOfficeFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentCompanyEtc=" ++ toString x.investmentCompanyEtc,
    "hasFullTimeOfficer=" ++ toString x.hasFullTimeOfficer,
    "hasEmployee=" ++ toString x.hasEmployee,
    "hasBusinessOfficeOtherThanHeadOffice=" ++ toString x.hasBusinessOfficeOtherThanHeadOffice
  ] ++ "}"

private abbrev Row := Bool × Bool × String

private def differences (rows : List Row) : List Row :=
  rows.filter (fun r => r.1 != r.2.1)

private def report (name : String) (exhaustive : Bool) (rows : List Row) : IO Unit := do
  let ds := differences rows
  IO.println s!"CMP {name} inputs={rows.length} diff={ds.length} exhaustive={exhaustive}"
  for r in ds.take 5 do
    IO.println s!"DIFF {name} A={r.1} B={r.2.1} input={r.2.2}"

private def rowsvotingRightsExerciseSatisfied : List Row := do
  let x0 ← allVotingFacts
  let a := KR.Act_010513.Art_184.votingRightsExerciseSatisfied x0
  let b := KR.Act_010513.Art_184.Alt.votingRightsExerciseSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderVotingFacts x0
  ] else ""
  pure (a, b, input)

#eval report "votingRightsExerciseSatisfied" true rowsvotingRightsExerciseSatisfied

private def rowsmanagementDutySatisfied : List Row := do
  let x0 ← allManagementFacts
  let a := KR.Act_010513.Art_184.managementDutySatisfied x0
  let b := KR.Act_010513.Art_184.Alt.managementDutySatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderManagementFacts x0
  ] else ""
  pure (a, b, input)

#eval report "managementDutySatisfied" true rowsmanagementDutySatisfied

private def rowscustodyEntrustmentDutySatisfied : List Row := do
  let x0 ← allBool
  let x1 ← allBool
  let a := KR.Act_010513.Art_184.custodyEntrustmentDutySatisfied x0 x1
  let b := KR.Act_010513.Art_184.Alt.custodyEntrustmentDutySatisfied x0 x1
  let input := if a != b then String.intercalate "; " [
    "trustOrSilentPartnershipManagerOrInvestmentCompanyEtc=" ++ toString x0,
    "custodyAndManagementOfFundPropertyEntrustedToTrustee=" ++ toString x1
  ] else ""
  pure (a, b, input)

#eval report "custodyEntrustmentDutySatisfied" true rowscustodyEntrustmentDutySatisfied

private def rowsselfCustodyProhibitionSatisfied : List Row := do
  let x0 ← allBool
  let x1 ← allBool
  let a := KR.Act_010513.Art_184.selfCustodyProhibitionSatisfied x0 x1
  let b := KR.Act_010513.Art_184.Alt.selfCustodyProhibitionSatisfied x0 x1
  let input := if a != b then String.intercalate "; " [
    "isFundManager=" ++ toString x0,
    "isTrusteeKeepingAndManagingOwnManagedFundProperty=" ++ toString x1
  ] else ""
  pure (a, b, input)

#eval report "selfCustodyProhibitionSatisfied" true rowsselfCustodyProhibitionSatisfied

private def rowsdirectSaleException : List Row := do
  let x0 ← allSalesFacts
  let a := KR.Act_010513.Art_184.directSaleException x0
  let b := KR.Act_010513.Art_184.Alt.directSaleException x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderSalesFacts x0
  ] else ""
  pure (a, b, input)

#eval report "directSaleException" true rowsdirectSaleException

private def rowssaleContractDutySatisfied : List Row := do
  let x0 ← allSalesFacts
  let a := KR.Act_010513.Art_184.saleContractDutySatisfied x0
  let b := KR.Act_010513.Art_184.Alt.saleContractDutySatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderSalesFacts x0
  ] else ""
  pure (a, b, input)

#eval report "saleContractDutySatisfied" true rowssaleContractDutySatisfied

private def rowsdecreeAdministrativeWork : List Row := do
  let x0 ← allDecreeWorkFacts
  let a := KR.Act_010513.Art_184.decreeAdministrativeWork x0
  let b := KR.Act_010513.Art_184.Alt.decreeAdministrativeWork x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderDecreeWorkFacts x0
  ] else ""
  pure (a, b, input)

#eval report "decreeAdministrativeWork" true rowsdecreeAdministrativeWork

private def rowsadministrativeWork : List Row := do
  let x0 ← allAdministrativeWorkFacts
  let x1 ← allDecreeWorkFacts
  let a := KR.Act_010513.Art_184.administrativeWork x0 x1
  let b := KR.Act_010513.Art_184.Alt.administrativeWork x0 x1
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderAdministrativeWorkFacts x0,
    "d=" ++ renderDecreeWorkFacts x1
  ] else ""
  pure (a, b, input)

#eval report "administrativeWork" true rowsadministrativeWork

private def rowsadministrativeEntrustmentDutySatisfied : List Row := do
  let x0 ← allBool
  let x1 ← allBool
  let x2 ← allAdministrativeWorkFacts
  let x3 ← allDecreeWorkFacts
  let a := KR.Act_010513.Art_184.administrativeEntrustmentDutySatisfied x0 x1 x2 x3
  let b := KR.Act_010513.Art_184.Alt.administrativeEntrustmentDutySatisfied x0 x1 x2 x3
  let input := if a != b then String.intercalate "; " [
    "investmentCompany=" ++ toString x0,
    "entrustedWorkToGeneralAdministrationCompany=" ++ toString x1,
    "f=" ++ renderAdministrativeWorkFacts x2,
    "d=" ++ renderDecreeWorkFacts x3
  ] else ""
  pure (a, b, input)

#eval report "administrativeEntrustmentDutySatisfied" true rowsadministrativeEntrustmentDutySatisfied

private def rowsstaffingAndOfficeRestrictionsSatisfied : List Row := do
  let x0 ← allStaffingAndOfficeFacts
  let a := KR.Act_010513.Art_184.staffingAndOfficeRestrictionsSatisfied x0
  let b := KR.Act_010513.Art_184.Alt.staffingAndOfficeRestrictionsSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderStaffingAndOfficeFacts x0
  ] else ""
  pure (a, b, input)

#eval report "staffingAndOfficeRestrictionsSatisfied" true rowsstaffingAndOfficeRestrictionsSatisfied

private def allResults : List (List Row) :=
  [rowsvotingRightsExerciseSatisfied, rowsmanagementDutySatisfied, rowscustodyEntrustmentDutySatisfied, rowsselfCustodyProhibitionSatisfied, rowsdirectSaleException, rowssaleContractDutySatisfied, rowsdecreeAdministrativeWork, rowsadministrativeWork, rowsadministrativeEntrustmentDutySatisfied, rowsstaffingAndOfficeRestrictionsSatisfied]

#eval IO.println s!"CMP_TOTAL functions=10 compared=10 skipped=0 with_diff={(allResults.filter (fun rs => !(differences rs).isEmpty)).length}"

end KR.Act_010513.Art_184.Cmp
