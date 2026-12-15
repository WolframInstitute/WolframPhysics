import Mathlib.Logic.Relation

/-!
# Abstract rewriting: confluence, local confluence, termination and Newman's lemma

The rewriting notions of `docs/notes/CausalInvariance.md` that Mathlib does not have, stated on
Mathlib's `Relation.ReflTransGen`, `Relation.Join` and `Acc`. A rewriting relation is any
`r : α → α → Prop`; `r a b` means that `a` rewrites to `b` in one step.

* `Confluent r`: any two reducts of one object are joinable (Gorard, arXiv 2004.14810,
  Definitions 7 and 8).
* `LocallyConfluent r`: any two one-step reducts of one object are joinable. The glossary of
  wolframphysics.org calls a pair of one-step reducts a branch pair.
* `Terminating r`: there is no infinite chain of steps, as the well-foundedness of the converse.
* The `From` forms restrict each property to the objects reachable from a start, so that it can
  hold for one initial condition and fail for another.
* `newman_from` and `newman`: a terminating, locally confluent relation is confluent.
-/

namespace WolframPhysics

open Relation

variable {α : Type*} {r : α → α → Prop}

/-- Any two reducts of one object are joinable. -/
def Confluent (r : α → α → Prop) : Prop :=
  ∀ ⦃a b c⦄, ReflTransGen r a b → ReflTransGen r a c → Join (ReflTransGen r) b c

/-- Any two one-step reducts of one object are joinable. -/
def LocallyConfluent (r : α → α → Prop) : Prop :=
  ∀ ⦃a b c⦄, r a b → r a c → Join (ReflTransGen r) b c

/-- No infinite chain of steps: the converse of `r` is well-founded. -/
def Terminating (r : α → α → Prop) : Prop :=
  WellFounded fun b a => r a b

/-- An object with no step out of it. -/
def NormalForm (r : α → α → Prop) (a : α) : Prop :=
  ∀ b, ¬ r a b

/-- Confluence on the objects reachable from `s`. -/
def ConfluentFrom (r : α → α → Prop) (s : α) : Prop :=
  ∀ ⦃a b c⦄, ReflTransGen r s a → ReflTransGen r a b → ReflTransGen r a c →
    Join (ReflTransGen r) b c

/-- Local confluence on the objects reachable from `s`. -/
def LocallyConfluentFrom (r : α → α → Prop) (s : α) : Prop :=
  ∀ ⦃a b c⦄, ReflTransGen r s a → r a b → r a c → Join (ReflTransGen r) b c

/-- No infinite chain of steps starts at `s`. -/
def TerminatingFrom (r : α → α → Prop) (s : α) : Prop :=
  Acc (fun b a => r a b) s

theorem Confluent.confluentFrom (h : Confluent r) (s : α) : ConfluentFrom r s :=
  fun _ _ _ _ hab hac => h hab hac

theorem LocallyConfluent.locallyConfluentFrom (h : LocallyConfluent r) (s : α) :
    LocallyConfluentFrom r s :=
  fun _ _ _ _ hab hac => h hab hac

theorem Terminating.terminatingFrom (h : Terminating r) (s : α) : TerminatingFrom r s :=
  WellFounded.apply h s

theorem Confluent.locallyConfluent (h : Confluent r) : LocallyConfluent r :=
  fun _ _ _ hab hac => h (ReflTransGen.single hab) (ReflTransGen.single hac)

/-- Confluence gives local confluence: every branch pair of a confluent system resolves. -/
theorem ConfluentFrom.locallyConfluentFrom {s : α} (h : ConfluentFrom r s) :
    LocallyConfluentFrom r s :=
  fun _ _ _ hsa hab hac => h hsa (ReflTransGen.single hab) (ReflTransGen.single hac)

/-- An object reachable from an object with no infinite chain has none either. -/
theorem acc_of_reflTransGen {s a : α} (hs : Acc (fun b a => r a b) s)
    (h : ReflTransGen r s a) : Acc (fun b a => r a b) a := by
  induction h with
  | refl => exact hs
  | tail _ hbc ih => exact ih.inv hbc

/-- The induction behind Newman's lemma, on the accessibility of the object rewritten. -/
theorem join_of_acc {s : α} (hl : LocallyConfluentFrom r s) {a : α}
    (ha : Acc (fun b a => r a b) a) :
    ReflTransGen r s a → ∀ ⦃b c⦄, ReflTransGen r a b → ReflTransGen r a c →
      Join (ReflTransGen r) b c := by
  induction ha with
  | intro a _ ih =>
    intro hsa b c hab hac
    obtain rfl | ⟨b₁, hab₁, hb₁b⟩ := hab.cases_head
    · exact ⟨c, hac, ReflTransGen.refl⟩
    obtain rfl | ⟨c₁, hac₁, hc₁c⟩ := hac.cases_head
    · exact ⟨b, ReflTransGen.refl, ReflTransGen.head hab₁ hb₁b⟩
    obtain ⟨d, hb₁d, hc₁d⟩ := hl hsa hab₁ hac₁
    obtain ⟨e, hbe, hde⟩ := ih b₁ hab₁ (hsa.tail hab₁) hb₁b hb₁d
    obtain ⟨f, hcf, hef⟩ := ih c₁ hac₁ (hsa.tail hac₁) hc₁c (hc₁d.trans hde)
    exact ⟨f, hbe.trans hef, hcf⟩

/-- Newman's lemma, from a start: terminating and locally confluent on the objects reachable
from `s` gives confluent on them.
Settles: NewmansLemma (1), MultiwayInvarianceImpliesCausalInvariance (1), TerminatingBranchPairConvergenceIffCausalInvariance (2), GlossaryConfluenceSimplifiedCausalInvariance (3), CausalInvarianceVersusConfluence (1) -/
theorem newman_from {s : α} (ht : TerminatingFrom r s) (hl : LocallyConfluentFrom r s) :
    ConfluentFrom r s :=
  fun _ _ _ hsa hab hac => join_of_acc hl (acc_of_reflTransGen ht hsa) hsa hab hac

/-- Newman's lemma: a terminating, locally confluent relation is confluent.
Settles: NewmansLemma (1), TotalCausalInvarianceIsConfluence (1), ChurchRosserAndCausalInvariance (4) -/
theorem newman (ht : Terminating r) (hl : LocallyConfluent r) : Confluent r :=
  fun a _ _ hab hac =>
    join_of_acc (s := a) (hl.locallyConfluentFrom a) (WellFounded.apply ht a) ReflTransGen.refl hab hac

/-- A normal form rewrites only to itself. -/
theorem NormalForm.eq_of_reflTransGen {a b : α} (ha : NormalForm r a)
    (h : ReflTransGen r a b) : a = b := by
  obtain rfl | ⟨c, hac, _⟩ := h.cases_head
  · rfl
  · exact absurd hac (ha c)

/-- Confluence gives unique normal forms: two normal forms reachable from the start are equal. -/
theorem ConfluentFrom.eq_of_normalForm {s b c : α} (h : ConfluentFrom r s)
    (hb : ReflTransGen r s b) (hc : ReflTransGen r s c) (nb : NormalForm r b)
    (nc : NormalForm r c) : b = c := by
  obtain ⟨d, hbd, hcd⟩ := h ReflTransGen.refl hb hc
  exact (nb.eq_of_reflTransGen hbd).trans (nc.eq_of_reflTransGen hcd).symm

/-- Terminating and locally confluent gives unique normal forms. -/
theorem eq_of_normalForm_of_terminatingFrom {s b c : α} (ht : TerminatingFrom r s)
    (hl : LocallyConfluentFrom r s) (hb : ReflTransGen r s b) (hc : ReflTransGen r s c)
    (nb : NormalForm r b) (nc : NormalForm r c) : b = c :=
  (newman_from ht hl).eq_of_normalForm hb hc nb nc

/-! ## Joinability within a number of steps -/

/-- `StepsIn r n a b`: `a` rewrites to `b` in exactly `n` steps. -/
inductive StepsIn (r : α → α → Prop) : Nat → α → α → Prop
  | refl (a : α) : StepsIn r 0 a a
  | head {n : Nat} {a b c : α} : r a b → StepsIn r n b c → StepsIn r (n + 1) a c

/-- `a` and `b` have a common reduct reached in at most `k` steps from each. -/
def JoinableWithin (r : α → α → Prop) (k : Nat) (a b : α) : Prop :=
  ∃ c m n, m ≤ k ∧ n ≤ k ∧ StepsIn r m a c ∧ StepsIn r n b c

theorem StepsIn.reflTransGen {n : Nat} {a b : α} (h : StepsIn r n a b) : ReflTransGen r a b := by
  induction h with
  | refl a => exact ReflTransGen.refl
  | head hab _ ih => exact ReflTransGen.head hab ih

theorem exists_stepsIn_of_reflTransGen {a b : α} (h : ReflTransGen r a b) :
    ∃ n, StepsIn r n a b := by
  induction h using ReflTransGen.head_induction_on with
  | refl => exact ⟨0, StepsIn.refl _⟩
  | head hac _ ih =>
    obtain ⟨n, hn⟩ := ih
    exact ⟨n + 1, StepsIn.head hac hn⟩

theorem JoinableWithin.join {k : Nat} {a b : α} (h : JoinableWithin r k a b) :
    Join (ReflTransGen r) a b := by
  obtain ⟨c, _, _, _, _, hac, hbc⟩ := h
  exact ⟨c, hac.reflTransGen, hbc.reflTransGen⟩

/-- Joinable is joinable within some number of steps. -/
theorem join_iff_exists_joinableWithin {a b : α} :
    Join (ReflTransGen r) a b ↔ ∃ k, JoinableWithin r k a b := by
  constructor
  · rintro ⟨c, hac, hbc⟩
    obtain ⟨m, hm⟩ := exists_stepsIn_of_reflTransGen hac
    obtain ⟨n, hn⟩ := exists_stepsIn_of_reflTransGen hbc
    exact ⟨max m n, c, m, n, Nat.le_max_left m n, Nat.le_max_right m n, hm, hn⟩
  · rintro ⟨k, hk⟩
    exact hk.join

/-! ## Local confluence without termination

The standard four objects `b → a`, `b → c`, `c → b`, `c → d`: every branch pair resolves, yet `b`
has the two normal forms `a` and `d`. -/

/-- The four objects of the standard example. -/
inductive FourObjects
  | a | b | c | d
  deriving DecidableEq

/-- The steps `b → a`, `b → c`, `c → b` and `c → d`. -/
inductive FourStep : FourObjects → FourObjects → Prop
  | ba : FourStep .b .a
  | bc : FourStep .b .c
  | cb : FourStep .c .b
  | cd : FourStep .c .d

theorem fourStep_locallyConfluent : LocallyConfluent FourStep := by
  have hca : ReflTransGen FourStep .c .a := ReflTransGen.head .cb (ReflTransGen.single .ba)
  have hbd : ReflTransGen FourStep .b .d := ReflTransGen.head .bc (ReflTransGen.single .cd)
  intro x y z hxy hxz
  cases hxy <;> cases hxz <;>
    first
    | exact ⟨_, ReflTransGen.refl, ReflTransGen.refl⟩
    | exact ⟨_, ReflTransGen.refl, hca⟩
    | exact ⟨_, hca, ReflTransGen.refl⟩
    | exact ⟨_, ReflTransGen.refl, hbd⟩
    | exact ⟨_, hbd, ReflTransGen.refl⟩

theorem fourStep_not_confluent : ¬ Confluent FourStep := by
  intro h
  have hba : ReflTransGen FourStep .b .a := ReflTransGen.single .ba
  have hbd : ReflTransGen FourStep .b .d := ReflTransGen.head .bc (ReflTransGen.single .cd)
  have na : NormalForm FourStep .a := fun y hy => by cases hy
  have nd : NormalForm FourStep .d := fun y hy => by cases hy
  exact absurd ((h.confluentFrom .b).eq_of_normalForm hba hbd na nd) (by decide)

/-- Without termination local confluence does not give confluence.
Settles: LocalConfluenceStrictlyWeaker (1), SemiConfluenceAWeakeningOfConfluence (1) -/
theorem not_locallyConfluent_imp_confluent :
    ¬ ∀ (α : Type) (r : α → α → Prop), LocallyConfluent r → Confluent r :=
  fun h => fourStep_not_confluent (h _ _ fourStep_locallyConfluent)

end WolframPhysics
