import WolframPhysicsProofs.CompletionTheory

/-!
# Effective causal invariance, Technical Introduction 5.20

The first completion gives confluence even though A can expand forever. The
second example has a different obstruction when the start is AA instead of AAA.
-/

namespace WolframPhysics

open Relation

inductive BinaryLetter
  | A | B
  deriving DecidableEq

def expansion : StringSystem BinaryLetter := ⟨[([.A], [.A, .A]), ([.A], [.B])]⟩

def expansionCompleted : StringSystem BinaryLetter :=
  ⟨[([.A], [.A, .A]), ([.A], [.B]), ([.B], [.A, .A])]⟩

theorem length_mono_of_rules {σ : Type*} [DecidableEq σ] (S : StringSystem σ)
    (hr : ∀ p ∈ S.rules, p.1.length ≤ p.2.length) {x y : List σ}
    (h : ReflTransGen S.Step x y) : x.length ≤ y.length := by
  induction h with
  | refl => exact Nat.le_refl _
  | tail _ h ih =>
    obtain ⟨l, r, u, v, hm, rfl, rfl⟩ := S.step_iff_exists_split.mp h
    apply Nat.le_trans ih
    simp only [List.length_append]
    exact Nat.add_le_add_right (Nat.add_le_add_left (hr (l, r) hm) _) _

theorem expansion_unresolved : ¬ Join (ReflTransGen expansion.Step) [.B] [.A, .A] := by
  rintro ⟨w, hb, ha⟩
  have hn := expansion.normalForm_of_successors_eq_nil (s := [.B]) (by decide +kernel)
  have hl := length_mono_of_rules expansion (by decide +kernel) ha
  rw [← hn.eq_of_reflTransGen hb] at hl
  exact absurd hl (by decide +kernel)

theorem expansion_not_branchPairCausalInvariant : ¬ expansion.BranchPairCausalInvariant [.A] :=
  fun h => expansion_unresolved (h .refl (by decide +kernel) (by decide +kernel))

/-- Each letter expands to AA. Thus even a word containing only Bs can grow. -/
theorem expansionCompleted_double (s : List BinaryLetter) :
    ReflTransGen expansionCompleted.Step s (List.replicate (2 * s.length) .A) := by
  induction s with
  | nil => exact .refl
  | cons x xs ih =>
    have h : expansionCompleted.Step [x] [.A, .A] := by cases x <;> decide +kernel
    rw [List.length_cons, Nat.mul_succ, Nat.add_succ, List.replicate_succ, List.replicate_succ]
    exact ReflTransGen.head (expansionCompleted.step_context h [] xs)
      (by simpa only [List.append_nil, List.cons_append, List.nil_append] using
        expansionCompleted.reflTransGen_context ih [.A, .A] [])

/-- A positive block of As can grow by any prescribed number of letters. -/
theorem expansionCompleted_grow (n k : ℕ) :
    ReflTransGen expansionCompleted.Step (List.replicate (n + 1) .A)
      (List.replicate (n + 1 + k) .A) := by
  induction k with
  | zero => exact .refl
  | succ k ih =>
    apply ih.tail
    rw [← Nat.add_assoc, Nat.add_right_comm n 1 k, List.replicate_succ (n := n + k + 1),
      List.replicate_succ]
    exact expansionCompleted.step_context (a := [.A]) (b := [.A, .A])
      (by decide +kernel) [] (List.replicate (n + k) .A)

theorem expansionCompleted_cofinal {s : List BinaryLetter} (hs : s ≠ []) (k : ℕ) :
    ReflTransGen expansionCompleted.Step s (List.replicate (2 * s.length + k) .A) := by
  cases s with
  | nil => exact False.elim (hs rfl)
  | cons x xs =>
    apply (expansionCompleted_double _).trans
    rw [List.length_cons, Nat.mul_succ]
    exact expansionCompleted_grow (2 * xs.length + 1) k

/-- Two nonempty descendants of lengths m and n both reach a block of 2m + 2n As.
The empty string is isolated. -/
theorem expansionCompleted_confluent : Confluent expansionCompleted.Step := by
  intro a b c hb hc
  by_cases ha : a = []
  · subst a
    have hn := expansionCompleted.normalForm_of_successors_eq_nil (s := []) (by decide +kernel)
    exact ⟨b, .refl, (hn.eq_of_reflTransGen hc) ▸ hb⟩
  have ne {s} (h : ReflTransGen expansionCompleted.Step a s) : s ≠ [] :=
    List.ne_nil_of_length_pos (Nat.lt_of_lt_of_le (List.length_pos_of_ne_nil ha)
      (length_mono_of_rules expansionCompleted (by decide +kernel) h))
  refine ⟨_, expansionCompleted_cofinal (ne hb) (2 * c.length), ?_⟩
  rw [Nat.add_comm (2 * b.length)]
  exact expansionCompleted_cofinal (ne hc) (2 * b.length)

/-- The single new rule resolves the branch pair, preserves all equations and
makes the system confluent on every binary word.
Settles: CompletionAddsBToAA (1), CompletionsCanMakeCausalInvariant (1), CompletionDefinition (3) -/
theorem completionAddsBToAA :
    ¬ Join (ReflTransGen expansion.Step) [.B] [.A, .A] ∧
    ¬ expansion.BranchPairCausalInvariant [.A] ∧
    expansionCompleted.TotalBranchPairCausalInvariant ∧ Confluent expansionCompleted.Step ∧
    EqvGen expansionCompleted.Step = EqvGen expansion.Step :=
  ⟨expansion_unresolved, expansion_not_branchPairCausalInvariant,
    expansionCompleted_confluent.locallyConfluent, expansionCompleted_confluent,
    (expansion.complete_peak (a := [.A]) (b := [.B]) (c := [.A, .A])
      (.single (by decide +kernel)) (.single (by decide +kernel))).2⟩

/-! ## The two additions proposed for the start AAA -/

def twoRuleCompletion : StringSystem BinaryLetter :=
  ⟨[([.A, .A], [.A, .A, .B]), ([.A, .A], [.B]),
    ([.A, .B], [.A, .A, .A, .B]), ([.B, .A], [.A, .B])]⟩

/-- Every right side contains B. A step producing just B must have empty
context and must use the rule AA to B. -/
theorem twoRuleCompletion_predecessor {x y : List BinaryLetter}
    (h : twoRuleCompletion.Step x y) :
    BinaryLetter.B ∈ y ∧ (y = [.B] → x = [.A, .A]) := by
  obtain ⟨l, r, u, v, hm, rfl, rfl⟩ := twoRuleCompletion.step_iff_exists_split.mp h
  have hr : BinaryLetter.B ∈ r ∧ (r = [.B] → l = [.A, .A]) := by
    have allRules : ∀ p ∈ twoRuleCompletion.rules,
        BinaryLetter.B ∈ p.2 ∧ (p.2 = [.B] → p.1 = [.A, .A]) := by decide +kernel
    exact allRules (l, r) hm
  refine ⟨List.mem_append.mpr (.inl (List.mem_append.mpr (.inr hr.1))), ?_⟩
  have hn : r ≠ [] := List.ne_nil_of_mem hr.1
  simp only [List.append_eq_singleton_iff, List.append_eq_nil_iff, hn,
    and_false, false_and, false_or, or_false]
  rintro ⟨⟨rfl, he⟩, rfl⟩
  simpa using hr.2 he

/-- The start AA disproves total branch-pair causal invariance. This leaves
the different question about states reachable from AAA open.
Settles: TwoRuleCompletionFromAAA (2) -/
theorem twoRuleCompletion_not_total : ¬ twoRuleCompletion.TotalBranchPairCausalInvariant := by
  intro h
  obtain ⟨z, hb, ha⟩ := h (show twoRuleCompletion.Step [.A, .A] [.B] by decide +kernel)
    (show twoRuleCompletion.Step [.A, .A] [.A, .A, .B] by decide +kernel)
  have hn := twoRuleCompletion.normalForm_of_successors_eq_nil (s := [.B]) (by decide +kernel)
  obtain rfl := hn.eq_of_reflTransGen hb
  rcases ha.cases_tail with he | ⟨x, hx, hxb⟩
  · cases he
  have he := (twoRuleCompletion_predecessor hxb).2 rfl
  subst x
  rcases hx.cases_tail with he | ⟨_, _, hstep⟩
  · cases he
  · exact absurd (twoRuleCompletion_predecessor hstep).1 (by decide +kernel)

end WolframPhysics
