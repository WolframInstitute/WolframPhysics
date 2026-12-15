import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Basic

/-!
# No canonical commutation relation in finite dimension

Gorard, Some Quantum Mechanical Properties of the Wolfram Model (PDF p. 22, equation 47, repeated as
equation 123 on p. 45), takes two update events `Â` and `B̂` that do not commute and sets their
commutator to `iħ`: "this allows us to interpret all pairs of single-step updating events Â and B̂
that do not commute as abstract rewriting systems as being canonically-conjugate". At any finite
stage of a multiway system the events act on a finite-dimensional space, and there no two operators
satisfy `[A, B] = c` for a nonzero scalar `c`: the trace of a commutator is 0, the trace of `c`
times the identity on `n` dimensions is `n c`.

Finite-dimensional quantum mechanics has a canonical pair of its own, but in the multiplicative form
of Weyl's clock and shift matrices, `U V = exp(2 π i / d) V U`, not the additive commutator. The
trace argument rules out only the additive form, which is the one equation 47 writes.
-/

namespace WolframPhysics

open Matrix

/-- Over a field of characteristic 0, no two `n × n` matrices, `n > 0`, have a nonzero scalar
multiple of the identity as their commutator. Gorard, Some Quantum Mechanical Properties of the
Wolfram Model, p. 22, equation 47: "this allows us to interpret all pairs of single-step updating
events Â and B̂ that do not commute as abstract rewriting systems as being canonically-conjugate".
Witness: the trace, 0 on the left and `n c` on the right.
Settles: CanonicalCommutationOfUpdateEvents (1) -/
theorem no_canonicalCommutation {K : Type*} [Field K] [CharZero K] {n : ℕ} (hn : 0 < n)
    (A B : Matrix (Fin n) (Fin n) K) {c : K} (hc : c ≠ 0) :
    A * B - B * A ≠ c • (1 : Matrix (Fin n) (Fin n) K) := by
  intro h
  have ht := congrArg Matrix.trace h
  rw [trace_sub, trace_mul_comm A B, sub_self, trace_smul, trace_one, Fintype.card_fin,
    smul_eq_mul] at ht
  exact mul_ne_zero hc (Nat.cast_ne_zero.mpr hn.ne') ht.symm

end WolframPhysics
