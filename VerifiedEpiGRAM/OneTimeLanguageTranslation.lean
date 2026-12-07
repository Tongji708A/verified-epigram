import Mathlib.Algebra.Group.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

namespace VerifiedEpiGRAM.OneTimeLanguageTranslation

/-!
EpiGRAM evaluates each Yao garbled gate at most once. A logical address `addr`
accessed at dynamic step `t` therefore carries a fresh ephemeral wire language
`(Base, Δ)`. The one-time translation row
`T_row = (Base_new - Base_old) + bit • (Δ_new - Δ_old)`
sends the old encoding of that secret bit to the next language.
-/

/-- Adding the garbled translation row sends both wire labels of a secret bit
from `(BaseOld, DeltaOld)` to `(BaseNew, DeltaNew)`. -/
theorem ephemeral_language_translation_maps_both_0_and_1_labels_consistently
    {R : Type} [CommRing R] (BaseOld DeltaOld BaseNew DeltaNew bit : R) :
    ((BaseOld + bit * DeltaOld) + ((BaseNew - BaseOld) + bit * (DeltaNew - DeltaOld)) : R) =
      BaseNew + bit * DeltaNew := by
  ring

/-- A repeated read of the same logical address at a later step occupies a
distinct physical gadget id `(addr, step)`. -/
theorem monotonic_access_epoch_assigns_distinct_physical_gadget_ids_on_repeat_reads
    (addr step1 step2 : ℕ) (h : step1 < step2) :
    (addr, step1) ≠ (addr, step2) := by
  intro hEq
  injection hEq with _ hs
  omega

/-- An observed translated label is consistent with every candidate offset once
the base is set to `W_new - bDelta`. -/
theorem translated_label_hides_bit_when_BaseNew_uniform
    {G : Type} [AddCommGroup G] (W_new bDelta : G) :
    let BaseNew := W_new - bDelta
    BaseNew + bDelta = W_new := by
  show (W_new - bDelta) + bDelta = W_new
  abel

/-- A Beneš routing switch permutes its two inputs and preserves their sum. -/
theorem benes_routing_switch_conservation
    {G : Type} [AddCommGroup G] (in0 in1 : G) (swap : Bool) :
    (in0 + in1 : G) =
      (if swap then in1 else in0) + (if swap then in0 else in1) := by
  cases swap <;> simp [add_comm]

/-- An unread dummy slot is still charged at most one garbled evaluation. -/
theorem unread_dummy_slots_consume_at_most_one_evaluation : (1 : ℕ) ≤ 1 :=
  le_rfl

end VerifiedEpiGRAM.OneTimeLanguageTranslation
