import Formal
import Lean

open Lean

/- Compare elaborated kernel expressions rather than their pretty-printed text.
Bound variables use de Bruijn indices. Erasing only their display names and
metadata keeps quantifiers, binder kinds, constants, universes and arguments.
The six named definitions additionally export their bodies. -/
private partial def eraseBinderNames : Expr → Expr
  | .app function argument => .app (eraseBinderNames function) (eraseBinderNames argument)
  | .forallE _ domain body kind => .forallE .anonymous (eraseBinderNames domain) (eraseBinderNames body) kind
  | .lam _ domain body kind => .lam .anonymous (eraseBinderNames domain) (eraseBinderNames body) kind
  | .letE _ type value body nondependent =>
    .letE .anonymous (eraseBinderNames type) (eraseBinderNames value) (eraseBinderNames body) nondependent
  | .proj structureName index value => .proj structureName index (eraseBinderNames value)
  | .mdata _ value => eraseBinderNames value
  | expression => expression

run_cmd do
  let environment ← getEnv
  let declarations := [
    `Recurrent.DCA.V3.stated_inclusion_false, `Recurrent.DCA.published_B6_counterexample,
    `Recurrent.DCA.corrected_B6, `Recurrent.DCA.rayRisk_minimal, `Recurrent.DCA.appendix_A1_zero_pivot,
    `Recurrent.Anytime.Gaussian.rank_two_gaussian_counterexample, `Recurrent.Reopold.variable_length_derivative,
    `Recurrent.DeltaDistill.Theory.tree_derivative, `Recurrent.DeltaDistill.Theory.conditionalExample_pos,
    `Recurrent.CompleteP.weighted_cancellation, `Recurrent.CompleteP.Width.relu_closed,
    `Recurrent.MultiEpoch.printed_J4_gaussian, `Recurrent.MultiEpoch.printed_J4_bounded,
    `Recurrent.MultiEpoch.bounded_gap_two, `Recurrent.MultiEpoch.bounded_strict_gap,
    `Recurrent.MultiEpoch.bern_bias_not_G3, `Recurrent.MultiEpoch.printed_G9,
    `Recurrent.MultiEpoch.noise_free_false_low_risk, `Recurrent.MultiEpoch.noise_free_false_low_reuse,
    `Recurrent.MultiEpoch.no_uniform_polynomial_lower, `Recurrent.MultiEpoch.printed_K4,
    `Recurrent.DCA.V3.published_v3_counterexample,
    `Recurrent.DCA.V3.target, `Recurrent.DCA.V3.literal, `Recurrent.Anytime.Gaussian.rankTwoSignal,
    `Recurrent.Reopold.sequenceObjective, `Recurrent.DeltaDistill.Theory.bernRoot, `Recurrent.DeltaDistill.Theory.treeKL]
  for declarationName in declarations do
    let some info := environment.find? declarationName | throwError "Missing declaration {declarationName}"
    let fields := [("name", toJson declarationName.toString), ("type", toJson (reprStr (eraseBinderNames info.type)))]
    let fields := match info with
      | .defnInfo definition => ("body", toJson (reprStr (eraseBinderNames definition.value))) :: fields
      | _ => fields
    IO.println (Json.mkObj fields).compress
