import WolframPhysicsProofs.Refutations

/-!
# Rule classes and rule spaces

Three claims about whole classes of rules.

* The Technical Introduction 8.22 runs every inequivalent `2 → 2` rule over `A` and `B` at once, a
  rule-space multiway system, and says it "is causal invariant". On strings of length 4 every
  branch pair resolves, yet from `BBAB` the system reaches the two normal forms `BBBA` and `BBBB`,
  and its complete runs there have one and two events: locally confluent, not confluent, not graph
  causal invariant. The six rules are read from the page's figure; the text gives them only as an
  image, with the code `EnumerateSubstitutionSystemRules[{2 -> 2}, 2]`.
* The Technical Introduction 5.4 says that of the 14 inequivalent rules with two rules `1 → 1` over
  three letters "all but two are totally causal invariant", the exceptions being "the cyclic rule,
  and also the rule {A -> B, A -> C}". Only `{A → B, A → C}` fails: `pairSystem_total_iff` decides
  all 81 ordered pairs of rules, and the failing ones are exactly the renamings of `{A → B, A → C}`.
  The cyclic rule `{A → B, B → A}` is totally causal invariant and confluent.
* Wolfram's 2020 announcement says the rulial multiway system "is basically guaranteed to have
  causal invariance (basically because if there's a rule that does something, there's always
  another rule somewhere that can undo it)". Under the branch-pair reading this is true: a
  relation that is its own converse is confluent (`confluent_of_symm`), and so is every string
  system whose rules are closed under inversion (`StringSystem.confluent_of_inverse_mem`).
-/

namespace WolframPhysics

open Relation StringSystem

/-! ## Rules closed under inversion -/

/-- A relation that is its own converse is confluent: any two reducts of one object reach each
other. Wolfram, The Concept of the Ruliad (2021): "since the ruliad contains paths corresponding to
all possible rules, it's basically inevitable that it will contain what's needed to "undo" whatever
divergence occurs".
Settles: RuliadCausalInvarianceFromInverseRules (1) -/
theorem confluent_of_symm {α : Type*} {r : α → α → Prop} (h : ∀ a b, r a b → r b a) :
    Confluent r := by
  intro a b c hab hac
  have hba : ReflTransGen r b a := by
    induction hab with
    | refl => exact ReflTransGen.refl
    | tail _ hbc ih => exact ReflTransGen.head (h _ _ hbc) ih
  exact ⟨c, hba.trans hac, ReflTransGen.refl⟩

/-- A string system whose rules are closed under inversion, with every rule `l → r` also `r → l`,
is confluent from every string: a step is undone by the inverse rule at the same place. Wolfram,
Finally We May Have a Path to the Fundamental Theory of Physics (2020): the rulial multiway system
"is basically guaranteed to have causal invariance (basically because if there's a rule that does
something, there's always another rule somewhere that can undo it)"; true in the branch-pair
reading, even as confluence.
Settles: RulialMultiwaySystemIsCausalInvariant (1) -/
theorem StringSystem.confluent_of_inverse_mem {σ : Type*} [DecidableEq σ] (S : StringSystem σ)
    (h : ∀ ρ ∈ S.rules, (ρ.2, ρ.1) ∈ S.rules) : Confluent S.Step :=
  confluent_of_symm fun _ _ hab => by
    obtain ⟨l, r, u, v, hm, rfl, rfl⟩ := S.step_iff_exists_split.mp hab
    exact S.step_iff_exists_split.mpr ⟨r, l, u, v, h (l, r) hm, rfl, rfl⟩

/-! ## Two rules `1 → 1` over three letters -/

/-- The three letters `A`, `B` and `C`. -/
def abc : List Letter := [.A, .B, .C]

/-- The system of two rules `x → y` and `z → w`. -/
def pairSystem (x y z w : Letter) : StringSystem Letter := ⟨[([x], [y]), ([z], [w])]⟩

/-- When the two rules rewrite different letters, or one of them changes nothing, or both give the
same letter, every critical pair joins within one step. -/
theorem pairSystem_check : ∀ x ∈ abc, ∀ y ∈ abc, ∀ z ∈ abc, ∀ w ∈ abc,
    ¬ (x = z ∧ y ≠ x ∧ w ≠ x ∧ y ≠ w) →
    ∀ p ∈ (pairSystem x y z w).criticalPairs,
      ∃ t ∈ (pairSystem x y z w).reachWithin 1 p.1, t ∈ (pairSystem x y z w).reachWithin 1 p.2 := by
  decide +kernel

/-- When the two rules turn one letter `x` into two other letters `y` and `w`, these are distinct
normal forms one step from `x`. -/
theorem pairSystem_fork : ∀ x ∈ abc, ∀ y ∈ abc, ∀ z ∈ abc, ∀ w ∈ abc,
    (x = z ∧ y ≠ x ∧ w ≠ x ∧ y ≠ w) →
    (pairSystem x y z w).Step [x] [y] ∧ (pairSystem x y z w).Step [x] [w] ∧
      (pairSystem x y z w).successors [y] = [] ∧ (pairSystem x y z w).successors [w] = [] ∧
      [y] ≠ [w] := by
  decide +kernel

/-- Of the 81 ordered pairs of rules `x → y`, `z → w` over three letters, exactly those that turn
one letter into two other letters fail total causal invariance: up to renaming the letters and
ordering the rules, only `{A → B, A → C}`. Wolfram, Technical Introduction 5.4: "Among the 14
inequivalent 3: 1->1, 1->1 rules, all but two are totally causal invariant. The exceptions are the
cyclic rule, and also the rule {A -> B, A -> C}"; the cyclic rule is not an exception
(`cyclic_totalBranchPairCausalInvariant`).
Settles: ThreeLetterRuleClassExceptions (1) -/
theorem pairSystem_total_iff {x y z w : Letter} (hx : x ∈ abc) (hy : y ∈ abc) (hz : z ∈ abc)
    (hw : w ∈ abc) :
    (pairSystem x y z w).TotalBranchPairCausalInvariant ↔ ¬ (x = z ∧ y ≠ x ∧ w ≠ x ∧ y ≠ w) := by
  constructor
  · intro h hfork
    obtain ⟨h₁, h₂, n₁, n₂, hne⟩ := pairSystem_fork x hx y hy z hz w hw hfork
    exact (pairSystem x y z w).not_locallyConfluentFrom_of_normalForms h₁ h₂ n₁ n₂ hne
      (LocallyConfluent.locallyConfluentFrom h [x])
  · intro hgood
    exact (pairSystem x y z w).totalBranchPairCausalInvariant_of_check 1
      (pairSystem_check x hx y hy z hz w hw hgood)

/-- The cyclic rule `{A → B, B → A}`. -/
def cyclic : StringSystem Letter := ⟨[([.A], [.B]), ([.B], [.A])]⟩

/-- The cyclic rule has no critical pairs, its two left-hand sides being different letters, so it
resolves every branch pair from every string. -/
theorem cyclic_totalBranchPairCausalInvariant : cyclic.TotalBranchPairCausalInvariant :=
  cyclic.totalBranchPairCausalInvariant_of_check 0 (by decide +kernel)

/-- The cyclic rule is confluent from every string: its rules are closed under inversion. -/
theorem cyclic_confluent : Confluent cyclic.Step :=
  cyclic.confluent_of_inverse_mem (by decide +kernel)

/-- The cyclic rule is no exception: it is totally causal invariant in the branch-pair reading and
even confluent, while `{A → B, A → C}` (System A) is not.
Settles: ThreeLetterRuleClassExceptions (1) -/
theorem cyclic_not_exception :
    cyclic.TotalBranchPairCausalInvariant ∧ Confluent cyclic.Step ∧
      ¬ systemA.TotalBranchPairCausalInvariant :=
  ⟨cyclic_totalBranchPairCausalInvariant, cyclic_confluent,
    fun h => systemA_not_branchPairCausalInvariant (LocallyConfluent.locallyConfluentFrom h [.A])⟩

/-! ## The rule space of the Technical Introduction 8.22 -/

/-- The six inequivalent `2 → 2` rules over `A` and `B` of the Technical Introduction 8.22, run
together: `AA → AA`, `AA → AB`, `AA → BB`, `AB → AA`, `AB → AB` and `AB → BA`. The page gives them
only as an image, made by the code
`Flatten[ResourceFunction["EnumerateSubstitutionSystemRules"][{2 -> 2}, 2]]`; this list is read
from that image. -/
def ruleSpace22 : StringSystem Letter :=
  ⟨[([.A, .A], [.A, .A]), ([.A, .A], [.A, .B]), ([.A, .A], [.B, .B]),
    ([.A, .B], [.A, .A]), ([.A, .B], [.A, .B]), ([.A, .B], [.B, .A])]⟩

/-- The strings of length `n` over `A` and `B`. -/
def abStrings : ℕ → List (List Letter)
  | 0 => [[]]
  | n + 1 => (abStrings n).flatMap fun s => [.A :: s, .B :: s]

theorem mem_abStrings {n : ℕ} {s : List Letter} (hs : s.length = n)
    (hab : ∀ x ∈ s, x = .A ∨ x = .B) : s ∈ abStrings n := by
  induction s generalizing n with
  | nil =>
    subst hs
    simp [abStrings]
  | cons x s ih =>
    subst hs
    simp only [List.length_cons, abStrings, List.mem_flatMap]
    refine ⟨s, ih (n := s.length) rfl fun y hy => hab y (List.mem_cons_of_mem _ hy), ?_⟩
    rcases hab x (by simp) with rfl | rfl <;> simp

/-- Every branch pair of every string of length 4 over `A` and `B` resolves within two steps. -/
theorem ruleSpace22_branchPairCausalInvariant (s : List Letter) (hs : s.length = 4)
    (hab : ∀ x ∈ s, x = .A ∨ x = .B) : ruleSpace22.BranchPairCausalInvariant s :=
  ruleSpace22.locallyConfluentFrom_of_check 2 (mem_abStrings hs hab) (by decide +kernel)
    (by decide +kernel)

/-- `BBAB` reaches the two normal forms `BBBA` (by `AB → BA`) and `BBBB` (by `AB → AA`, then
`AA → BB`). -/
theorem ruleSpace22_not_confluentFrom : ¬ ConfluentFrom ruleSpace22.Step [.B, .B, .A, .B] := by
  intro h
  have h₁ : ReflTransGen ruleSpace22.Step [.B, .B, .A, .B] [.B, .B, .B, .A] :=
    ReflTransGen.single (by decide +kernel)
  have h₂ : ReflTransGen ruleSpace22.Step [.B, .B, .A, .B] [.B, .B, .B, .B] :=
    ReflTransGen.head (show ruleSpace22.Step [.B, .B, .A, .B] [.B, .B, .A, .A] by decide +kernel)
      (ReflTransGen.single (by decide +kernel))
  have n₁ := ruleSpace22.normalForm_of_successors_eq_nil (s := [.B, .B, .B, .A]) (by decide +kernel)
  have n₂ := ruleSpace22.normalForm_of_successors_eq_nil (s := [.B, .B, .B, .B]) (by decide +kernel)
  exact absurd (h.eq_of_normalForm h₁ h₂ n₁ n₂) (by decide +kernel)

/-- The complete run `BBAB → BBBA` has one event, the run `BBAB → BBAA → BBBB` two. -/
theorem ruleSpace22_not_graphCausalInvariant :
    ¬ ruleSpace22.GraphCausalInvariant [.B, .B, .A, .B] :=
  ruleSpace22.not_graphCausalInvariant_of_length_ne (es₁ := [(5, 2)]) (es₂ := [(3, 2), (2, 2)])
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The rule space of the Technical Introduction 8.22 resolves every branch pair of every string of
length 4, and is neither confluent nor graph causal invariant from `BBAB`. Wolfram, Technical
Introduction 8.22: "the rule-space multiway system is causal invariant: given branching even
associated with using different rules, there is always corresponding merging[dash]so the graph of
causal relationships between updating events, even with different rules, is always the same."
True in the branch-pair reading; false as confluence and in the graph reading. Witness: the
string `BBAB`.
Settles: RuleSpaceToyIsCausalInvariant (1), RuleSpaceToyIsCausalInvariant (2), RuleSpaceToyIsCausalInvariant (3), CausalInvarianceMicroscopicReversibility (2), CausalInvarianceBranchesEventuallyConverge (2), SuperpositionBecomesSingleState (2) -/
theorem ruleSpace22_locallyConfluent_not_confluent :
    (∀ s : List Letter, s.length = 4 → (∀ x ∈ s, x = .A ∨ x = .B) →
      ruleSpace22.BranchPairCausalInvariant s) ∧
    ¬ ConfluentFrom ruleSpace22.Step [.B, .B, .A, .B] ∧
    ¬ ruleSpace22.GraphCausalInvariant [.B, .B, .A, .B] :=
  ⟨ruleSpace22_branchPairCausalInvariant, ruleSpace22_not_confluentFrom,
    ruleSpace22_not_graphCausalInvariant⟩

end WolframPhysics
