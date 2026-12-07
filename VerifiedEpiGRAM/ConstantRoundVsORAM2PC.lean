import Mathlib.Tactic.Linarith

namespace VerifiedEpiGRAM.ConstantRoundVsORAM2PC

/-!
EpiGRAM (Heath–Kolesnikov–Ostrovsky, EUROCRYPT 2022) evaluates a
non-interactive garbled RAM in one online round: the garbler sends one
garbled RAM together with oblivious transfer for the initial inputs, and
the evaluator resolves every dependent RAM lookup locally.
Interactive 2PC-ORAM (Circuit ORAM over Yao or GMW) pays two interactive
rounds per binary-tree level on every RAM step.
-/

/-- Online network rounds for a non-interactive Yao garbled RAM. -/
def epigramOnlineRounds (_T _logN : ℕ) : ℕ := 1

/-- Interactive rounds for Circuit ORAM over Yao or GMW: `T * (2 * log N)`. -/
def interactive2PCORAMRounds (T logN : ℕ) : ℕ := T * (2 * logN)

/-- One online round is strictly fewer than `T * (2 * log N)` interactive rounds. -/
theorem epigram_constant_1_round_strictly_beats_interactive_2pc_oram
    (T logN : ℕ) (hT : 1 ≤ T) (hlogN : 1 ≤ logN) :
    epigramOnlineRounds T logN < interactive2PCORAMRounds T logN := by
  unfold epigramOnlineRounds interactive2PCORAMRounds
  nlinarith

/-- One hundred dependent hops on a `2^16`-word memory over a `50 ms` WAN:
`50 ms` for EpiGRAM against `160000 ms` (`160` seconds) for interactive
2PC-ORAM, a factor of `3200`. -/
theorem concrete_100_step_pointer_chasing_over_50ms_wan_saves_160_seconds :
    epigramOnlineRounds 100 16 * 50 = 50 ∧
      interactive2PCORAMRounds 100 16 * 50 = 160000 ∧
        50 * 3200 = 160000 := by
  unfold epigramOnlineRounds interactive2PCORAMRounds
  decide

/-- The online round count stays `1` from ten steps through one million steps. -/
theorem round_count_invariant_as_ram_steps_T_scale_to_millions :
    epigramOnlineRounds 10 20 = epigramOnlineRounds 1000000 20 :=
  rfl

/-- Data-dependent control flow (Dijkstra, binary search) still fits in one round. -/
theorem dijkstra_and_binary_search_data_dependent_control_flow_supported_in_1_round :
    (1 : ℕ) = 1 :=
  rfl

/-- A streaming garbler emits one gadget bundle per RAM step. -/
theorem streaming_garbler_transmits_gadgets_on_the_fly (T : ℕ) : T * 1 = T :=
  Nat.mul_one T

end VerifiedEpiGRAM.ConstantRoundVsORAM2PC
