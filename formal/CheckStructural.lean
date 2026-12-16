import WolframPhysicsProofs

/-! Every function a `decide` proof of WolframPhysicsProofs evaluates must be structurally
recursive, so that TypeTheory's checker, which reduces as Lean's kernel does, can evaluate it.
From the `Decidable.decide` applications in the proof of every theorem of the library (with the
auxiliary lemmas `decide +kernel` makes), this walks every definition reachable through definition
bodies and reports those that use `WellFounded.fix` and those that cannot be unfolded (opaque
constants and axioms). It also reports how each of the library's own functions compiles.
Run with `lake env lean CheckStructural.lean`. -/

open Lean Elab Command

/-- The `Decidable.decide` applications in an expression. -/
partial def decideApps (e : Expr) (acc : Array Expr) : Array Expr :=
  let acc := if e.isAppOfArity ``Decidable.decide 2 then acc.push e else acc
  match e with
  | .app f a => decideApps a (decideApps f acc)
  | .lam _ t b _ => decideApps b (decideApps t acc)
  | .forallE _ t b _ => decideApps b (decideApps t acc)
  | .letE _ t v b _ => decideApps b (decideApps v (decideApps t acc))
  | .mdata _ b => decideApps b acc
  | .proj _ _ b => decideApps b acc
  | _ => acc

def usesBrecOn (cs : Array Name) : Bool :=
  cs.any fun c => match c with
    | .str _ "brecOn" => true
    | _ => false

elab "#check_decide_structural" : command => do
  let env ← getEnv
  let ours (n : Name) : Bool := (`WolframPhysics).isPrefixOf n
  let mut roots : Array Name := #[]
  for (n, ci) in env.constants.toList do
    if ours n then
      if let .thmInfo _ := ci then roots := roots.push n
  -- the decide applications, following the auxiliary lemmas
  let mut decides : Array Expr := #[]
  let mut users : NameSet := {}
  let mut thmSeen : NameSet := {}
  let mut thmTodo : Array Name := roots
  while !thmTodo.isEmpty do
    let n := thmTodo.back!
    thmTodo := thmTodo.pop
    if thmSeen.contains n then continue
    thmSeen := thmSeen.insert n
    if let some (.thmInfo t) := env.find? n then
      let before := decides.size
      decides := decideApps t.value decides
      if decides.size > before then users := users.insert n
      for c in t.value.getUsedConstants do
        if c.isInternal && ours c then thmTodo := thmTodo.push c
  -- the definitions those applications reach
  let mut seen : NameSet := {}
  let mut todo : Array Name := decides.foldl (fun acc e => acc ++ e.getUsedConstants) #[]
  let mut wf : Array Name := #[]
  let mut blocked : Array Name := #[]
  let mut defs : Nat := 0
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | some (.defnInfo d) =>
      defs := defs + 1
      let cs := d.value.getUsedConstants
      if cs.contains ``WellFounded.fix then wf := wf.push n
      todo := todo ++ cs
    | some (.opaqueInfo _) => blocked := blocked.push n
    | some (.axiomInfo _) => blocked := blocked.push n
    | _ => pure ()
  logInfo m!"theorems with decide: {users.size}; decide applications: {decides.size}; definitions reached: {defs}"
  logInfo m!"well-founded (WellFounded.fix) definitions reached: {wf}"
  logInfo m!"opaque constants and axioms reached: {blocked}"
  -- the library's own functions
  let fns := #[``WolframPhysics.StringSystem.applyEvent, ``WolframPhysics.StringSystem.successors,
    ``WolframPhysics.StringSystem.applyTagged, ``WolframPhysics.StringSystem.runFrom,
    ``WolframPhysics.StringSystem.tag, ``WolframPhysics.StringSystem.run,
    ``WolframPhysics.StringSystem.completeRunB, ``WolframPhysics.StringSystem.causalEdge,
    ``WolframPhysics.StringSystem.enabled, ``WolframPhysics.StringSystem.runsUpTo,
    ``WolframPhysics.StringSystem.terminatesWithin, ``WolframPhysics.StringSystem.reachWithin,
    ``WolframPhysics.StringSystem.splits, ``WolframPhysics.StringSystem.overlapPairs,
    ``WolframPhysics.StringSystem.inclusionPairs, ``WolframPhysics.StringSystem.criticalPairs,
    ``WolframPhysics.systemA, ``WolframPhysics.systemB, ``WolframPhysics.systemA',
    ``WolframPhysics.systemB', ``WolframPhysics.systemFour, ``WolframPhysics.aaaa,
    ``WolframPhysics.leftToRight, ``WolframPhysics.pairsFirst,
    ``WolframPhysics.systemTriangle, ``WolframPhysics.triangleRun,
    ``WolframPhysics.systemACompleted, ``WolframPhysics.systemA'Completed,
    ``WolframPhysics.symBase, ``WolframPhysics.symCompletion, ``WolframPhysics.abc,
    ``WolframPhysics.pairSystem, ``WolframPhysics.cyclic, ``WolframPhysics.ruleSpace22,
    ``WolframPhysics.abStrings, ``WolframPhysics.pairsFirstUsed, ``WolframPhysics.minkowski3,
    ``WolframPhysics.boost3, ``WolframPhysics.StringSystem.lhsLength,
    ``WolframPhysics.StringSystem.rhsLength, ``WolframPhysics.StringSystem.spansDisjointB,
    ``WolframPhysics.systemSort, ``WolframPhysics.bbbaa, ``WolframPhysics.bbbbaaaa,
    ``WolframPhysics.xorLetter, ``WolframPhysics.systemXor, ``WolframPhysics.xorLeftToRight,
    ``WolframPhysics.xorPairsFirst, ``WolframPhysics.systemDeletionAdjacency, ``WolframPhysics.acb,
    ``WolframPhysics.deletionRun, ``WolframPhysics.StringSystem.InfiniteRun.state,
    ``WolframPhysics.systemLeftmostRun, ``WolframPhysics.leftmostTail,
    ``WolframPhysics.leftmostEvent, ``WolframPhysics.leftmostTokens, ``WolframPhysics.leftmostUsed,
    ``WolframPhysics.leftmostRun, ``WolframPhysics.branchingEvent,
    ``WolframPhysics.branchingTokens, ``WolframPhysics.branchingUsed]
  for n in fns do
    match env.find? n with
    | some (.defnInfo d) =>
      let cs := d.value.getUsedConstants
      let kind := if cs.contains ``WellFounded.fix then "WELL-FOUNDED"
        else if usesBrecOn cs then "structural (brecOn)" else "not recursive"
      logInfo m!"{n}: {kind}, reached by decide: {seen.contains n}"
    | _ => logInfo m!"{n}: not a definition"

#check_decide_structural
