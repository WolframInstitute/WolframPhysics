import WolframPhysicsProofs.CriticalPairs
import WolframPhysicsProofs.Refutations

/-!
# The string system of a binary operation

A binary operation `f` on an alphabet gives the string system with a rule `xy → f(x, y)` for every
two letters. The Function Repository's CausalInvariantQ: "Prove that the Xor and And functions are
causal invariant (due to associativity)", and "the Nand function is not associative, so it is not
causal invariant".

Under the branch-pair reading this is right, for every operation: the system resolves every branch
pair from every string exactly when `f` is associative (`binopSystem_total_iff`), by the critical
pair lemma, since its critical pairs come from the overlaps `xyz`. Under the graph reading it is
wrong, for every operation: from any string `abcd` the left-to-right run makes the causal graph
the chain `e0 → e1 → e2` and the pairs-first run makes `e0 → e2 ← e1`, whatever `f` is
(`binopSystem_not_graphCausalInvariant`). System B' of `Refutations.lean` is the one-letter case.
-/

namespace WolframPhysics

open Relation

namespace StringSystem

variable {σ : Type*} [DecidableEq σ] (S : StringSystem σ)

/-! ## Runs computed one event at a time -/

/-- An event whose rule matches applies, with the string and the consumed origins it gives. -/
theorem applyTagged_eq {i p k : ℕ} {s : List (Token σ)} {l r : List σ}
    (hr : S.rules[i]? = some (l, r)) (hle : p ≤ s.length)
    (hm : ((s.drop p).take l.length).map Prod.fst = l) :
    S.applyTagged (i, p) k s = some (s.take p ++ r.map (fun x => (x, some k)) ++
      s.drop (p + l.length), ((s.drop p).take l.length).map Prod.snd) := by
  unfold applyTagged
  simp only [hr]
  exact ite_eq_left ⟨hle, hm⟩

/-- A run is its first event followed by the run of the rest. -/
theorem runFrom_cons_eq {e : Event} {es : List Event} {k : ℕ} {s s' s'' : List (Token σ)}
    {used : List (Option ℕ)} {rest : List (List (Option ℕ))}
    (h : S.applyTagged e k s = some (s', used)) (h' : S.runFrom es (k + 1) s' = some (s'', rest)) :
    S.runFrom (e :: es) k s = some (s'', used :: rest) := by
  simp only [runFrom, h, h']

/-- The causal edges of a computed run. -/
theorem causalEdge_of_run {s : List σ} {es : List Event} {t : List (Token σ)}
    {used : List (List (Option ℕ))} (h : S.run s es = some (t, used)) (i j : ℕ) :
    S.causalEdge s es i j = (used.getD j []).contains (some i) := by
  unfold causalEdge
  simp only [h]

/-- A computed run that ends where no event applies is complete. -/
theorem isCompleteRun_of_run {s : List σ} {es : List Event} {t : List (Token σ)}
    {used : List (List (Option ℕ))} (h : S.run s es = some (t, used))
    (hn : S.successors (t.map Prod.fst) = []) : S.IsCompleteRun s es := by
  unfold IsCompleteRun completeRunB
  simp only [h, hn, List.isEmpty_nil]

end StringSystem

open StringSystem

variable {σ : Type*} [DecidableEq σ]

/-! ## The system of a binary operation -/

/-- The string system of a binary operation `f` on the letters `xs`: a rule `xy → f(x, y)` for every
two letters. -/
def binopSystem (xs : List σ) (f : σ → σ → σ) : StringSystem σ :=
  ⟨xs.flatMap fun x => xs.map fun y => ([x, y], [f x y])⟩

omit [DecidableEq σ] in
theorem mem_binopSystem_rules {xs : List σ} {f : σ → σ → σ} {ρ : List σ × List σ} :
    ρ ∈ (binopSystem xs f).rules ↔ ∃ x ∈ xs, ∃ y ∈ xs, ρ = ([x, y], [f x y]) := by
  unfold binopSystem
  constructor
  · intro h
    obtain ⟨x, hx, h⟩ := List.mem_flatMap.mp h
    obtain ⟨y, hy, rfl⟩ := List.mem_map.mp h
    exact ⟨x, hx, y, hy, rfl⟩
  · rintro ⟨x, hx, y, hy, rfl⟩
    exact List.mem_flatMap.mpr ⟨x, hx, List.mem_map.mpr ⟨y, hy, rfl⟩⟩

/-- A step of the system replaces two adjacent letters `x`, `y` by `f(x, y)`. -/
theorem binopSystem_step_iff {xs : List σ} {f : σ → σ → σ} {s t : List σ} :
    (binopSystem xs f).Step s t ↔
      ∃ u v x y, x ∈ xs ∧ y ∈ xs ∧ s = u ++ [x, y] ++ v ∧ t = u ++ [f x y] ++ v := by
  rw [step_iff_exists_split]
  constructor
  · rintro ⟨l, r, u, v, hm, rfl, rfl⟩
    obtain ⟨x, hx, y, hy, hρ⟩ := mem_binopSystem_rules.mp hm
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hρ
    exact ⟨u, v, x, y, hx, hy, rfl, rfl⟩
  · rintro ⟨u, v, x, y, hx, hy, rfl, rfl⟩
    exact ⟨[x, y], [f x y], u, v, mem_binopSystem_rules.mpr ⟨x, hx, y, hy, rfl⟩, rfl, rfl⟩

theorem binopSystem_step {xs : List σ} (hxs : ∀ x, x ∈ xs) {f : σ → σ → σ} (u v : List σ)
    (x y : σ) : (binopSystem xs f).Step (u ++ [x, y] ++ v) (u ++ [f x y] ++ v) :=
  binopSystem_step_iff.mpr ⟨u, v, x, y, hxs x, hxs y, rfl, rfl⟩

/-- Every step shortens the string by one, so the system terminates from every string. -/
theorem binopSystem_terminating (xs : List σ) (f : σ → σ → σ) :
    Terminating (binopSystem xs f).Step :=
  (binopSystem xs f).terminating_of_length_lt fun s t h => by
    obtain ⟨u, v, x, y, -, -, rfl, rfl⟩ := binopSystem_step_iff.mp h
    simp only [List.length_append, List.length_cons, List.length_nil]
    omega

/-- A single letter is a normal form. -/
theorem binopSystem_normalForm_singleton (xs : List σ) (f : σ → σ → σ) (z : σ) :
    NormalForm (binopSystem xs f).Step [z] := fun t h => by
  obtain ⟨u, v, x, y, -, -, hs, -⟩ := binopSystem_step_iff.mp h
  have hl := congrArg List.length hs
  simp only [List.length_append, List.length_cons, List.length_nil] at hl
  omega

theorem binopSystem_successors_singleton (xs : List σ) (f : σ → σ → σ) (z : σ) :
    (binopSystem xs f).successors [z] = [] :=
  List.eq_nil_iff_forall_not_mem.mpr fun t ht => binopSystem_normalForm_singleton xs f z t ht

omit [DecidableEq σ] in
/-- A string of two letters cut into two nonempty parts is cut between the letters. -/
theorem pair_eq_append {a b : σ} {u v : List σ} (h : [a, b] = u ++ v) (hu : u ≠ []) (hv : v ≠ []) :
    u = [a] ∧ v = [b] := by
  rcases u with _ | ⟨c, _ | ⟨d, u⟩⟩
  · exact absurd rfl hu
  · simp only [List.cons_append, List.nil_append, List.cons.injEq] at h
    obtain ⟨rfl, rfl⟩ := h
    exact ⟨rfl, rfl⟩
  · simp only [List.cons_append, List.cons.injEq] at h
    obtain ⟨-, -, h⟩ := h
    exact absurd (List.append_eq_nil_iff.mp h.symm).2 hv

/-- Total causal invariance gives associativity: from `xyz` the two orders reach the normal forms
`f(f(x, y), z)` and `f(x, f(y, z))`, which confluence makes equal. -/
theorem binopSystem_assoc_of_total {xs : List σ} (hxs : ∀ x, x ∈ xs) {f : σ → σ → σ}
    (h : (binopSystem xs f).TotalBranchPairCausalInvariant) (x y z : σ) :
    f (f x y) z = f x (f y z) := by
  have hc := newman (binopSystem_terminating xs f) h
  have h₁ : (binopSystem xs f).Step [x, y, z] [f x y, z] := by
    simpa using binopSystem_step hxs (f := f) [] [z] x y
  have h₂ : (binopSystem xs f).Step [f x y, z] [f (f x y) z] := by
    simpa using binopSystem_step hxs (f := f) [] [] (f x y) z
  have h₃ : (binopSystem xs f).Step [x, y, z] [x, f y z] := by
    simpa using binopSystem_step hxs (f := f) [x] [] y z
  have h₄ : (binopSystem xs f).Step [x, f y z] [f x (f y z)] := by
    simpa using binopSystem_step hxs (f := f) [] [] x (f y z)
  have heq := (hc.confluentFrom [x, y, z]).eq_of_normalForm
    (ReflTransGen.head h₁ (ReflTransGen.single h₂)) (ReflTransGen.head h₃ (ReflTransGen.single h₄))
    (binopSystem_normalForm_singleton xs f _) (binopSystem_normalForm_singleton xs f _)
  exact (List.cons.inj heq).1

/-- Associativity gives total causal invariance: the critical pairs are the overlaps `xyz`, giving
`(f(x, y) z, x f(y, z))`, which join at `f(f(x, y), z) = f(x, f(y, z))`; no left-hand side lies
inside another. -/
theorem binopSystem_total_of_assoc {xs : List σ} (hxs : ∀ x, x ∈ xs) {f : σ → σ → σ}
    (hf : ∀ x y z, f (f x y) z = f x (f y z)) :
    (binopSystem xs f).TotalBranchPairCausalInvariant := by
  apply (binopSystem xs f).totalBranchPairCausalInvariant_of_criticalPairsJoinable
  unfold CriticalPairsJoinable CriticalPair OverlapPair InclusionPair
  rintro b c (⟨l₁, r₁, l₂, r₂, u, v, w, h₁, h₂, hu, hv, hw, e₁, e₂, rfl, rfl⟩ |
    ⟨l₁, r₁, l₂, r₂, u, w, h₁, h₂, e₁, hd, -, -⟩)
  · obtain ⟨x₁, -, y₁, -, hρ₁⟩ := mem_binopSystem_rules.mp h₁
    obtain ⟨x₂, -, y₂, -, hρ₂⟩ := mem_binopSystem_rules.mp h₂
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hρ₁
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hρ₂
    obtain ⟨rfl, rfl⟩ := pair_eq_append e₁ hu hv
    obtain ⟨hvx, rfl⟩ := pair_eq_append e₂ hv hw
    have hyx : y₁ = x₂ := (List.cons.inj hvx).1
    rw [← hyx]
    refine ⟨[f (f x₁ y₁) y₂], ReflTransGen.single ?_, ReflTransGen.single ?_⟩
    · simpa using binopSystem_step hxs (f := f) [] [] (f x₁ y₁) y₂
    · simpa [hf] using binopSystem_step hxs (f := f) [] [] x₁ (f y₁ y₂)
  · exfalso
    obtain ⟨x₁, -, y₁, -, hρ₁⟩ := mem_binopSystem_rules.mp h₁
    obtain ⟨x₂, -, y₂, -, hρ₂⟩ := mem_binopSystem_rules.mp h₂
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hρ₁
    obtain ⟨rfl, rfl⟩ := Prod.mk.inj hρ₂
    have hl := congrArg List.length e₁
    simp only [List.length_append, List.length_cons, List.length_nil] at hl
    have hu : u = [] := List.eq_nil_of_length_eq_zero (by omega)
    have hw : w = [] := List.eq_nil_of_length_eq_zero (by omega)
    subst hu hw
    have hxy : x₁ = x₂ ∧ y₁ = y₂ := by simpa using e₁
    obtain ⟨rfl, rfl⟩ := hxy
    simp at hd

/-- The string system of a binary operation on a finite alphabet resolves every branch pair from
every string exactly when the operation is associative. The Function Repository's
CausalInvariantQ: "Prove that the Xor and And functions are causal invariant (due to
associativity)", and "the Nand function is not associative, so it is not causal invariant"; true
under the branch-pair reading, for every operation.
Settles: XorAndRulesCausalInvariant (1) -/
theorem binopSystem_total_iff {xs : List σ} (hxs : ∀ x, x ∈ xs) (f : σ → σ → σ) :
    (binopSystem xs f).TotalBranchPairCausalInvariant ↔ ∀ x y z, f (f x y) z = f x (f y z) :=
  ⟨fun h => binopSystem_assoc_of_total hxs h, fun hf => binopSystem_total_of_assoc hxs hf⟩

/-- The consumed origins of a pairs-first run of three events: the last event consumes what the
first two produced. -/
def pairsFirstUsed : List (List (Option ℕ)) := [[none, none], [none, none], [some 0, some 1]]

/-- The causal graph of a pairs-first run has no path of two edges. -/
theorem pairsFirstUsed_no_path : ∀ x < 3, ∀ y < 3, ∀ z < 3,
    ¬ ((pairsFirstUsed.getD y []).contains (some x) = true ∧
      (pairsFirstUsed.getD z []).contains (some y) = true) := by
  decide +kernel

/-- The system of any binary operation is not graph causal invariant from any string of four letters
`abcd`. Reduced left to right, `abcd → (ab)cd → ((ab)c)d → (((ab)c)d)`, each event consumes the
letter the previous one made, and the causal graph is the chain `e0 → e1 → e2`. Reduced in pairs
first, `abcd → (ab)cd → (ab)(cd) → ((ab)(cd))`, the last event consumes the letters of the first
two, and the causal graph is `e0 → e2 ← e1`, with no path of two steps. This holds whether `f` is
associative or not: the Function Repository's CausalInvariantQ calls Xor and And causal invariant,
under its own graph definition. System B' (`AA → A`) is the one-letter case.
Settles: XorAndRulesCausalInvariant (2), CausalInvarianceGivesUniqueCausalGraph (2) -/
theorem binopSystem_not_graphCausalInvariant {xs : List σ} (hxs : ∀ x, x ∈ xs) (f : σ → σ → σ)
    (a b c d : σ) : ¬ (binopSystem xs f).GraphCausalInvariant [a, b, c, d] := by
  have rule : ∀ x y, ∃ i, (binopSystem xs f).rules[i]? = some ([x, y], [f x y]) := fun x y =>
    List.mem_iff_getElem?.mp (mem_binopSystem_rules.mpr ⟨x, hxs x, y, hxs y, rfl⟩)
  obtain ⟨i₁, g₁⟩ := rule a b
  obtain ⟨i₂, g₂⟩ := rule (f a b) c
  obtain ⟨i₃, g₃⟩ := rule (f (f a b) c) d
  obtain ⟨j₂, k₂⟩ := rule c d
  obtain ⟨j₃, k₃⟩ := rule (f a b) (f c d)
  -- the first event, shared by both runs
  have a₁ : (binopSystem xs f).applyTagged (i₁, 0) 0 (tag [a, b, c, d]) =
      some ([(f a b, some 0), (c, none), (d, none)], [none, none]) :=
    (binopSystem xs f).applyTagged_eq g₁ (Nat.zero_le _) rfl
  -- left to right
  have a₂ : (binopSystem xs f).applyTagged (i₂, 0) 1 [(f a b, some 0), (c, none), (d, none)] =
      some ([(f (f a b) c, some 1), (d, none)], [some 0, none]) :=
    (binopSystem xs f).applyTagged_eq g₂ (Nat.zero_le _) rfl
  have a₃ : (binopSystem xs f).applyTagged (i₃, 0) 2 [(f (f a b) c, some 1), (d, none)] =
      some ([(f (f (f a b) c) d, some 2)], [some 1, none]) :=
    (binopSystem xs f).applyTagged_eq g₃ (Nat.zero_le _) rfl
  have run₁ : (binopSystem xs f).run [a, b, c, d] [(i₁, 0), (i₂, 0), (i₃, 0)] =
      some ([(f (f (f a b) c) d, some 2)], [[none, none], [some 0, none], [some 1, none]]) :=
    (binopSystem xs f).runFrom_cons_eq a₁
      ((binopSystem xs f).runFrom_cons_eq a₂ ((binopSystem xs f).runFrom_cons_eq a₃ rfl))
  -- pairs first
  have b₂ : (binopSystem xs f).applyTagged (j₂, 1) 1 [(f a b, some 0), (c, none), (d, none)] =
      some ([(f a b, some 0), (f c d, some 1)], [none, none]) :=
    (binopSystem xs f).applyTagged_eq k₂ (Nat.le_of_ble_eq_true rfl) rfl
  have b₃ : (binopSystem xs f).applyTagged (j₃, 0) 2 [(f a b, some 0), (f c d, some 1)] =
      some ([(f (f a b) (f c d), some 2)], [some 0, some 1]) :=
    (binopSystem xs f).applyTagged_eq k₃ (Nat.zero_le _) rfl
  have run₂ : (binopSystem xs f).run [a, b, c, d] [(i₁, 0), (j₂, 1), (j₃, 0)] =
      some ([(f (f a b) (f c d), some 2)], [[none, none], [none, none], [some 0, some 1]]) :=
    (binopSystem xs f).runFrom_cons_eq a₁
      ((binopSystem xs f).runFrom_cons_eq b₂ ((binopSystem xs f).runFrom_cons_eq b₃ rfl))
  have c₁ := (binopSystem xs f).isCompleteRun_of_run run₁
    (binopSystem_successors_singleton xs f (f (f (f a b) c) d))
  have c₂ := (binopSystem xs f).isCompleteRun_of_run run₂
    (binopSystem_successors_singleton xs f (f (f a b) (f c d)))
  have e₀₁ : (binopSystem xs f).causalEdge [a, b, c, d] [(i₁, 0), (i₂, 0), (i₃, 0)] 0 1 = true :=
    ((binopSystem xs f).causalEdge_of_run run₁ 0 1).trans rfl
  have e₁₂ : (binopSystem xs f).causalEdge [a, b, c, d] [(i₁, 0), (i₂, 0), (i₃, 0)] 1 2 = true :=
    ((binopSystem xs f).causalEdge_of_run run₁ 1 2).trans rfl
  have path := (binopSystem xs f).causalGraph_path (a := 0) (b := 1) (c := 2) (by simp) (by simp)
    (by simp) e₀₁ e₁₂
  have noPath := (binopSystem xs f).causalGraph_no_path (s := [a, b, c, d])
    (es := [(i₁, 0), (j₂, 1), (j₃, 0)]) fun x hx y hy z hz => by
      rw [(binopSystem xs f).causalEdge_of_run run₂, (binopSystem xs f).causalEdge_of_run run₂]
      exact pairsFirstUsed_no_path x hx y hy z hz
  intro h
  obtain ⟨g⟩ := h c₁ c₂
  exact (isEmpty_relIso_of_path path noPath).false g

/-- The Xor system: `FF → F`, `FT → T`, `TF → T`, `TT → F`. -/
def xorSystem : StringSystem Bool := binopSystem [false, true] fun x y => x ^^ y

/-- The And system: `FF → F`, `FT → F`, `TF → F`, `TT → T`. -/
def andSystem : StringSystem Bool := binopSystem [false, true] fun x y => x && y

/-- The Nand system: `FF → T`, `FT → T`, `TF → T`, `TT → F`. -/
def nandSystem : StringSystem Bool := binopSystem [false, true] fun x y => !(x && y)

theorem mem_falseTrue (x : Bool) : x ∈ [false, true] := by
  cases x <;> simp

/-- Xor and And resolve every branch pair from every string, being associative; Nand does not, `TTF`
reducing to `T` and to `F`. Yet neither Xor nor And is graph causal invariant from `TTTT`. The
Function Repository's CausalInvariantQ: "Prove that the Xor and And functions are causal invariant
(due to associativity)"; "the Nand function is not associative, so it is not causal invariant".
Witness for the graph reading: `TTTT`.
Settles: XorAndRulesCausalInvariant (1), XorAndRulesCausalInvariant (2) -/
theorem xor_and_nand :
    xorSystem.TotalBranchPairCausalInvariant ∧ andSystem.TotalBranchPairCausalInvariant ∧
      ¬ nandSystem.TotalBranchPairCausalInvariant ∧
      ¬ xorSystem.GraphCausalInvariant [true, true, true, true] ∧
      ¬ andSystem.GraphCausalInvariant [true, true, true, true] :=
  ⟨(binopSystem_total_iff mem_falseTrue _).mpr Bool.xor_assoc,
    (binopSystem_total_iff mem_falseTrue _).mpr Bool.and_assoc,
    fun h => absurd ((binopSystem_total_iff mem_falseTrue _).mp h true true false) (by decide),
    binopSystem_not_graphCausalInvariant mem_falseTrue _ _ _ _ _,
    binopSystem_not_graphCausalInvariant mem_falseTrue _ _ _ _ _⟩

/-! ## Xor written over letters

The catalog's Xor system, `TT → F`, `TF → T`, `FT → T`, `FF → F` from `TTTT`, written out over the
letters with `T` as `A` and `F` as `B`, so that it is literally the catalog's system: `xorSystem`
above is the same operation over `Bool`, built by `binopSystem`. -/

/-- Xor on the letters `A` and `B`, read as true and false. -/
def xorLetter (x y : Letter) : Letter :=
  if x = y then .B else .A

/-- The Xor system, its rules in the catalog's order: `AA → B`, `AB → A`, `BA → A`, `BB → B`. -/
def systemXor : StringSystem Letter :=
  ⟨[([.A, .A], [.B]), ([.A, .B], [.A]), ([.B, .A], [.A]), ([.B, .B], [.B])]⟩

/-- `systemXor` is the system of the binary operation Xor on the letters `A` and `B`. -/
theorem systemXor_eq_binopSystem : systemXor = binopSystem [.A, .B] xorLetter := rfl

/-- `AAAA` reduced left to right: `AAAA → BAA → AA → B`, a chain of causal edges. -/
def xorLeftToRight : List Event := [(0, 0), (2, 0), (0, 0)]

/-- `AAAA` reduced in pairs first: `AAAA → BAA → BB → B`, the last event consuming both. -/
def xorPairsFirst : List Event := [(0, 0), (0, 1), (3, 0)]

/-- From `TTTT` every run ends, within three events. -/
theorem systemXor_terminatingFrom : TerminatingFrom systemXor.Step aaaa :=
  systemXor.terminatingFrom_of_terminatesWithin (n := 3) (by decide +kernel)

/-- Every run of Xor ends, from every string: each event shortens the string. -/
theorem systemXor_terminating : Terminating systemXor.Step := by
  rw [systemXor_eq_binopSystem]
  exact binopSystem_terminating _ _

/-- From `TTTT` every branch pair resolves, by computation over the reachable strings. -/
theorem systemXor_branchPairCausalInvariant : systemXor.BranchPairCausalInvariant aaaa :=
  systemXor.locallyConfluentFrom_of_check (L := systemXor.reachWithin 3 aaaa) 1
    (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem systemXor_confluentFrom : ConfluentFrom systemXor.Step aaaa :=
  newman_from systemXor_terminatingFrom systemXor_branchPairCausalInvariant

/-- Xor resolves every branch pair from every string: each of its critical pairs, the overlaps
`xyz`, joins in one more step, Xor being associative. -/
theorem systemXor_totalBranchPairCausalInvariant : systemXor.TotalBranchPairCausalInvariant :=
  systemXor.totalBranchPairCausalInvariant_of_check 1 (by decide +kernel)

/-- Xor is confluent from every string, by Newman's lemma. -/
theorem systemXor_confluent : Confluent systemXor.Step :=
  newman systemXor_terminating systemXor_totalBranchPairCausalInvariant

theorem systemXor_leftToRight_complete : systemXor.IsCompleteRun aaaa xorLeftToRight := by
  decide +kernel

theorem systemXor_pairsFirst_complete : systemXor.IsCompleteRun aaaa xorPairsFirst := by
  decide +kernel

/-- Xor is not graph causal invariant from `TTTT`: reduced left to right its causal graph is the
chain `e0 → e1 → e2`, reduced in pairs first it is `e0 → e2 ← e1`, with no path of two steps. The
letter form of `xor_and_nand`'s fourth part. -/
theorem systemXor_not_graphCausalInvariant : ¬ systemXor.GraphCausalInvariant aaaa := fun h => by
  obtain ⟨f⟩ := h systemXor_leftToRight_complete systemXor_pairsFirst_complete
  exact (isEmpty_relIso_of_path
    (systemXor.causalGraph_path (a := 0) (b := 1) (c := 2) (by decide +kernel) (by decide +kernel)
      (by decide +kernel) (by decide +kernel) (by decide +kernel))
    (systemXor.causalGraph_no_path (by decide +kernel))).false f

end WolframPhysics
