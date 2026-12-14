import LawSlice.KR.Act_010513.Art_199
import LawSlice.KR.Act_010513.Alt.Art_199

namespace KR.Act_010513.Art_199.Cmp

-- Compare BODY declarations from the signature on identical inputs.
-- All finite products up to 65536; otherwise both bases and all 1/2-bit flips.
-- Numeric samples: zero and neighbors of numbers in the attached SCOPE nodes.
def allBits : Nat → List (List Bool)
  | 0 => [[]]
  | n+1 => [true, false].flatMap (fun b => (allBits n).map (fun bs => b :: bs))

def sampleBits (n : Nat) : List (List Bool) :=
  let indices := List.range n
  let singles := indices.map (fun i => [i])
  let pairs := indices.flatMap (fun i =>
    (indices.filter (fun j => decide (i < j))).map (fun j => [i, j]))
  [true, false].flatMap (fun base =>
    ([] :: (singles ++ pairs)).map (fun flips =>
      indices.map (fun i => if flips.contains i then !base else base)))

structure Report where
  name : String
  inputs : Nat
  different : Nat
  isExhaustive : Bool
  examples : List String

def compareRows (name : String) (rows : List α) (evaluate : α → Bool × Bool)
    (render : α → String) (isExhaustive : Bool) : Report := Id.run do
  let mut diff := 0
  let mut examples : List String := []
  for x in rows do
    let (a, b) := evaluate x
    if a != b then
      diff := diff + 1
      if examples.length < 5 then
        examples := examples ++ [s!"DIFF {name} A={a} B={b} input={render x}"]
  return ⟨name, rows.length, diff, isExhaustive, examples⟩

def emitReport (r : Report) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.different} exhaustive={r.isExhaustive}"
  for line in r.examples do
    IO.println line

def emitTotal (rs : List Report) : IO Unit :=
  IO.println s!"CMP_TOTAL functions={rs.length} compared={rs.length} skipped=0 with_diff={(rs.filter (fun r => r.different != 0)).length}"

def fromBitsSupervisionFacts (row : List Bool) : SupervisionFacts :=
  ⟨row[0]!, row[1]!⟩

def allSupervisionFacts : List SupervisionFacts :=
  (allBits 2).map fromBitsSupervisionFacts

def renderSupervisionFacts (x : SupervisionFacts) : String :=
  String.intercalate ", " [s!"isSupervisoryDirector={x.isSupervisoryDirector}",
    s!"supervisesCorporateDirectorBusinessExecution={x.supervisesCorporateDirectorBusinessExecution}"]

def fromBitsBusinessReportRequestTargetFacts (row : List Bool) : BusinessReportRequestTargetFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allBusinessReportRequestTargetFacts : List BusinessReportRequestTargetFacts :=
  (allBits 5).map fromBitsBusinessReportRequestTargetFacts

def renderBusinessReportRequestTargetFacts (x : BusinessReportRequestTargetFacts) : String :=
  String.intercalate ", " [s!"targetIsCorporateDirector={x.targetIsCorporateDirector}",
    s!"targetIsTrusteeKeepingAndManagingThatInvestmentCompanyProperty={x.targetIsTrusteeKeepingAndManagingThatInvestmentCompanyProperty}",
    s!"targetIsInvestmentDealerSellingThatInvestmentCompanyShares={x.targetIsInvestmentDealerSellingThatInvestmentCompanyShares}",
    s!"targetIsInvestmentBrokerSellingThatInvestmentCompanyShares={x.targetIsInvestmentBrokerSellingThatInvestmentCompanyShares}",
    s!"targetIsGeneralAdministratorConsignedArt184Para6BusinessByThatInvestmentCompany={x.targetIsGeneralAdministratorConsignedArt184Para6BusinessByThatInvestmentCompany}"]

def fromBitsBusinessReportRequestFacts (row : List Bool) : BusinessReportRequestFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allBusinessReportRequestFacts : List BusinessReportRequestFacts :=
  (allBits 3).map fromBitsBusinessReportRequestFacts

def renderBusinessReportRequestFacts (x : BusinessReportRequestFacts) : String :=
  String.intercalate ", " [s!"isSupervisoryDirector={x.isSupervisoryDirector}",
    s!"necessaryToAscertainInvestmentCompanyBusinessAndPropertyStatus={x.necessaryToAscertainInvestmentCompanyBusinessAndPropertyStatus}",
    s!"requestsReportOnBusinessAndPropertyStatusRelatedToThatInvestmentCompany={x.requestsReportOnBusinessAndPropertyStatusRelatedToThatInvestmentCompany}"]

def fromBitsAuditReportRequestFacts (row : List Bool) : AuditReportRequestFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!⟩

def allAuditReportRequestFacts : List AuditReportRequestFacts :=
  (allBits 4).map fromBitsAuditReportRequestFacts

def renderAuditReportRequestFacts (x : AuditReportRequestFacts) : String :=
  String.intercalate ", " [s!"isSupervisoryDirector={x.isSupervisoryDirector}",
    s!"deemedNecessaryInPerformingItsDuties={x.deemedNecessaryInPerformingItsDuties}",
    s!"targetIsAccountingAuditorUnderArt240Para3={x.targetIsAccountingAuditorUnderArt240Para3}",
    s!"requestsReportOnAccountingAudit={x.requestsReportOnAccountingAudit}"]

def fromBitsRequestResponseFacts (row : List Bool) : RequestResponseFacts :=
  ⟨row[0]!, row[1]!, row[2]!⟩

def allRequestResponseFacts : List RequestResponseFacts :=
  (allBits 3).map fromBitsRequestResponseFacts

def renderRequestResponseFacts (x : RequestResponseFacts) : String :=
  String.intercalate ", " [s!"receivedSupervisoryDirectorRequestUnderParagraph1Or2={x.receivedSupervisoryDirectorRequestUnderParagraph1Or2}",
    s!"specialReasonExists={x.specialReasonExists}",
    s!"compliedWithThatRequest={x.compliedWithThatRequest}"]

def fromBitsDecreePrescribedPersonFacts (row : List Bool) : DecreePrescribedPersonFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!⟩

def allDecreePrescribedPersonFacts : List DecreePrescribedPersonFacts :=
  (allBits 5).map fromBitsDecreePrescribedPersonFacts

def renderDecreePrescribedPersonFacts (x : DecreePrescribedPersonFacts) : String :=
  String.intercalate ", " [s!"officerOrEmployeeOfGeneralAdministratorOfThatInvestmentCompany={x.officerOrEmployeeOfGeneralAdministratorOfThatInvestmentCompany}",
    s!"officerOrEmployeeOfFundRatingCompanyRatingThatInvestmentCompany={x.officerOrEmployeeOfFundRatingCompanyRatingThatInvestmentCompany}",
    s!"officerOrEmployeeOfBondPricingCompanyValuingPriceOfThatInvestmentCompanyProperty={x.officerOrEmployeeOfBondPricingCompanyValuingPriceOfThatInvestmentCompanyProperty}",
    s!"employeeOfDealerOrBrokerSellingThatInvestmentCompanyShares={x.employeeOfDealerOrBrokerSellingThatInvestmentCompanyShares}",
    s!"accountingAuditorOfThatInvestmentCompanyMeaningCpaBelongingToAuditorIfAuditorIsCorporation={x.accountingAuditorOfThatInvestmentCompanyMeaningCpaBelongingToAuditorIfAuditorIsCorporation}"]

def fromBitsDisqualificationFacts (row : List Bool) : DisqualificationFacts :=
  ⟨row[0]!, row[1]!, row[2]!, row[3]!, row[4]!, row[5]!, row[6]!, row[7]!, row[8]!, row[9]!⟩

def allDisqualificationFacts : List DisqualificationFacts :=
  (allBits 10).map fromBitsDisqualificationFacts

def renderDisqualificationFacts (x : DisqualificationFacts) : String :=
  String.intercalate ", " [s!"notCompliantWithGovernanceOfFinancialCompaniesActArt5={x.notCompliantWithGovernanceOfFinancialCompaniesActArt5}",
    s!"promoterOfThatInvestmentCompany={x.promoterOfThatInvestmentCompany}",
    s!"firstSupervisoryDirectorAppointmentUnderArt194Para8={x.firstSupervisoryDirectorAppointmentUnderArt194Para8}",
    s!"majorShareholderOfInvestmentCompany={x.majorShareholderOfInvestmentCompany}",
    s!"specialRelatedPersonOfThatInvestmentCompanysMajorShareholder={x.specialRelatedPersonOfThatInvestmentCompanysMajorShareholder}",
    s!"specialRelatedPersonOfCorporateDirector={x.specialRelatedPersonOfCorporateDirector}",
    s!"continuouslyReceivingRemunerationFromCorporateDirector={x.continuouslyReceivingRemunerationFromCorporateDirector}",
    s!"specialRelatedPersonOfDealerOrBrokerSellingThatInvestmentCompanyShares={x.specialRelatedPersonOfDealerOrBrokerSellingThatInvestmentCompanyShares}",
    s!"thatInvestmentCompanyDirectorIsDirectorOfOtherCorporation={x.thatInvestmentCompanyDirectorIsDirectorOfOtherCorporation}",
    s!"fullTimeOfficerOrEmployeeOfThatOtherCorporation={x.fullTimeOfficerOrEmployeeOfThatOtherCorporation}"]

def fromBitsOfficeLossFacts (row : List Bool) : OfficeLossFacts :=
  ⟨row[0]!⟩

def allOfficeLossFacts : List OfficeLossFacts :=
  (allBits 1).map fromBitsOfficeLossFacts

def renderOfficeLossFacts (x : OfficeLossFacts) : String :=
  String.intercalate ", " [s!"becameSupervisoryDirectorBeforeComingUnderThoseItems={x.becameSupervisoryDirectorBeforeComingUnderThoseItems}"]

def fromBitsAppliedProvisionFacts (row : List Bool) : AppliedProvisionFacts :=
  ⟨row[0]!, row[1]!⟩

def allAppliedProvisionFacts : List AppliedProvisionFacts :=
  (allBits 2).map fromBitsAppliedProvisionFacts

def renderAppliedProvisionFacts (x : AppliedProvisionFacts) : String :=
  String.intercalate ", " [s!"isSupervisoryDirector={x.isSupervisoryDirector}",
    s!"compliesWithArt54AsAppliedToSupervisoryDirector={x.compliesWithArt54AsAppliedToSupervisoryDirector}"]

def cmp_supervisionDutySatisfied : Report :=
  compareRows (α := SupervisionFacts) "supervisionDutySatisfied"
    (allSupervisionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_199.supervisionDutySatisfied f, KR.Act_010513.Art_199.Alt.supervisionDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderSupervisionFacts f ++ "}")]) true

#eval emitReport cmp_supervisionDutySatisfied

def cmp_businessReportRequestTarget : Report :=
  compareRows (α := BusinessReportRequestTargetFacts) "businessReportRequestTarget"
    (allBusinessReportRequestTargetFacts.map (fun t => t))
    (fun t => (KR.Act_010513.Art_199.businessReportRequestTarget t, KR.Act_010513.Art_199.Alt.businessReportRequestTarget t))
    (fun t => String.intercalate ", " [("t={" ++ renderBusinessReportRequestTargetFacts t ++ "}")]) true

#eval emitReport cmp_businessReportRequestTarget

def cmp_businessReportRequestPermitted : Report :=
  compareRows (α := BusinessReportRequestFacts × BusinessReportRequestTargetFacts) "businessReportRequestPermitted"
    (allBusinessReportRequestFacts.flatMap (fun f => allBusinessReportRequestTargetFacts.map (fun t => (f, t))))
    (fun (f, t) => (KR.Act_010513.Art_199.businessReportRequestPermitted f t, KR.Act_010513.Art_199.Alt.businessReportRequestPermitted f t))
    (fun (f, t) => String.intercalate ", " [("f={" ++ renderBusinessReportRequestFacts f ++ "}"), ("t={" ++ renderBusinessReportRequestTargetFacts t ++ "}")]) true

#eval emitReport cmp_businessReportRequestPermitted

def cmp_auditReportRequestPermitted : Report :=
  compareRows (α := AuditReportRequestFacts) "auditReportRequestPermitted"
    (allAuditReportRequestFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_199.auditReportRequestPermitted f, KR.Act_010513.Art_199.Alt.auditReportRequestPermitted f))
    (fun f => String.intercalate ", " [("f={" ++ renderAuditReportRequestFacts f ++ "}")]) true

#eval emitReport cmp_auditReportRequestPermitted

def cmp_requestResponseDutySatisfied : Report :=
  compareRows (α := RequestResponseFacts) "requestResponseDutySatisfied"
    (allRequestResponseFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_199.requestResponseDutySatisfied f, KR.Act_010513.Art_199.Alt.requestResponseDutySatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderRequestResponseFacts f ++ "}")]) true

#eval emitReport cmp_requestResponseDutySatisfied

def cmp_decreePrescribedPerson : Report :=
  compareRows (α := DecreePrescribedPersonFacts) "decreePrescribedPerson"
    (allDecreePrescribedPersonFacts.map (fun d => d))
    (fun d => (KR.Act_010513.Art_199.decreePrescribedPerson d, KR.Act_010513.Art_199.Alt.decreePrescribedPerson d))
    (fun d => String.intercalate ", " [("d={" ++ renderDecreePrescribedPersonFacts d ++ "}")]) true

#eval emitReport cmp_decreePrescribedPerson

def cmp_promoterGround : Report :=
  compareRows (α := DisqualificationFacts) "promoterGround"
    (allDisqualificationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_199.promoterGround f, KR.Act_010513.Art_199.Alt.promoterGround f))
    (fun f => String.intercalate ", " [("f={" ++ renderDisqualificationFacts f ++ "}")]) true

#eval emitReport cmp_promoterGround

def cmp_interlockingDirectorGround : Report :=
  compareRows (α := DisqualificationFacts) "interlockingDirectorGround"
    (allDisqualificationFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_199.interlockingDirectorGround f, KR.Act_010513.Art_199.Alt.interlockingDirectorGround f))
    (fun f => String.intercalate ", " [("f={" ++ renderDisqualificationFacts f ++ "}")]) true

#eval emitReport cmp_interlockingDirectorGround

def cmp_supervisoryDirectorDisqualificationGround : Report :=
  compareRows (α := DisqualificationFacts × DecreePrescribedPersonFacts) "supervisoryDirectorDisqualificationGround"
    (allDisqualificationFacts.flatMap (fun f => allDecreePrescribedPersonFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_199.supervisoryDirectorDisqualificationGround f d, KR.Act_010513.Art_199.Alt.supervisoryDirectorDisqualificationGround f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderDisqualificationFacts f ++ "}"), ("d={" ++ renderDecreePrescribedPersonFacts d ++ "}")]) true

#eval emitReport cmp_supervisoryDirectorDisqualificationGround

def cmp_supervisoryDirectorAppointmentEligible : Report :=
  compareRows (α := DisqualificationFacts × DecreePrescribedPersonFacts) "supervisoryDirectorAppointmentEligible"
    (allDisqualificationFacts.flatMap (fun f => allDecreePrescribedPersonFacts.map (fun d => (f, d))))
    (fun (f, d) => (KR.Act_010513.Art_199.supervisoryDirectorAppointmentEligible f d, KR.Act_010513.Art_199.Alt.supervisoryDirectorAppointmentEligible f d))
    (fun (f, d) => String.intercalate ", " [("f={" ++ renderDisqualificationFacts f ++ "}"), ("d={" ++ renderDecreePrescribedPersonFacts d ++ "}")]) true

#eval emitReport cmp_supervisoryDirectorAppointmentEligible

def cmp_supervisoryDirectorOfficeLost : Report :=
  compareRows (α := OfficeLossFacts × DisqualificationFacts × DecreePrescribedPersonFacts) "supervisoryDirectorOfficeLost"
    (allOfficeLossFacts.flatMap (fun o => allDisqualificationFacts.flatMap (fun f => allDecreePrescribedPersonFacts.map (fun d => (o, f, d)))))
    (fun (o, f, d) => (KR.Act_010513.Art_199.supervisoryDirectorOfficeLost o f d, KR.Act_010513.Art_199.Alt.supervisoryDirectorOfficeLost o f d))
    (fun (o, f, d) => String.intercalate ", " [("o={" ++ renderOfficeLossFacts o ++ "}"), ("f={" ++ renderDisqualificationFacts f ++ "}"), ("d={" ++ renderDecreePrescribedPersonFacts d ++ "}")]) true

#eval emitReport cmp_supervisoryDirectorOfficeLost

def cmp_appliedProvisionSatisfied : Report :=
  compareRows (α := AppliedProvisionFacts) "appliedProvisionSatisfied"
    (allAppliedProvisionFacts.map (fun f => f))
    (fun f => (KR.Act_010513.Art_199.appliedProvisionSatisfied f, KR.Act_010513.Art_199.Alt.appliedProvisionSatisfied f))
    (fun f => String.intercalate ", " [("f={" ++ renderAppliedProvisionFacts f ++ "}")]) true

#eval emitReport cmp_appliedProvisionSatisfied

#eval emitTotal [cmp_supervisionDutySatisfied,
  cmp_businessReportRequestTarget,
  cmp_businessReportRequestPermitted,
  cmp_auditReportRequestPermitted,
  cmp_requestResponseDutySatisfied,
  cmp_decreePrescribedPerson,
  cmp_promoterGround,
  cmp_interlockingDirectorGround,
  cmp_supervisoryDirectorDisqualificationGround,
  cmp_supervisoryDirectorAppointmentEligible,
  cmp_supervisoryDirectorOfficeLost,
  cmp_appliedProvisionSatisfied]

end KR.Act_010513.Art_199.Cmp
