import PaperCounterexamples.Page4GateAudit
import Lean.Util.CollectAxioms

open Lean

/- Verify that the named results exist and depend only on standard axioms.
In particular a proof placeholder would introduce sorryAx and fail here. -/
run_cmd do
  let env ← getEnv
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  for resultName in [
    `PaperCounterexamples.Page4GateAudit.matrixRead_component,
    `PaperCounterexamples.Page4GateAudit.matrixRead_eq_grn3,
    `PaperCounterexamples.Page4GateAudit.oneLayer_eq_literal,
    `PaperCounterexamples.Page4GateAudit.page4CannotRealizeWitness,
    `PaperCounterexamples.Page4GateAudit.rectangularExample,
    `PaperCounterexamples.Page4GateAudit.figure3OrderCanChangeOutput] do
    let some (.thmInfo _) := env.find? resultName | throwError "Missing theorem {resultName}"
    let used ← collectAxioms resultName
    for axiomName in used do
      unless allowed.contains axiomName do throwError "Unexpected axiom {axiomName} in {resultName}"
    logInfo m!"Verified {resultName} with axioms {used}"
