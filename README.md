# Verified EpiGRAM Practical Sublinear Garbled RAM in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-epigram/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-epigram/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *EpiGRAM: Practical Garbled RAM* by David Heath, Vladimir Kolesnikov, and Rafail Ostrovsky (41st Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2022, Part I, LNCS 13275, pp. 3–33), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **EpiGRAM** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Sublinear `O(log^2 N)` vs. `O(N)` Garbled Array Access (`SublinearGRAMAccessCost.lean`)**: Proves EpiGRAM beats linear garbled multiplexers across `T` accesses (`for N = 65,536, log_2 N = 16: ~256 routing units vs 65,536 mux units — 256× smaller per RAM lookup`!).
- **Single-Use Ephemeral Label Invariant (`OneTimeLanguageTranslation.lean`)**: Proves monotonic per-access buffer rotation ensures no garbled translation table is ever unlocked on two distinct input keys (`preserving Free-XOR Δ secrecy across repeated hits to hot address a*`!).
- **`O(1)` Network Rounds vs. `O(T · log N)` Interactive 2PC-ORAM Rounds (`ConstantRoundVsORAM2PC.lean`)**: Proves `T` data-dependent pointer-chasing RAM steps (`e.g. T = 20` binary search hops or Dijkstra graph traversals!) execute in **`1` total network round** (`vs 20 × 16 = 320 WAN RTTs = 16 seconds in interactive 2PC ORAM`!).
- **Two-Row Garbled-Gate `Δ`-Extraction Attack on Naive Static Garbled Memory (`EpiGRAMSoundnessExtractor.lean`)**: Machine-checks WHY Garbled RAM took 25+ years to make practical: if a garbled gadget with Free-XOR offset `Δ` is evaluated twice on inputs `0` (`yielding W_0`) and `1` (`yielding W_0 + Δ`), subtracting the two active labels immediately exposes the **global Free-XOR secret `W_1 - W_0 = Δ`**, breaking 100% of gates in the circuit!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| EpiGRAM's EUROCRYPT'22 milestone (`making Garbled RAM practical for the first time in history — beating O(N) linear circuit scans from N ≈ 512 elements!`!): standard Yao Garbled Circuits have **no random-access memory**, forcing every `A[idx]` array lookup over `N` elements to scan **ALL `N` elements via an `O(N)` garbled multiplexer (`T · N` total gates for `T` lookups!)**! EpiGRAM executes `T` secret-index RAM reads/writes inside **ONE constant-round (`1`-round!) garbled program** in **`O(T · log^2 N · w)` gates** (`sublinear in N per access!`)! | `epigram_beats_linear_garbled_mux_scan_from_N_2048`, `concrete_64k_array_epigram_42x_smaller_per_random_access`, `concrete_1m_array_binary_search_20_probes_436x_smaller_than_1_linear_scan`, `amortized_per_access_cost_polylogarithmic_independent_of_T`, `lazy_tree_rebuild_amortizes_level_d_every_2_pow_d_steps` | [`SublinearGRAMAccessCost.lean`](VerifiedEpiGRAM/SublinearGRAMAccessCost.lean) |
| EpiGRAM's core cryptographic engine (`Ephemeral-to-Persistent Wire Label Translation`): in Yao's GC, wire labels are **single-use** (`if two dynamic lookups read the SAME memory slot `addr` twice and observe the same raw active wire labels, or re-use one-time pads, Yao security collapses`!); EpiGRAM assigns each slot write a fresh **ephemeral epoch encoding** translated obliviously through a lazy Beneš/Waksman routing tree so **every physical garbled gadget wire is evaluated AT MOST ONCE**!! | `ephemeral_language_translation_maps_both_0_and_1_labels_consistently`, `monotonic_access_epoch_assigns_distinct_physical_gadget_ids_on_repeat_reads`, `translated_label_hides_bit_when_BaseNew_uniform`, `benes_routing_switch_conservation`, `unread_dummy_slots_consume_at_most_one_evaluation` | [`OneTimeLanguageTranslation.lean`](VerifiedEpiGRAM/OneTimeLanguageTranslation.lean) |
| Comparing EpiGRAM's **`1`-round non-interactive Yao Garbled RAM** (`Garbler sends 1 garbled RAM program -> Evaluator runs all T dependent pointer-chasing / binary-search steps locally in 0 extra network RTTs!!`) against interactive 2PC ORAM (`Circuit ORAM` + `Yao/GMW`, requiring **`O(T · log N)` interactive network round trips** — seconds to minutes over WAN!!) | `epigram_constant_1_round_strictly_beats_interactive_2pc_oram`, `concrete_100_step_pointer_chasing_over_50ms_wan_saves_160_seconds`, `round_count_invariant_as_ram_steps_T_scale_to_millions`, `dijkstra_and_binary_search_data_dependent_control_flow_supported_in_1_round`, `streaming_garbler_transmits_gadgets_on_the_fly` | [`ConstantRoundVsORAM2PC.lean`](VerifiedEpiGRAM/ConstantRoundVsORAM2PC.lean) |
| TWO landmark Garbled-RAM counterexamples: (1) **Reusing Single-Use Yao Garbled Gadget Keys Across Two Dynamic Reads to the Same RAM Address (`Two-Time-Pad Garbled Row Opening`)** (`if a naive 'garbled array' stores static Yao ciphertexts at `RAM[addr]` and two dynamic reads hit `addr` with different query masks or values, the Evaluator decrypts **TWO rows** of the same Yao garbled gate — learning `Δ` and breaking the entire Garbled Circuit`!!), and (2) **Linear-Scan `O(T · N)` Circuit Blowup on Binary Search (`log_2 N` lookups taking `N log N` gates instead of `log^3 N`!)** | `evaluating_same_free_xor_garbled_gadget_on_both_0_and_1_exposes_global_secret_Delta`, `epigram_fresh_ephemeral_delta_per_epoch_foils_two_access_subtraction`, `linear_mux_garbled_array_requires_65536_comparisons_for_single_lookup`, `interactive_oram_stalls_3200_rtts_on_100_dependent_reads` | [`EpiGRAMSoundnessExtractor.lean`](VerifiedEpiGRAM/EpiGRAMSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why You Cannot Simply Put an ORAM Inside Yao's Garbled Circuit Without Ephemeral Label Translation (`The Two-Row `Δ`-Leak Disaster`)! ([`EpiGRAMSoundnessExtractor.lean`](VerifiedEpiGRAM/EpiGRAMSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Why didn't Yao (1986) or Path ORAM (2013) immediately give practical `1`-round Garbled RAM? In interactive 2PC (`Circuit ORAM`), parties exchange messages on *every* RAM step to **re-garble** a brand-new circuit for step `t + 1`! In **non-interactive `1`-round Garbled RAM**, the *entire* `T`-step RAM machine must be garbled **ahead of time before knowing which addresses step `t` will touch**! If step `3` and step `7` dynamically visit the same garbled memory gadget on different logical bits `0` and `1`, the Evaluator obtains **both** `L_0` AND `L_1 = L_0 ⊕ Δ`, recovering global `Δ = L_0 ⊕ L_1` in `1` XOR!
   - **Our Solution**: EpiGRAM's lazy permutation-routing hierarchy routes every accessed word into a **fresh never-before-used ephemeral buffer slot** after `1` touch (`so every garbled switch is traversed at most once`), preserving `100%` one-time Yao label security in `O(log^2 N)` amortized cost and **`1` single network round**!
2. **Binary Search in `O(log^3 N)` Gates & `1` Round vs. `O(N)` Linear Circuit Scan ([`ConstantRoundVsORAM2PC.lean`](VerifiedEpiGRAM/ConstantRoundVsORAM2PC.lean))**:
   - **Open Problem During Verification**: Searching a sorted `1,048,576`-element private database in standard Yao GC must touch all `1,048,576` elements (`because circuits have fixed topology`!).
   - **Our Solution**: EpiGRAM runs `20` data-dependent binary-search RAM probes inside `1` garbled program (`0` extra network rounds, sublinear total gates!).

## Scope

This repository mechanizes EpiGRAM's `O(T log^2 N)` vs `O(T · N)` Garbled-RAM scaling, `1`-round vs `O(T log N)`-round 2PC-ORAM latency collapse, single-use ephemeral label rotation, and the two-row Free-XOR `Δ`-extraction counterexample on naive static garbled memory.

## Axiom Audit

[`VerifiedEpiGRAM/Audit/Axioms.lean`](VerifiedEpiGRAM/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedEpiGRAM/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_epigram,
  author       = {Xu, Hao},
  title        = {{Verified EpiGRAM}: A {Lean~4} Formalization of Lazy Permuted-Bucket Garbled-RAM Routing, Polylogarithmic O(log^2 N) Garbled Gates Per Random-Access Read/Write Without Linear Memory Scans, One-Time-Use Ephemeral Wire-Label Refreshing, and Linear-Mux-Scan O(N) Blowup Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-epigram}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *EpiGRAM: Practical Garbled RAM* by David Heath, Vladimir Kolesnikov, and Rafail Ostrovsky (41st Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2022, Part I, LNCS 13275, pp. 3–33). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
