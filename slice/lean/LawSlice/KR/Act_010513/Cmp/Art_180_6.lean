import LawSlice.KR.Act_010513.Art_180_6
import LawSlice.KR.Act_010513.Alt.Art_180_6

namespace KR.Act_010513.Art_180_6.Cmp

-- Generated from the BODY signatures and their SCOPE nodes.
-- Finite products up to 65536 inputs are exhaustive; larger Boolean products
-- use both uniform bases with zero, one, or two distinct field flips.
-- Numeric arguments use 0 and the neighbors of every decimal integer in the
-- linked text (including references and amendment metadata); Nat drops negatives.
private def boolValues : List Bool := [true, false]

private def flipped (n : Nat) (base : Bool) (flips : List Nat) : List Bool :=
  (List.range n).map fun i => if flips.contains i then !base else base

private def flipVectors (n : Nat) : List (List Bool) :=
  boolValues.flatMap fun base =>
    let positions := List.range n
    [flipped n base []] ++
      positions.map (fun i => flipped n base [i]) ++
      positions.flatMap (fun i =>
        (positions.filter fun j => decide (i < j)).map fun j => flipped n base [i, j])

private structure Comparison where
  name : String
  inputs : Nat
  diff : Nat
  exhaustive : Bool
  witnesses : List String

private def compareInputs {Input : Type} (name : String) (exhaustive : Bool)
    (inputs : List Input) (a b : Input → Bool) (showInput : Input → String) : Comparison := Id.run do
  let mut diff := 0
  let mut witnesses : List String := []
  for input in inputs do
    let av := a input
    let bv := b input
    if av != bv then
      diff := diff + 1
      if diff <= 5 then
        witnesses := witnesses ++ [s!"DIFF {name} A={av} B={bv} input={showInput input}"]
  return ⟨name, inputs.length, diff, exhaustive, witnesses⟩

private def reportComparison (r : Comparison) : IO Unit := do
  IO.println s!"CMP {r.name} inputs={r.inputs} diff={r.diff} exhaustive={r.exhaustive}"
  for witness in r.witnesses do
    IO.println witness

private def allCorporationSubjectFacts : List CorporationSubjectFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.map fun b2 =>
        ⟨b0, b1, b2⟩

private def renderCorporationSubjectFacts (x : CorporationSubjectFacts) : String :=
  s!"isCorporation={x.isCorporation}, intendsBorrowedShortSale={x.intendsBorrowedShortSale}, listedShareCertificate={x.listedShareCertificate}"

private def allCategoryFacts : List CategoryFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.map fun b4 =>
            ⟨b0, b1, b2, b3, b4⟩

private def renderCategoryFacts (x : CategoryFacts) : String :=
  s!"netPositionReportingCorporation={x.netPositionReportingCorporation}, doesDecree208_2Para1Item2Trade={x.doesDecree208_2Para1Item2Trade}, doesDecree208_2Para1Item3Trade={x.doesDecree208_2Para1Item3Trade}, listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeBorrowedShortSale={x.listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeBorrowedShortSale}, listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeEntrustingBorrowedShortSale={x.listedSharesIntendedForBorrowedShortSaleTransferredToAccountBeforeEntrustingBorrowedShortSale}"

private def allProcedureFacts : List ProcedureFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.flatMap fun b4 =>
            boolValues.flatMap fun b5 =>
              boolValues.flatMap fun b6 =>
                boolValues.map fun b7 =>
                  ⟨b0, b1, b2, b3, b4, b5, b6, b7⟩

private def renderProcedureFacts (x : ProcedureFacts) : String :=
  s!"personnelStandardsAndProceduresEstablished={x.personnelStandardsAndProceduresEstablished}, rolesAndResponsibilitiesCovered={x.rolesAndResponsibilitiesCovered}, balancesByIssueManagementCovered={x.balancesByIssueManagementCovered}, shortSaleTransactionsRecordingAndRetentionCovered={x.shortSaleTransactionsRecordingAndRetentionCovered}, lendingInfoRecordingAndRetentionCovered={x.lendingInfoRecordingAndRetentionCovered}, otherFscNotifiedMattersRecordingAndRetentionCovered={x.otherFscNotifiedMattersRecordingAndRetentionCovered}, shortSaleRecordTermAtLeastFiveYears={x.shortSaleRecordTermAtLeastFiveYears}, systemEstablishmentAndOperationCovered={x.systemEstablishmentAndOperationCovered}"

private def allSystemFacts : List SystemFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.map fun b3 =>
          ⟨b0, b1, b2, b3⟩

private def renderSystemFacts (x : SystemFacts) : String :=
  s!"computerSystemEstablished={x.computerSystemEstablished}, computerSystemOperated={x.computerSystemOperated}, managesBalancesByIssue={x.managesBalancesByIssue}, canBlockNakedShortSales={x.canBlockNakedShortSales}"

private def allVerificationRequestFacts : List VerificationRequestFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.map fun b1 =>
      ⟨b0, b1⟩

private def renderVerificationRequestFacts (x : VerificationRequestFacts) : String :=
  s!"investmentBrokerEntrustedWithBorrowedShortSaleRequestedForParagraphThreeVerification={x.investmentBrokerEntrustedWithBorrowedShortSaleRequestedForParagraphThreeVerification}, requestedMaterialsSubmitted={x.requestedMaterialsSubmitted}"

private def allDailySubmissionFacts : List DailySubmissionFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.flatMap fun b3 =>
          boolValues.map fun b4 =>
            ⟨b0, b1, b2, b3, b4⟩

private def renderDailySubmissionFacts (x : DailySubmissionFacts) : String :=
  s!"balancesByIssueInfoSubmitted={x.balancesByIssueInfoSubmitted}, lendingInfoSubmitted={x.lendingInfoSubmitted}, otherKrxRequestedInfoSubmitted={x.otherKrxRequestedInfoSubmitted}, submittedToKrx={x.submittedToKrx}, bySecondNextBusinessDay={x.bySecondNextBusinessDay}"

private def allReporterNotificationFacts : List ReporterNotificationFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.map fun b1 =>
      ⟨b0, b1⟩

private def renderReporterNotificationFacts (x : ReporterNotificationFacts) : String :=
  s!"becameNetPositionReportingCorporation={x.becameNetPositionReportingCorporation}, investmentBrokerNotifiedOfBecomingNetPositionReportingCorporation={x.investmentBrokerNotifiedOfBecomingNetPositionReportingCorporation}"

private def allBrokerSubjectFacts : List BrokerSubjectFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.map fun b2 =>
        ⟨b0, b1, b2⟩

private def renderBrokerSubjectFacts (x : BrokerSubjectFacts) : String :=
  s!"isInvestmentBroker={x.isInvestmentBroker}, entrustedShortSaleByCorporation={x.entrustedShortSaleByCorporation}, entrustedBorrowedShortSaleByCorporation={x.entrustedBorrowedShortSaleByCorporation}"

private def allBrokerVerificationFacts : List BrokerVerificationFacts :=
  boolValues.flatMap fun b0 =>
    boolValues.flatMap fun b1 =>
      boolValues.flatMap fun b2 =>
        boolValues.map fun b3 =>
          ⟨b0, b1, b2, b3⟩

private def renderBrokerVerificationFacts (x : BrokerVerificationFacts) : String :=
  s!"checkedWhetherCorporationImplementedDecreeMeasures={x.checkedWhetherCorporationImplementedDecreeMeasures}, verifiedEveryTwelveMonths={x.verifiedEveryTwelveMonths}, verificationResultSubmittedToFssGovernor={x.verificationResultSubmittedToFssGovernor}, resultSubmittedWithinOneMonthAfterVerification={x.resultSubmittedWithinOneMonthAfterVerification}"

private def cases_decreeListedSecurity : List (Bool) :=
  boolValues.map fun listedShareCertificate =>
    listedShareCertificate

private def cmp_decreeListedSecurity : Comparison :=
  compareInputs "decreeListedSecurity" true cases_decreeListedSecurity
    (fun listedShareCertificate => KR.Act_010513.Art_180_6.decreeListedSecurity listedShareCertificate)
    (fun listedShareCertificate => KR.Act_010513.Art_180_6.Alt.decreeListedSecurity listedShareCertificate)
    (fun listedShareCertificate => s!"listedShareCertificate={listedShareCertificate}")

#eval reportComparison cmp_decreeListedSecurity

private def cases_corporateMeasuresRequired : List (CorporationSubjectFacts) :=
  allCorporationSubjectFacts.map fun f =>
    f

private def cmp_corporateMeasuresRequired : Comparison :=
  compareInputs "corporateMeasuresRequired" true cases_corporateMeasuresRequired
    (fun f => KR.Act_010513.Art_180_6.corporateMeasuresRequired f)
    (fun f => KR.Act_010513.Art_180_6.Alt.corporateMeasuresRequired f)
    (fun f => s!"f=({renderCorporationSubjectFacts f})")

#eval reportComparison cmp_corporateMeasuresRequired

private def cases_corporateCategoryOne : List (CategoryFacts) :=
  allCategoryFacts.map fun f =>
    f

private def cmp_corporateCategoryOne : Comparison :=
  compareInputs "corporateCategoryOne" true cases_corporateCategoryOne
    (fun f => KR.Act_010513.Art_180_6.corporateCategoryOne f)
    (fun f => KR.Act_010513.Art_180_6.Alt.corporateCategoryOne f)
    (fun f => s!"f=({renderCategoryFacts f})")

#eval reportComparison cmp_corporateCategoryOne

private def cases_preTransferExemption : List (CategoryFacts) :=
  allCategoryFacts.map fun f =>
    f

private def cmp_preTransferExemption : Comparison :=
  compareInputs "preTransferExemption" true cases_preTransferExemption
    (fun f => KR.Act_010513.Art_180_6.preTransferExemption f)
    (fun f => KR.Act_010513.Art_180_6.Alt.preTransferExemption f)
    (fun f => s!"f=({renderCategoryFacts f})")

#eval reportComparison cmp_preTransferExemption

private def cases_shortSaleRecordTermAtLeastFiveYears : List (Nat) :=
  ([0,1,2,3,4,5,6,207,208,209] : List Nat).map fun calendarYears =>
    calendarYears

private def cmp_shortSaleRecordTermAtLeastFiveYears : Comparison :=
  compareInputs "shortSaleRecordTermAtLeastFiveYears" false cases_shortSaleRecordTermAtLeastFiveYears
    (fun calendarYears => KR.Act_010513.Art_180_6.shortSaleRecordTermAtLeastFiveYears calendarYears)
    (fun calendarYears => KR.Act_010513.Art_180_6.Alt.shortSaleRecordTermAtLeastFiveYears calendarYears)
    (fun calendarYears => s!"calendarYears={calendarYears}")

#eval reportComparison cmp_shortSaleRecordTermAtLeastFiveYears

private def cases_basicProcedures : List (ProcedureFacts) :=
  allProcedureFacts.map fun f =>
    f

private def cmp_basicProcedures : Comparison :=
  compareInputs "basicProcedures" true cases_basicProcedures
    (fun f => KR.Act_010513.Art_180_6.basicProcedures f)
    (fun f => KR.Act_010513.Art_180_6.Alt.basicProcedures f)
    (fun f => s!"f=({renderProcedureFacts f})")

#eval reportComparison cmp_basicProcedures

private def cases_fullProcedures : List (ProcedureFacts) :=
  allProcedureFacts.map fun f =>
    f

private def cmp_fullProcedures : Comparison :=
  compareInputs "fullProcedures" true cases_fullProcedures
    (fun f => KR.Act_010513.Art_180_6.fullProcedures f)
    (fun f => KR.Act_010513.Art_180_6.Alt.fullProcedures f)
    (fun f => s!"f=({renderProcedureFacts f})")

#eval reportComparison cmp_fullProcedures

private def cases_systemRequirements : List (SystemFacts) :=
  allSystemFacts.map fun f =>
    f

private def cmp_systemRequirements : Comparison :=
  compareInputs "systemRequirements" true cases_systemRequirements
    (fun f => KR.Act_010513.Art_180_6.systemRequirements f)
    (fun f => KR.Act_010513.Art_180_6.Alt.systemRequirements f)
    (fun f => s!"f=({renderSystemFacts f})")

#eval reportComparison cmp_systemRequirements

private def cases_verificationRequestSatisfied : List (VerificationRequestFacts) :=
  allVerificationRequestFacts.map fun f =>
    f

private def cmp_verificationRequestSatisfied : Comparison :=
  compareInputs "verificationRequestSatisfied" true cases_verificationRequestSatisfied
    (fun f => KR.Act_010513.Art_180_6.verificationRequestSatisfied f)
    (fun f => KR.Act_010513.Art_180_6.Alt.verificationRequestSatisfied f)
    (fun f => s!"f=({renderVerificationRequestFacts f})")

#eval reportComparison cmp_verificationRequestSatisfied

private def cases_withinNextTwoBusinessDays : List (Nat) :=
  ([0,1,2,3] : List Nat).map fun elapsedBusinessDays =>
    elapsedBusinessDays

private def cmp_withinNextTwoBusinessDays : Comparison :=
  compareInputs "withinNextTwoBusinessDays" false cases_withinNextTwoBusinessDays
    (fun elapsedBusinessDays => KR.Act_010513.Art_180_6.withinNextTwoBusinessDays elapsedBusinessDays)
    (fun elapsedBusinessDays => KR.Act_010513.Art_180_6.Alt.withinNextTwoBusinessDays elapsedBusinessDays)
    (fun elapsedBusinessDays => s!"elapsedBusinessDays={elapsedBusinessDays}")

#eval reportComparison cmp_withinNextTwoBusinessDays

private def cases_dailySubmissionRequirements : List (DailySubmissionFacts) :=
  allDailySubmissionFacts.map fun f =>
    f

private def cmp_dailySubmissionRequirements : Comparison :=
  compareInputs "dailySubmissionRequirements" true cases_dailySubmissionRequirements
    (fun f => KR.Act_010513.Art_180_6.dailySubmissionRequirements f)
    (fun f => KR.Act_010513.Art_180_6.Alt.dailySubmissionRequirements f)
    (fun f => s!"f=({renderDailySubmissionFacts f})")

#eval reportComparison cmp_dailySubmissionRequirements

private def cases_reporterNotificationSatisfied : List (ReporterNotificationFacts) :=
  allReporterNotificationFacts.map fun f =>
    f

private def cmp_reporterNotificationSatisfied : Comparison :=
  compareInputs "reporterNotificationSatisfied" true cases_reporterNotificationSatisfied
    (fun f => KR.Act_010513.Art_180_6.reporterNotificationSatisfied f)
    (fun f => KR.Act_010513.Art_180_6.Alt.reporterNotificationSatisfied f)
    (fun f => s!"f=({renderReporterNotificationFacts f})")

#eval reportComparison cmp_reporterNotificationSatisfied

private def cases_categoryOneMeasures : List (CategoryFacts × ProcedureFacts × SystemFacts × VerificationRequestFacts × DailySubmissionFacts × ReporterNotificationFacts) :=
  (flipVectors 26).map fun v =>
    (⟨v[0]!, v[1]!, v[2]!, v[3]!, v[4]!⟩, ⟨v[5]!, v[6]!, v[7]!, v[8]!, v[9]!, v[10]!, v[11]!, v[12]!⟩, ⟨v[13]!, v[14]!, v[15]!, v[16]!⟩, ⟨v[17]!, v[18]!⟩, ⟨v[19]!, v[20]!, v[21]!, v[22]!, v[23]!⟩, ⟨v[24]!, v[25]!⟩)

private def cmp_categoryOneMeasures : Comparison :=
  compareInputs "categoryOneMeasures" false cases_categoryOneMeasures
    (fun (f, p, sys, request, daily, reporter) => KR.Act_010513.Art_180_6.categoryOneMeasures f p sys request daily reporter)
    (fun (f, p, sys, request, daily, reporter) => KR.Act_010513.Art_180_6.Alt.categoryOneMeasures f p sys request daily reporter)
    (fun (f, p, sys, request, daily, reporter) => s!"f=({renderCategoryFacts f}), p=({renderProcedureFacts p}), sys=({renderSystemFacts sys}), request=({renderVerificationRequestFacts request}), daily=({renderDailySubmissionFacts daily}), reporter=({renderReporterNotificationFacts reporter})")

#eval reportComparison cmp_categoryOneMeasures

private def cases_categoryTwoMeasures : List (CategoryFacts × ProcedureFacts × VerificationRequestFacts) :=
  allCategoryFacts.flatMap fun f =>
    allProcedureFacts.flatMap fun p =>
      allVerificationRequestFacts.map fun request =>
        (f, p, request)

private def cmp_categoryTwoMeasures : Comparison :=
  compareInputs "categoryTwoMeasures" true cases_categoryTwoMeasures
    (fun (f, p, request) => KR.Act_010513.Art_180_6.categoryTwoMeasures f p request)
    (fun (f, p, request) => KR.Act_010513.Art_180_6.Alt.categoryTwoMeasures f p request)
    (fun (f, p, request) => s!"f=({renderCategoryFacts f}), p=({renderProcedureFacts p}), request=({renderVerificationRequestFacts request})")

#eval reportComparison cmp_categoryTwoMeasures

private def cases_decreeCorporateMeasures : List (CategoryFacts × ProcedureFacts × SystemFacts × VerificationRequestFacts × DailySubmissionFacts × ReporterNotificationFacts) :=
  (flipVectors 26).map fun v =>
    (⟨v[0]!, v[1]!, v[2]!, v[3]!, v[4]!⟩, ⟨v[5]!, v[6]!, v[7]!, v[8]!, v[9]!, v[10]!, v[11]!, v[12]!⟩, ⟨v[13]!, v[14]!, v[15]!, v[16]!⟩, ⟨v[17]!, v[18]!⟩, ⟨v[19]!, v[20]!, v[21]!, v[22]!, v[23]!⟩, ⟨v[24]!, v[25]!⟩)

private def cmp_decreeCorporateMeasures : Comparison :=
  compareInputs "decreeCorporateMeasures" false cases_decreeCorporateMeasures
    (fun (f, p, sys, request, daily, reporter) => KR.Act_010513.Art_180_6.decreeCorporateMeasures f p sys request daily reporter)
    (fun (f, p, sys, request, daily, reporter) => KR.Act_010513.Art_180_6.Alt.decreeCorporateMeasures f p sys request daily reporter)
    (fun (f, p, sys, request, daily, reporter) => s!"f=({renderCategoryFacts f}), p=({renderProcedureFacts p}), sys=({renderSystemFacts sys}), request=({renderVerificationRequestFacts request}), daily=({renderDailySubmissionFacts daily}), reporter=({renderReporterNotificationFacts reporter})")

#eval reportComparison cmp_decreeCorporateMeasures

private def cases_corporateDecreeMeasuresDutySatisfied : List (CorporationSubjectFacts × CategoryFacts × ProcedureFacts × SystemFacts × VerificationRequestFacts × DailySubmissionFacts × ReporterNotificationFacts) :=
  (flipVectors 29).map fun v =>
    (⟨v[0]!, v[1]!, v[2]!⟩, ⟨v[3]!, v[4]!, v[5]!, v[6]!, v[7]!⟩, ⟨v[8]!, v[9]!, v[10]!, v[11]!, v[12]!, v[13]!, v[14]!, v[15]!⟩, ⟨v[16]!, v[17]!, v[18]!, v[19]!⟩, ⟨v[20]!, v[21]!⟩, ⟨v[22]!, v[23]!, v[24]!, v[25]!, v[26]!⟩, ⟨v[27]!, v[28]!⟩)

private def cmp_corporateDecreeMeasuresDutySatisfied : Comparison :=
  compareInputs "corporateDecreeMeasuresDutySatisfied" false cases_corporateDecreeMeasuresDutySatisfied
    (fun (subject, f, p, sys, request, daily, reporter) => KR.Act_010513.Art_180_6.corporateDecreeMeasuresDutySatisfied subject f p sys request daily reporter)
    (fun (subject, f, p, sys, request, daily, reporter) => KR.Act_010513.Art_180_6.Alt.corporateDecreeMeasuresDutySatisfied subject f p sys request daily reporter)
    (fun (subject, f, p, sys, request, daily, reporter) => s!"subject=({renderCorporationSubjectFacts subject}), f=({renderCategoryFacts f}), p=({renderProcedureFacts p}), sys=({renderSystemFacts sys}), request=({renderVerificationRequestFacts request}), daily=({renderDailySubmissionFacts daily}), reporter=({renderReporterNotificationFacts reporter})")

#eval reportComparison cmp_corporateDecreeMeasuresDutySatisfied

private def cases_brokerMeasuresRequired : List (BrokerSubjectFacts) :=
  allBrokerSubjectFacts.map fun f =>
    f

private def cmp_brokerMeasuresRequired : Comparison :=
  compareInputs "brokerMeasuresRequired" true cases_brokerMeasuresRequired
    (fun f => KR.Act_010513.Art_180_6.brokerMeasuresRequired f)
    (fun f => KR.Act_010513.Art_180_6.Alt.brokerMeasuresRequired f)
    (fun f => s!"f=({renderBrokerSubjectFacts f})")

#eval reportComparison cmp_brokerMeasuresRequired

private def cases_brokerVerificationRequired : List (BrokerSubjectFacts) :=
  allBrokerSubjectFacts.map fun f =>
    f

private def cmp_brokerVerificationRequired : Comparison :=
  compareInputs "brokerVerificationRequired" true cases_brokerVerificationRequired
    (fun f => KR.Act_010513.Art_180_6.brokerVerificationRequired f)
    (fun f => KR.Act_010513.Art_180_6.Alt.brokerVerificationRequired f)
    (fun f => s!"f=({renderBrokerSubjectFacts f})")

#eval reportComparison cmp_brokerVerificationRequired

private def cases_verificationCycleIsTwelveMonths : List (Nat) :=
  ([0,1,2,3,5,6,7,11,12,13,179,180,181] : List Nat).map fun calendarMonths =>
    calendarMonths

private def cmp_verificationCycleIsTwelveMonths : Comparison :=
  compareInputs "verificationCycleIsTwelveMonths" false cases_verificationCycleIsTwelveMonths
    (fun calendarMonths => KR.Act_010513.Art_180_6.verificationCycleIsTwelveMonths calendarMonths)
    (fun calendarMonths => KR.Act_010513.Art_180_6.Alt.verificationCycleIsTwelveMonths calendarMonths)
    (fun calendarMonths => s!"calendarMonths={calendarMonths}")

#eval reportComparison cmp_verificationCycleIsTwelveMonths

private def cases_resultSubmissionWithinOneMonth : List (Nat) :=
  ([0,1,2,3,5,6,7,11,12,13,179,180,181] : List Nat).map fun calendarMonthsRoundedUp =>
    calendarMonthsRoundedUp

private def cmp_resultSubmissionWithinOneMonth : Comparison :=
  compareInputs "resultSubmissionWithinOneMonth" false cases_resultSubmissionWithinOneMonth
    (fun calendarMonthsRoundedUp => KR.Act_010513.Art_180_6.resultSubmissionWithinOneMonth calendarMonthsRoundedUp)
    (fun calendarMonthsRoundedUp => KR.Act_010513.Art_180_6.Alt.resultSubmissionWithinOneMonth calendarMonthsRoundedUp)
    (fun calendarMonthsRoundedUp => s!"calendarMonthsRoundedUp={calendarMonthsRoundedUp}")

#eval reportComparison cmp_resultSubmissionWithinOneMonth

private def cases_brokerVerificationRequirements : List (BrokerVerificationFacts) :=
  allBrokerVerificationFacts.map fun f =>
    f

private def cmp_brokerVerificationRequirements : Comparison :=
  compareInputs "brokerVerificationRequirements" true cases_brokerVerificationRequirements
    (fun f => KR.Act_010513.Art_180_6.brokerVerificationRequirements f)
    (fun f => KR.Act_010513.Art_180_6.Alt.brokerVerificationRequirements f)
    (fun f => s!"f=({renderBrokerVerificationFacts f})")

#eval reportComparison cmp_brokerVerificationRequirements

private def cases_brokerDecreeVerificationDutySatisfied : List (BrokerSubjectFacts × BrokerVerificationFacts) :=
  allBrokerSubjectFacts.flatMap fun subject =>
    allBrokerVerificationFacts.map fun f =>
      (subject, f)

private def cmp_brokerDecreeVerificationDutySatisfied : Comparison :=
  compareInputs "brokerDecreeVerificationDutySatisfied" true cases_brokerDecreeVerificationDutySatisfied
    (fun (subject, f) => KR.Act_010513.Art_180_6.brokerDecreeVerificationDutySatisfied subject f)
    (fun (subject, f) => KR.Act_010513.Art_180_6.Alt.brokerDecreeVerificationDutySatisfied subject f)
    (fun (subject, f) => s!"subject=({renderBrokerSubjectFacts subject}), f=({renderBrokerVerificationFacts f})")

#eval reportComparison cmp_brokerDecreeVerificationDutySatisfied

private def comparisons : List Comparison := [cmp_decreeListedSecurity, cmp_corporateMeasuresRequired, cmp_corporateCategoryOne, cmp_preTransferExemption, cmp_shortSaleRecordTermAtLeastFiveYears, cmp_basicProcedures, cmp_fullProcedures, cmp_systemRequirements, cmp_verificationRequestSatisfied, cmp_withinNextTwoBusinessDays, cmp_dailySubmissionRequirements, cmp_reporterNotificationSatisfied, cmp_categoryOneMeasures, cmp_categoryTwoMeasures, cmp_decreeCorporateMeasures, cmp_corporateDecreeMeasuresDutySatisfied, cmp_brokerMeasuresRequired, cmp_brokerVerificationRequired, cmp_verificationCycleIsTwelveMonths, cmp_resultSubmissionWithinOneMonth, cmp_brokerVerificationRequirements, cmp_brokerDecreeVerificationDutySatisfied]

#eval IO.println s!"CMP_TOTAL functions=22 compared={comparisons.length} skipped=0 with_diff={(comparisons.filter fun r => r.diff != 0).length}"

end KR.Act_010513.Art_180_6.Cmp
