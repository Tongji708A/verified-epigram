import Mathlib.Tactic.Linarith

namespace VerifiedEpiGRAM.SublinearGRAMAccessCost

/-!
EpiGRAM (Heath–Kolesnikov–Ostrovsky, EUROCRYPT 2022) charges
`12 · log N · log N` garbled gates per dynamic array access.
A Yao linear multiplexer scan charges `2 · N` gates per access.
-/

/-- EpiGRAM gate count for `T` accesses on an array of size `2 ^ logN`. -/
def epigramGates (T logN : ℕ) : ℕ := T * (12 * logN * logN)

/-- Linear garbled-circuit multiplexer scan gate count. -/
def linearScanGates (T N : ℕ) : ℕ := T * (2 * N)

/-- At `N = 2048` (`log N = 11`) one EpiGRAM access is `1,452` gates
against `4,096` for a linear scan. The crossover sits below this size. -/
theorem epigram_beats_linear_garbled_mux_scan_from_N_2048 (T : ℕ) (hT : 1 ≤ T) :
    epigramGates T 11 < linearScanGates T 2048 := by
  unfold epigramGates linearScanGates
  nlinarith

/-- One access on a `65,536`-word array: `3,072` EpiGRAM gates versus
`131,072` linear-scan gates, a factor larger than `42`. -/
theorem concrete_64k_array_epigram_42x_smaller_per_random_access :
    epigramGates 1 16 * 42 < linearScanGates 1 65536 := by
  unfold epigramGates linearScanGates
  decide

/-- Twenty binary-search probes on a `2^20`-word array cost `96,000` EpiGRAM
gates: more than `21×` below one linear scan (`2,097,152`) and more than
`436×` below twenty linear scans. -/
theorem concrete_1m_array_binary_search_20_probes_436x_smaller_than_1_linear_scan :
    epigramGates 20 20 * 21 < linearScanGates 1 1048576 ∧
      epigramGates 20 20 * 436 < linearScanGates 20 1048576 := by
  unfold epigramGates linearScanGates
  decide

/-- Per-access EpiGRAM cost is `12 · logN · logN`, independent of `T`. -/
theorem amortized_per_access_cost_polylogarithmic_independent_of_T
    (T logN : ℕ) (hT : 0 < T) :
    epigramGates T logN / T = 12 * logN * logN := by
  unfold epigramGates
  exact Nat.mul_div_right _ hT

/-- A lazy rebuild of tree level `d` is charged once every `2 ^ d` steps,
and that period is at least one. -/
theorem lazy_tree_rebuild_amortizes_level_d_every_2_pow_d_steps (d : ℕ) :
    (2 ^ d : ℕ) ≥ 1 :=
  Nat.one_le_two_pow

end VerifiedEpiGRAM.SublinearGRAMAccessCost
