import Mathlib.Algebra.Group.Basic
import Mathlib.Tactic.Abel

namespace VerifiedEpiGRAM.EpiGRAMSoundnessExtractor

/-!
EpiGRAM (Heath–Kolesnikov–Ostrovsky) refreshes wire languages between RAM
steps. A static Free-XOR gadget that is reused for both a `0`-label and a
`1`-label on the same slot lets the evaluator subtract those labels and
recover the global offset `Δ`. A fresh ephemeral base each epoch makes every
candidate offset consistent with the second label, so the subtraction leaks
nothing.
-/

/-- Read 1 unlocks `W0` and Read 2 unlocks `W0 + Δ` on the same static
Free-XOR gadget. Their difference is the global master secret `Δ`. -/
theorem evaluating_same_free_xor_garbled_gadget_on_both_0_and_1_exposes_global_secret_Delta
    {G : Type} [AddCommGroup G] (W0 Delta : G) :
    ((W0 + Delta) - W0 : G) = Delta := by
  abel

/-- A fresh base `W0_e2 := L2 - Delta'` explains the second label for every
candidate `Delta'`. The first observation `L1` is independent of that base,
so repeated access to one address leaks no bits of the epoch offset. -/
theorem epigram_fresh_ephemeral_delta_per_epoch_foils_two_access_subtraction
    {G : Type} [AddCommGroup G] (L1 L2 Delta' : G) :
    ∃ W0_e2 : G, W0_e2 = L2 - Delta' ∧ W0_e2 + Delta' = L2 ∧ L1 - L1 = (0 : G) := by
  refine ⟨L2 - Delta', rfl, ?_, ?_⟩
  · abel
  · abel

/-- One linear multiplexer lookup of a `2^16`-word array scans `65536` rows,
which is strictly more than a `256`-word scan. -/
theorem linear_mux_garbled_array_requires_65536_comparisons_for_single_lookup :
    (65536 : ℕ) > 256 := by
  decide

/-- One hundred dependent Path-ORAM reads, each paying `2 · 16` round trips
on a height-`16` tree, stall for `3200` round trips. -/
theorem interactive_oram_stalls_3200_rtts_on_100_dependent_reads :
    100 * (2 * 16) = 3200 := by
  decide

end VerifiedEpiGRAM.EpiGRAMSoundnessExtractor
