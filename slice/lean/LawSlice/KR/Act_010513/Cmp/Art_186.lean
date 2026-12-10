import LawSlice.KR.Act_010513.Art_186
import LawSlice.KR.Act_010513.Alt.Art_186

namespace KR.Act_010513.Art_186.Cmp
open KR.Act_010513.Art_186

local instance : Monad List where
  pure x := [x]
  bind xs f := xs.flatMap f

private def allBool : List Bool := [true, false]

private def allOwnSecurityFacts : List OwnSecurityFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  let v7 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6, v7⟩

private def renderOwnSecurityFacts (x : OwnSecurityFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentCompanyEtc=" ++ toString x.investmentCompanyEtc,
    "forOwnAccount=" ++ toString x.forOwnAccount,
    "fundSecuritiesIssuedByItself=" ++ toString x.fundSecuritiesIssuedByItself,
    "acquires=" ++ toString x.acquires,
    "receivesForPurposeOfPledge=" ++ toString x.receivesForPurposeOfPledge,
    "necessaryForExerciseOfRightSuchAsEnforcingSecurityRight=" ++ toString x.necessaryForExerciseOfRightSuchAsEnforcingSecurityRight,
    "redemptionOfItsFundSecuritiesUnderArticle235=" ++ toString x.redemptionOfItsFundSecuritiesUnderArticle235,
    "purchaseOfSharesUnderArticle201Para4=" ++ toString x.purchaseOfSharesUnderArticle201Para4
  ] ++ "}"

private def allDisposalFacts : List DisposalFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  pure ⟨v0, v1, v2, v3⟩

private def renderDisposalFacts (x : DisposalFacts) : String :=
  "{" ++ String.intercalate ", " [
    "cancelledOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRight=" ++ toString x.cancelledOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRight,
    "soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentDealer=" ++ toString x.soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentDealer,
    "soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentBroker=" ++ toString x.soldOwnFundSecuritiesAcquiredAsNecessaryForExerciseOfRightThroughInvestmentBroker,
    "disposedWithinOneMonthOfAcquisitionUnderArticle186Para1Item1FirstSentence=" ++ toString x.disposedWithinOneMonthOfAcquisitionUnderArticle186Para1Item1FirstSentence
  ] ++ "}"

private def allIncorporatedDutyFacts : List IncorporatedDutyFacts := do
  let v0 ← allBool
  let v1 ← allBool
  let v2 ← allBool
  let v3 ← allBool
  let v4 ← allBool
  let v5 ← allBool
  let v6 ← allBool
  let v7 ← allBool
  let v8 ← allBool
  pure ⟨v0, v1, v2, v3, v4, v5, v6, v7, v8⟩

private def renderIncorporatedDutyFacts (x : IncorporatedDutyFacts) : String :=
  "{" ++ String.intercalate ", " [
    "investmentCompanyEtc=" ++ toString x.investmentCompanyEtc,
    "votingRightsEntrustedToFundManager=" ++ toString x.votingRightsEntrustedToFundManager,
    "article87AppliedWithInvestmentCompanyEtcAsPrimarySubjectAndGenericReference=" ++ toString x.article87AppliedWithInvestmentCompanyEtcAsPrimarySubjectAndGenericReference,
    "article87AppliedWithEntrustedManagerAsPrimarySubjectAndInvestmentCompanyEtcAsGenericReference=" ++ toString x.article87AppliedWithEntrustedManagerAsPrimarySubjectAndInvestmentCompanyEtcAsGenericReference,
    "article89Para1AppliedToInvestmentCompanyEtc=" ++ toString x.article89Para1AppliedToInvestmentCompanyEtc,
    "article89OtherParagraphsAppliedToInvestmentCompanyEtc=" ++ toString x.article89OtherParagraphsAppliedToInvestmentCompanyEtc,
    "article90AppliedToInvestmentCompanyEtc=" ++ toString x.article90AppliedToInvestmentCompanyEtc,
    "article91AppliedToInvestmentCompanyEtcIncludingDealerAndBrokerThatSoldThoseFundSecuritiesAndCompanyAsGenericReference=" ++ toString x.article91AppliedToInvestmentCompanyEtcIncludingDealerAndBrokerThatSoldThoseFundSecuritiesAndCompanyAsGenericReference,
    "article92AppliedToInvestmentCompanyEtc=" ++ toString x.article92AppliedToInvestmentCompanyEtc
  ] ++ "}"

private abbrev Row := Bool × Bool × String

private def differences (rows : List Row) : List Row :=
  rows.filter (fun r => r.1 != r.2.1)

private def report (name : String) (exhaustive : Bool) (rows : List Row) : IO Unit := do
  let ds := differences rows
  IO.println s!"CMP {name} inputs={rows.length} diff={ds.length} exhaustive={exhaustive}"
  for r in ds.take 5 do
    IO.println s!"DIFF {name} A={r.1} B={r.2.1} input={r.2.2}"

private def rowsacquisitionException : List Row := do
  let x0 ← allOwnSecurityFacts
  let a := KR.Act_010513.Art_186.acquisitionException x0
  let b := KR.Act_010513.Art_186.Alt.acquisitionException x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderOwnSecurityFacts x0
  ] else ""
  pure (a, b, input)

#eval report "acquisitionException" true rowsacquisitionException

private def rowsownSecurityRestrictionSatisfied : List Row := do
  let x0 ← allOwnSecurityFacts
  let a := KR.Act_010513.Art_186.ownSecurityRestrictionSatisfied x0
  let b := KR.Act_010513.Art_186.Alt.ownSecurityRestrictionSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderOwnSecurityFacts x0
  ] else ""
  pure (a, b, input)

#eval report "ownSecurityRestrictionSatisfied" true rowsownSecurityRestrictionSatisfied

private def rowsdisposalWithinOneMonth : List Row := do
  let x0 ← ([0, 1, 2, 185, 186, 187] : List Nat)
  let a := KR.Act_010513.Art_186.disposalWithinOneMonth x0
  let b := KR.Act_010513.Art_186.Alt.disposalWithinOneMonth x0
  let input := if a != b then String.intercalate "; " [
    "elapsedCalendarMonthsRoundedUp=" ++ toString x0
  ] else ""
  pure (a, b, input)

#eval report "disposalWithinOneMonth" false rowsdisposalWithinOneMonth

private def rowsdecreeDisposalRequirements : List Row := do
  let x0 ← allDisposalFacts
  let a := KR.Act_010513.Art_186.decreeDisposalRequirements x0
  let b := KR.Act_010513.Art_186.Alt.decreeDisposalRequirements x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderDisposalFacts x0
  ] else ""
  pure (a, b, input)

#eval report "decreeDisposalRequirements" true rowsdecreeDisposalRequirements

private def rowsdisposalDutyRequired : List Row := do
  let x0 ← allOwnSecurityFacts
  let a := KR.Act_010513.Art_186.disposalDutyRequired x0
  let b := KR.Act_010513.Art_186.Alt.disposalDutyRequired x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderOwnSecurityFacts x0
  ] else ""
  pure (a, b, input)

#eval report "disposalDutyRequired" true rowsdisposalDutyRequired

private def rowsdisposalDutySatisfied : List Row := do
  let x0 ← allOwnSecurityFacts
  let x1 ← allDisposalFacts
  let a := KR.Act_010513.Art_186.disposalDutySatisfied x0 x1
  let b := KR.Act_010513.Art_186.Alt.disposalDutySatisfied x0 x1
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderOwnSecurityFacts x0,
    "d=" ++ renderDisposalFacts x1
  ] else ""
  pure (a, b, input)

#eval report "disposalDutySatisfied" true rowsdisposalDutySatisfied

private def rowsincorporatedDutiesSatisfied : List Row := do
  let x0 ← allIncorporatedDutyFacts
  let a := KR.Act_010513.Art_186.incorporatedDutiesSatisfied x0
  let b := KR.Act_010513.Art_186.Alt.incorporatedDutiesSatisfied x0
  let input := if a != b then String.intercalate "; " [
    "f=" ++ renderIncorporatedDutyFacts x0
  ] else ""
  pure (a, b, input)

#eval report "incorporatedDutiesSatisfied" true rowsincorporatedDutiesSatisfied

private def allResults : List (List Row) :=
  [rowsacquisitionException, rowsownSecurityRestrictionSatisfied, rowsdisposalWithinOneMonth, rowsdecreeDisposalRequirements, rowsdisposalDutyRequired, rowsdisposalDutySatisfied, rowsincorporatedDutiesSatisfied]

#eval IO.println s!"CMP_TOTAL functions=7 compared=7 skipped=0 with_diff={(allResults.filter (fun rs => !(differences rs).isEmpty)).length}"

end KR.Act_010513.Art_186.Cmp
