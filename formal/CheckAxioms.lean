import WolframPhysicsProofs

/-! The axioms the main theorems rest on: only `propext`, `Classical.choice` and `Quot.sound`
are allowed. Run with `lake env lean CheckAxioms.lean`. -/

#print axioms WolframPhysics.newman
#print axioms WolframPhysics.newman_from
#print axioms WolframPhysics.not_locallyConfluent_imp_confluent
#print axioms WolframPhysics.covBy_not_transitive
#print axioms WolframPhysics.le_iff_of_covBy_iff
#print axioms WolframPhysics.causalOrder_depends_on_updatingOrder
#print axioms WolframPhysics.not_branchPair_imp_graphCausalInvariant
#print axioms WolframPhysics.not_graphCausalInvariant_imp_confluent
#print axioms WolframPhysics.not_confluent_imp_graphCausalInvariant
#print axioms WolframPhysics.not_graphCausalInvariant_iff_branchPair
#print axioms WolframPhysics.not_graphCausalInvariant_unique_normalForm
#print axioms WolframPhysics.not_graphCausalInvariant_branches_merge
#print axioms WolframPhysics.systemA_graphCausalInvariant
#print axioms WolframPhysics.systemA_not_confluentFrom
#print axioms WolframPhysics.systemB_confluentFrom
#print axioms WolframPhysics.systemB_not_graphCausalInvariant
#print axioms WolframPhysics.systemB'_leftToRight_not_transitive
#print axioms WolframPhysics.systemFour_branchPairCausalInvariant
#print axioms WolframPhysics.systemFour_not_confluentFrom
#print axioms WolframPhysics.not_branchPair_imp_confluent
#print axioms WolframPhysics.systemB'_terminating
#print axioms WolframPhysics.systemB'_totalBranchPairCausalInvariant
#print axioms WolframPhysics.systemB'_confluent
#print axioms WolframPhysics.causalOrder_depends_on_updatingOrder_of_total
#print axioms WolframPhysics.not_totalBranchPair_imp_graphCausalInvariant
#print axioms WolframPhysics.StringSystem.step_iff_exists_split
#print axioms WolframPhysics.StringSystem.causalGraph_lt
#print axioms WolframPhysics.StringSystem.reflTransGen_causalGraph_antisymm
#print axioms WolframPhysics.StringSystem.causalOrder
#print axioms WolframPhysics.StringSystem.causalOrder_le_iff_reflTransGen_covBy
