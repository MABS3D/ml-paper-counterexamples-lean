import Formal
import PaperCounterexamples
import Lean.Util.CollectAxioms

open Lean

/- Reject custom axioms and proof placeholders in both the annotated results
and their local supporting library. Mathlib uses the three foundational
axioms below. Traverse dependencies so a placeholder in a helper cannot hide. -/
run_cmd do
  let environment ← getEnv
  let permitted : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut declarationCount := 0
  let mut publicTheoremCount := 0
  let mut usedAxioms : NameSet := {}
  for (declarationName, declarationInfo) in environment.constants.toList do
    let some moduleIndex := environment.getModuleIdxFor? declarationName | continue
    let moduleName := environment.header.moduleNames[moduleIndex.toNat]!
    unless (`Formal).isPrefixOf moduleName || (`PaperCounterexamples).isPrefixOf moduleName do continue
    if declarationInfo matches .axiomInfo _ then
      throwError "Unexpected local axiom {declarationName}"
    if (`PaperCounterexamples).isPrefixOf declarationName && declarationInfo matches .thmInfo _ then
      publicTheoremCount := publicTheoremCount + 1
    declarationCount := declarationCount + 1
    for axiomName in ← collectAxioms declarationName do
      unless permitted.contains axiomName do
        throwError "Unexpected dependency {axiomName} in {declarationName}"
      usedAxioms := usedAxioms.insert axiomName
  if publicTheoremCount == 0 then throwError "No annotated results found"
  logInfo m!"Checked {declarationCount} local declarations. Annotated namespace contains {publicTheoremCount} theorem declarations. Transitive axioms {usedAxioms.toList}."
