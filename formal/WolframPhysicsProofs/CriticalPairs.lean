import WolframPhysicsProofs.StringRewriting

/-!
# The critical pair lemma for string rewriting

Wolfram's Technical Introduction 5.5 says that "if a rule is going to be totally causal invariant
then there is a certain core set of branch pairs that must resolve, and if all these resolve then
the rule is guaranteed to be totally causal invariant". For string rewriting this is the critical
pair lemma (Knuth and Bendix, Simple Word Problems in Universal Algebras, 1970; Huet, Confluent
Reductions, J. ACM 27(4), 1980), here for strings: a system resolves every branch pair from every
string exactly when it resolves the branch pairs of two left-hand sides that overlap, and those are
finitely many. The Technical Introduction 6.4 makes the same claim for hypergraphs, where it is
open, and false for double-pushout graph rewriting (Plump).

* An overlap: `l₁ = u ++ v` and `l₂ = v ++ w` with `u`, `v` and `w` nonempty, the end of one
  left-hand side the start of the other, a rule with itself at a nonzero shift included. From
  `u ++ v ++ w` it gives the critical pair `(r₁ ++ w, u ++ r₂)`.
* An inclusion: `l₁ = u ++ l₂ ++ w`, two distinct rules or one rule at two positions. From `l₁` it
  gives the critical pair `(r₁, u ++ r₂ ++ w)`.

`criticalPairs` lists them all, `mem_criticalPairs` says that it lists exactly them, and
`totalBranchPairCausalInvariant_iff_criticalPairsJoinable` is the lemma. Two events whose matches do
not overlap commute (`disjoint_steps_join`), and a join survives any context
(`join_context`), so every other branch pair resolves by itself or through a critical pair in a
context. No left-hand side need be nonempty: an empty one is included at every position of every
other left-hand side, and those inclusions are critical pairs too.

`totalBranchPairCausalInvariant_of_check` turns the lemma into a computation: every critical pair
joins within `k` steps, which `decide` evaluates.
-/

namespace WolframPhysics

open Relation

namespace StringSystem

section Splits

variable {σ : Type*}

/-- Every way of writing `l` as `u ++ v`. -/
def splits (l : List σ) : List (List σ × List σ) :=
  (List.range (l.length + 1)).map fun i => (l.take i, l.drop i)

theorem mem_splits {l : List σ} {p : List σ × List σ} : p ∈ splits l ↔ l = p.1 ++ p.2 := by
  unfold splits
  constructor
  · intro h
    obtain ⟨i, -, rfl⟩ := List.mem_map.mp h
    exact (List.take_append_drop i l).symm
  · intro h
    refine List.mem_map.mpr ⟨p.1.length, List.mem_range.mpr ?_, ?_⟩
    · rw [h, List.length_append]
      omega
    · subst h
      simp

end Splits

variable {σ : Type*} [DecidableEq σ] (S : StringSystem σ)

/-! ## Critical pairs -/

/-- The critical pair of an overlap: rule `(l₁, r₁)` matched at the start of `u ++ v ++ w` and rule
`(l₂, r₂)` after `u`, with `l₁ = u ++ v` and `l₂ = v ++ w` and none of the three empty. -/
def OverlapPair (b c : List σ) : Prop :=
  ∃ l₁ r₁ l₂ r₂ u v w : List σ, (l₁, r₁) ∈ S.rules ∧ (l₂, r₂) ∈ S.rules ∧
    u ≠ [] ∧ v ≠ [] ∧ w ≠ [] ∧ l₁ = u ++ v ∧ l₂ = v ++ w ∧ b = r₁ ++ w ∧ c = u ++ r₂

/-- The critical pair of an inclusion: rule `(l₁, r₁)` matched on all of `l₁` and rule `(l₂, r₂)`
inside it, `l₁ = u ++ l₂ ++ w`, two distinct rules or one rule at two positions. -/
def InclusionPair (b c : List σ) : Prop :=
  ∃ l₁ r₁ l₂ r₂ u w : List σ, (l₁, r₁) ∈ S.rules ∧ (l₂, r₂) ∈ S.rules ∧
    l₁ = u ++ l₂ ++ w ∧ ((l₁, r₁) ≠ (l₂, r₂) ∨ u ≠ []) ∧ b = r₁ ∧ c = u ++ r₂ ++ w

/-- A critical pair of `S`: the two strings of an overlap or of an inclusion. -/
def CriticalPair (b c : List σ) : Prop :=
  S.OverlapPair b c ∨ S.InclusionPair b c

/-- Every critical pair of `S` joins. -/
def CriticalPairsJoinable : Prop :=
  ∀ ⦃b c⦄, S.CriticalPair b c → Join (ReflTransGen S.Step) b c

/-- The critical pairs of rule `(l₁, r₁)` overlapping rule `(l₂, r₂)`, `l₁` first. -/
def overlapPairs (l₁ r₁ l₂ r₂ : List σ) : List (List σ × List σ) :=
  (splits l₁).flatMap fun p => (splits l₂).filterMap fun q =>
    if p.1 ≠ [] ∧ p.2 ≠ [] ∧ q.2 ≠ [] ∧ p.2 = q.1 then some (r₁ ++ q.2, p.1 ++ r₂) else none

/-- The critical pairs of rule `(l₂, r₂)` inside rule `(l₁, r₁)`. -/
def inclusionPairs (l₁ r₁ l₂ r₂ : List σ) : List (List σ × List σ) :=
  (splits l₁).flatMap fun p => (splits p.2).filterMap fun q =>
    if q.1 = l₂ ∧ ((l₁, r₁) ≠ (l₂, r₂) ∨ p.1 ≠ []) then some (r₁, p.1 ++ r₂ ++ q.2) else none

/-- The critical pairs of `S`, computed: those of every ordered pair of rules. -/
def criticalPairs : List (List σ × List σ) :=
  S.rules.flatMap fun ρ₁ => S.rules.flatMap fun ρ₂ =>
    overlapPairs ρ₁.1 ρ₁.2 ρ₂.1 ρ₂.2 ++ inclusionPairs ρ₁.1 ρ₁.2 ρ₂.1 ρ₂.2

theorem mem_overlapPairs {l₁ r₁ l₂ r₂ : List σ} {x : List σ × List σ} :
    x ∈ overlapPairs l₁ r₁ l₂ r₂ ↔ ∃ u v w : List σ, u ≠ [] ∧ v ≠ [] ∧ w ≠ [] ∧
      l₁ = u ++ v ∧ l₂ = v ++ w ∧ x = (r₁ ++ w, u ++ r₂) := by
  unfold overlapPairs
  constructor
  · intro h
    obtain ⟨p, hp, h⟩ := List.mem_flatMap.mp h
    obtain ⟨q, hq, h⟩ := List.mem_filterMap.mp h
    have h' : (if p.1 ≠ [] ∧ p.2 ≠ [] ∧ q.2 ≠ [] ∧ p.2 = q.1 then
        some (r₁ ++ q.2, p.1 ++ r₂) else none) = some x := h
    by_cases hc : p.1 ≠ [] ∧ p.2 ≠ [] ∧ q.2 ≠ [] ∧ p.2 = q.1
    · rw [if_pos hc] at h'
      refine ⟨p.1, p.2, q.2, hc.1, hc.2.1, hc.2.2.1, mem_splits.mp hp, ?_,
        (Option.some.inj h').symm⟩
      rw [mem_splits.mp hq, hc.2.2.2]
    · rw [if_neg hc] at h'
      exact absurd h' (by simp)
  · rintro ⟨u, v, w, hu, hv, hw, h₁, h₂, rfl⟩
    refine List.mem_flatMap.mpr ⟨(u, v), mem_splits.mpr h₁,
      List.mem_filterMap.mpr ⟨(v, w), mem_splits.mpr h₂, ?_⟩⟩
    exact if_pos ⟨hu, hv, hw, rfl⟩

theorem mem_inclusionPairs {l₁ r₁ l₂ r₂ : List σ} {x : List σ × List σ} :
    x ∈ inclusionPairs l₁ r₁ l₂ r₂ ↔ ∃ u w : List σ, l₁ = u ++ l₂ ++ w ∧
      ((l₁, r₁) ≠ (l₂, r₂) ∨ u ≠ []) ∧ x = (r₁, u ++ r₂ ++ w) := by
  unfold inclusionPairs
  constructor
  · intro h
    obtain ⟨p, hp, h⟩ := List.mem_flatMap.mp h
    obtain ⟨q, hq, h⟩ := List.mem_filterMap.mp h
    have h' : (if q.1 = l₂ ∧ ((l₁, r₁) ≠ (l₂, r₂) ∨ p.1 ≠ []) then
        some (r₁, p.1 ++ r₂ ++ q.2) else none) = some x := h
    by_cases hc : q.1 = l₂ ∧ ((l₁, r₁) ≠ (l₂, r₂) ∨ p.1 ≠ [])
    · rw [if_pos hc] at h'
      refine ⟨p.1, q.2, ?_, hc.2, (Option.some.inj h').symm⟩
      rw [mem_splits.mp hp, mem_splits.mp hq, hc.1, List.append_assoc]
    · rw [if_neg hc] at h'
      exact absurd h' (by simp)
  · rintro ⟨u, w, rfl, hd, rfl⟩
    refine List.mem_flatMap.mpr ⟨(u, l₂ ++ w), mem_splits.mpr (List.append_assoc u l₂ w),
      List.mem_filterMap.mpr ⟨(l₂, w), mem_splits.mpr rfl, ?_⟩⟩
    exact if_pos ⟨rfl, hd⟩

/-- `criticalPairs` lists exactly the critical pairs. -/
theorem mem_criticalPairs {p : List σ × List σ} :
    p ∈ S.criticalPairs ↔ S.CriticalPair p.1 p.2 := by
  unfold criticalPairs CriticalPair OverlapPair InclusionPair
  constructor
  · intro h
    obtain ⟨ρ₁, h₁, h⟩ := List.mem_flatMap.mp h
    obtain ⟨ρ₂, h₂, h⟩ := List.mem_flatMap.mp h
    rcases List.mem_append.mp h with h | h
    · obtain ⟨u, v, w, hu, hv, hw, e₁, e₂, rfl⟩ := mem_overlapPairs.mp h
      exact Or.inl ⟨ρ₁.1, ρ₁.2, ρ₂.1, ρ₂.2, u, v, w, h₁, h₂, hu, hv, hw, e₁, e₂, rfl, rfl⟩
    · obtain ⟨u, w, e₁, hd, rfl⟩ := mem_inclusionPairs.mp h
      exact Or.inr ⟨ρ₁.1, ρ₁.2, ρ₂.1, ρ₂.2, u, w, h₁, h₂, e₁, hd, rfl, rfl⟩
  · rintro (⟨l₁, r₁, l₂, r₂, u, v, w, h₁, h₂, hu, hv, hw, e₁, e₂, e₃, e₄⟩ |
      ⟨l₁, r₁, l₂, r₂, u, w, h₁, h₂, e₁, hd, e₃, e₄⟩)
    · refine List.mem_flatMap.mpr ⟨(l₁, r₁), h₁, List.mem_flatMap.mpr ⟨(l₂, r₂), h₂,
        List.mem_append.mpr (Or.inl (mem_overlapPairs.mpr ⟨u, v, w, hu, hv, hw, e₁, e₂, ?_⟩))⟩⟩
      exact Prod.ext e₃ e₄
    · refine List.mem_flatMap.mpr ⟨(l₁, r₁), h₁, List.mem_flatMap.mpr ⟨(l₂, r₂), h₂,
        List.mem_append.mpr (Or.inr (mem_inclusionPairs.mpr ⟨u, w, e₁, hd, ?_⟩))⟩⟩
      exact Prod.ext e₃ e₄

/-! ## Steps in a context, and steps that do not overlap -/

/-- A step stays a step inside any context. -/
theorem step_context {a b : List σ} (h : S.Step a b) (x y : List σ) :
    S.Step (x ++ a ++ y) (x ++ b ++ y) := by
  obtain ⟨l, r, u, v, hm, rfl, rfl⟩ := S.step_iff_exists_split.mp h
  exact S.step_iff_exists_split.mpr ⟨l, r, x ++ u, v ++ y, hm,
    by simp only [List.append_assoc], by simp only [List.append_assoc]⟩

/-- Steps stay steps inside any context. -/
theorem reflTransGen_context {a b : List σ} (h : ReflTransGen S.Step a b) (x y : List σ) :
    ReflTransGen S.Step (x ++ a ++ y) (x ++ b ++ y) := by
  induction h with
  | refl => exact ReflTransGen.refl
  | tail _ hbc ih => exact ih.tail (S.step_context hbc x y)

/-- A join stays a join inside any context. -/
theorem join_context {a b : List σ} (h : Join (ReflTransGen S.Step) a b) (x y : List σ) :
    Join (ReflTransGen S.Step) (x ++ a ++ y) (x ++ b ++ y) := by
  obtain ⟨c, hac, hbc⟩ := h
  exact ⟨x ++ c ++ y, S.reflTransGen_context hac x y, S.reflTransGen_context hbc x y⟩

/-- Two events whose matches do not overlap commute. In `x ++ l₁ ++ m ++ l₂ ++ y`, rewriting `l₁`
and rewriting `l₂` give two strings that each reach `x ++ r₁ ++ m ++ r₂ ++ y` in one step. -/
theorem disjoint_steps_join {l₁ r₁ l₂ r₂ : List σ} (h₁ : (l₁, r₁) ∈ S.rules)
    (h₂ : (l₂, r₂) ∈ S.rules) (x m y : List σ) :
    ∃ t, S.Step (x ++ r₁ ++ m ++ l₂ ++ y) t ∧ S.Step (x ++ l₁ ++ m ++ r₂ ++ y) t :=
  ⟨x ++ r₁ ++ m ++ r₂ ++ y,
    S.step_iff_exists_split.mpr ⟨l₂, r₂, x ++ r₁ ++ m, y, h₂, rfl, rfl⟩,
    S.step_iff_exists_split.mpr ⟨l₁, r₁, x, m ++ r₂ ++ y, h₁,
      by simp only [List.append_assoc], by simp only [List.append_assoc]⟩⟩

/-! ## The lemma -/

/-- A branch pair whose second match lies inside the first resolves, through a critical pair, or by
itself when the two events are one. -/
theorem join_of_inclusion (hcp : S.CriticalPairsJoinable) {l₁ r₁ l₂ r₂ : List σ}
    (h₁ : (l₁, r₁) ∈ S.rules) (h₂ : (l₂, r₂) ∈ S.rules) (x u w y : List σ)
    (e : l₁ = u ++ l₂ ++ w) :
    Join (ReflTransGen S.Step) (x ++ r₁ ++ y) (x ++ (u ++ r₂ ++ w) ++ y) := by
  by_cases hd : (l₁, r₁) ≠ (l₂, r₂) ∨ u ≠ []
  · exact S.join_context (hcp (show S.CriticalPair r₁ (u ++ r₂ ++ w) from
      Or.inr ⟨l₁, r₁, l₂, r₂, u, w, h₁, h₂, e, hd, rfl, rfl⟩)) x y
  · simp only [ne_eq, not_or, not_not, Prod.mk.injEq] at hd
    obtain ⟨⟨rfl, rfl⟩, rfl⟩ := hd
    have hw : w = [] := by
      have hl := congrArg List.length e
      simp only [List.length_append, List.length_nil] at hl
      exact List.eq_nil_of_length_eq_zero (by omega)
    subst hw
    simp only [List.nil_append, List.append_nil]
    exact ⟨_, ReflTransGen.refl, ReflTransGen.refl⟩

/-- A branch pair whose matches overlap, the first sticking out on the left and the second on the
right, resolves through a critical pair. -/
theorem join_of_overlap (hcp : S.CriticalPairsJoinable) {l₁ r₁ l₂ r₂ : List σ}
    (h₁ : (l₁, r₁) ∈ S.rules) (h₂ : (l₂, r₂) ∈ S.rules) (x u v w y : List σ)
    (hu : u ≠ []) (hv : v ≠ []) (hw : w ≠ []) (e₁ : l₁ = u ++ v) (e₂ : l₂ = v ++ w) :
    Join (ReflTransGen S.Step) (x ++ (r₁ ++ w) ++ y) (x ++ (u ++ r₂) ++ y) :=
  S.join_context (hcp (show S.CriticalPair (r₁ ++ w) (u ++ r₂) from
    Or.inl ⟨l₁, r₁, l₂, r₂, u, v, w, h₁, h₂, hu, hv, hw, e₁, e₂, rfl, rfl⟩)) x y

/-- A branch pair whose first match starts at `x` and whose second starts at `x ++ a`, no earlier,
resolves: the matches are disjoint, one lies inside the other, or they overlap. -/
theorem join_of_split (hcp : S.CriticalPairsJoinable) {l₁ r₁ l₂ r₂ : List σ}
    (h₁ : (l₁, r₁) ∈ S.rules) (h₂ : (l₂, r₂) ∈ S.rules) (x a y₁ y₂ : List σ)
    (h : l₁ ++ y₁ = a ++ (l₂ ++ y₂)) :
    Join (ReflTransGen S.Step) (x ++ r₁ ++ y₁) (x ++ a ++ r₂ ++ y₂) := by
  rcases List.append_eq_append_iff.mp h with ⟨m, rfl, rfl⟩ | ⟨v, rfl, h'⟩
  · -- the second match starts after the first ends
    obtain ⟨t, hb, hc⟩ := S.disjoint_steps_join h₁ h₂ x m y₂
    exact ⟨t, ReflTransGen.single (by simpa only [List.append_assoc] using hb),
      ReflTransGen.single (by simpa only [List.append_assoc] using hc)⟩
  · rcases List.append_eq_append_iff.mp h' with ⟨w, rfl, rfl⟩ | ⟨w, rfl, rfl⟩
    · -- the second match lies inside the first
      simpa only [List.append_assoc] using
        S.join_of_inclusion hcp h₁ h₂ x a w y₁ (by simp only [List.append_assoc])
    · -- the second match starts inside the first and ends at or after its end
      by_cases hw : w = []
      · subst hw
        simpa only [List.append_assoc, List.append_nil, List.nil_append] using
          S.join_of_inclusion hcp h₁ h₂ x a [] y₂ (by simp only [List.append_nil])
      · by_cases hv : v = []
        · -- adjacent: the second starts where the first ends
          subst hv
          obtain ⟨t, hb, hc⟩ := S.disjoint_steps_join h₁ h₂ x [] y₂
          exact ⟨t,
            ReflTransGen.single
              (by simpa only [List.append_assoc, List.append_nil, List.nil_append] using hb),
            ReflTransGen.single
              (by simpa only [List.append_assoc, List.append_nil, List.nil_append] using hc)⟩
        · by_cases ha : a = []
          · -- the first match lies inside the second
            subst ha
            obtain ⟨d, hd₁, hd₂⟩ :=
              S.join_of_inclusion hcp h₂ h₁ x [] w y₂ (by simp only [List.nil_append])
            exact ⟨d, by simpa only [List.append_assoc, List.nil_append] using hd₂,
              by simpa only [List.append_assoc, List.nil_append] using hd₁⟩
          · simpa only [List.append_assoc] using
              S.join_of_overlap hcp h₁ h₂ x a v w y₂ ha hv hw rfl rfl

/-- Joinable critical pairs give total causal invariance: every branch pair from every string
resolves. -/
theorem totalBranchPairCausalInvariant_of_criticalPairsJoinable (hcp : S.CriticalPairsJoinable) :
    S.TotalBranchPairCausalInvariant := by
  unfold TotalBranchPairCausalInvariant LocallyConfluent
  intro s b c hb hc
  obtain ⟨l₁, r₁, x₁, y₁, h₁, rfl, rfl⟩ := S.step_iff_exists_split.mp hb
  obtain ⟨l₂, r₂, x₂, y₂, h₂, e, rfl⟩ := S.step_iff_exists_split.mp hc
  have e' : x₁ ++ (l₁ ++ y₁) = x₂ ++ (l₂ ++ y₂) := by
    simpa only [List.append_assoc] using e
  rcases List.append_eq_append_iff.mp e' with ⟨a, rfl, h⟩ | ⟨a, rfl, h⟩
  · simpa only [List.append_assoc] using S.join_of_split hcp h₁ h₂ x₁ a y₁ y₂ h
  · obtain ⟨d, h₁d, h₂d⟩ := S.join_of_split hcp h₂ h₁ x₂ a y₂ y₁ h
    exact ⟨d, by simpa only [List.append_assoc] using h₂d,
      by simpa only [List.append_assoc] using h₁d⟩

/-- Total causal invariance makes every critical pair join, since both sides of a critical pair are
one step from the string it comes from. -/
theorem criticalPairsJoinable_of_totalBranchPairCausalInvariant
    (h : S.TotalBranchPairCausalInvariant) : S.CriticalPairsJoinable := by
  unfold CriticalPairsJoinable CriticalPair OverlapPair InclusionPair
  rintro b c (⟨l₁, r₁, l₂, r₂, u, v, w, h₁, h₂, -, -, -, rfl, rfl, rfl, rfl⟩ |
    ⟨l₁, r₁, l₂, r₂, u, w, h₁, h₂, rfl, -, hb, rfl⟩)
  · exact h (show S.Step (u ++ v ++ w) (r₁ ++ w) from
        S.step_iff_exists_split.mpr ⟨u ++ v, r₁, [], w, h₁, by simp, by simp⟩)
      (show S.Step (u ++ v ++ w) (u ++ r₂) from
        S.step_iff_exists_split.mpr ⟨v ++ w, r₂, u, [], h₂, by simp, by simp⟩)
  · rw [hb]
    exact h (show S.Step (u ++ l₂ ++ w) r₁ from
        S.step_iff_exists_split.mpr ⟨u ++ l₂ ++ w, r₁, [], [], h₁, by simp, by simp⟩)
      (show S.Step (u ++ l₂ ++ w) (u ++ r₂ ++ w) from
        S.step_iff_exists_split.mpr ⟨l₂, r₂, u, w, h₂, rfl, rfl⟩)

/-- The critical pair lemma for string rewriting. This is the Technical Introduction 5.5 claim, "if
all these resolve then the rule is guaranteed to be totally causal invariant", made precise: a
string system resolves every branch pair from every string (total causal invariance, 5.2, in the
branch-pair reading) exactly when every critical pair joins, and `criticalPairs` lists the critical
pairs, finitely many.
Settles: CriticalPairLemmaStrings (1), CriticalPairLemma (1), KnuthBendixCorrectnessGuarantee (1) -/
theorem totalBranchPairCausalInvariant_iff_criticalPairsJoinable :
    S.TotalBranchPairCausalInvariant ↔ S.CriticalPairsJoinable :=
  ⟨S.criticalPairsJoinable_of_totalBranchPairCausalInvariant,
    S.totalBranchPairCausalInvariant_of_criticalPairsJoinable⟩

/-- Total causal invariance by computation: every critical pair joins within `k` steps. -/
theorem totalBranchPairCausalInvariant_of_check (k : ℕ)
    (h : ∀ p ∈ S.criticalPairs, ∃ y ∈ S.reachWithin k p.1, y ∈ S.reachWithin k p.2) :
    S.TotalBranchPairCausalInvariant := by
  apply S.totalBranchPairCausalInvariant_of_criticalPairsJoinable
  unfold CriticalPairsJoinable
  intro b c hbc
  obtain ⟨y, hb, hc⟩ := h (b, c) (S.mem_criticalPairs.mpr hbc)
  exact ⟨y, S.reflTransGen_of_mem_reachWithin hb, S.reflTransGen_of_mem_reachWithin hc⟩

end StringSystem

end WolframPhysics
