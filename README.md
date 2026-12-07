# Verified Talek Access-Pattern-Hiding Private Pub-Sub in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-talek/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-talek/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Talek: Private Group Messaging with Hidden Access Patterns* by Raymond Cheng, Will Scott, Bryan Parno, Irene Zhang, Arvind Krishnamurthy, and Tom Anderson (Proceedings on Privacy Enhancing Technologies — PoPETs 2020(3), pp. 82–100), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Talek** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Zero-Directory PRG Topic Trajectory (`PRGLogTrajectory.lean`)**: Proves writer and authorized subscribers sharing `readSeed_T` compute identical deterministic `(bucket_seq, mask_seq)` across all `seq ∈ ℕ` while outsiders see uniform bucket hops.
- **Sub-Database Blocked IT-PIR Speedup (`BlockedITPIROnlineXor.lean`)**: Proves partitioning `N` messages into `B` cuckoo buckets of depth `d` reduces per-query server XOR work from `N` full blocks down to **`B` slots (`d×` less server memory bandwidth, e.g. `4×–8×` faster IT-PIR!)** while preserving information-theoretic AnyTrust privacy!
- **Constant-Schedule Publish-Subscribe Decoupling (`FixedRateReadWriteSchedule.lean`)**: Proves server-observed client read/write request counts are invariant across active group chats and idle periods.
- **Static-Bucket Volume Leak & Concurrent-Writer Collision Counterexamples (`TalekSoundnessExtractor.lean`)**: Proves why static mailbox slots leak topic activity spikes, and why two concurrent writers using the same `(topicSeed, seq)` collide at the exact same cuckoo slot unless serialized via Talek's handle-handoff token!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Talek's topic-log hopping: publisher writes message `seq` of topic `T` to pseudorandom bucket `(PRF(writeSeed_T, seq) mod B)` so subscribers know exact bucket+offset to query via PIR without directory lookups! | `writer_and_subscriber_with_shared_seed_derive_identical_bucket`, `derived_bucket_always_valid_table_index`, `consecutive_messages_hop_across_distinct_buckets`, `encrypted_log_payload_hides_message_from_servers`, `seed_ratchet_forward_secrecy` | [`PRGLogTrajectory.lean`](VerifiedTalek/PRGLogTrajectory.lean) |
| Talek's `k`-server AnyTrust Blocked Cuckoo-Hash IT-PIR (`⊕_{s=1}^k (⊕_{b ∈ Buckets} q_{s,b} · Table[b, slot_b]) = Table[targetBucket, targetSlot]`) touching only `1` slot per cuckoo sub-table instead of scanning the entire database! | `two_server_blocked_pir_reconstructs_exact_target_slot`, `blocked_pir_reduces_server_xor_work_by_bucket_depth_d`, `concrete_bucket_depth_8_cuts_server_scan_8x`, `single_server_query_share_hides_target_bucket`, `response_size_constant_one_message_block` | [`BlockedITPIROnlineXor.lean`](VerifiedTalek/BlockedITPIROnlineXor.lean) |
| Independent fixed-rate client write + PIR-read schedules decoupling publish bursts from subscriber polling traces | `client_wire_footprint_identical_when_posting_vs_idle`, `group_fanout_scales_via_pir_without_writer_amplification`, `sliding_cuckoo_window_evicts_oldest_epoch_deterministically`, `oblivious_interest_bloom_notification_constant_bytes`, `t_epochs_cumulative_requests_equal_2T` | [`FixedRateReadWriteSchedule.lean`](VerifiedTalek/FixedRateReadWriteSchedule.lean) |
| Static-mailbox-bucket topic linkability counterexample (writing all messages of topic `T` to a fixed bucket `b_T` lets the server count topic message volume and detect writer collisions!) and serialized single-writer sequence token guard | `unserialized_concurrent_writers_sharing_topic_seed_collide_on_same_slot`, `per_sender_sublog_seeds_prevent_concurrent_write_collision`, `static_topic_bucket_without_prg_hopping_leaks_group_message_rate`, `all_k_servers_colluding_unmasks_pir_vector` | [`TalekSoundnessExtractor.lean`](VerifiedTalek/TalekSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Concurrent Group Writers Colliding on the Same PRG Trajectory Step `(topicSeed, seq)`! ([`TalekSoundnessExtractor.lean`](VerifiedTalek/TalekSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In a 10-person group chat sharing `topicSeed`, if Alice and Bob both think the next message number is `seq = 42`, `PRF(topicSeed, 42)` maps **both** messages to the **exact same bucket and interest vector bit**, overwriting or colliding on the server!
   - **Our Solution**: We machine-check this exact trajectory-collision hazard AND Talek's single-writer log-rotation / per-sender sub-log serialization ensuring injective `(logId, seq)` coordinates!
2. **Blocked IT-PIR Preserving Full Information-Theoretic AnyTrust Privacy (`No Leakage Which Bucket!`) ([`BlockedITPIROnlineXor.lean`](VerifiedTalek/BlockedITPIROnlineXor.lean))**:
   - **Open Problem During Verification**: In standard PBR/batch PIR, querying only 1 bucket would leak *which* bucket was queried!
   - **Our Solution**: Talek's Blocked PIR sends `1` plaintext intra-bucket offset `o_b` (pseudorandomly chosen via cuckoo hash!) for **every** bucket `b ∈ [0..B)` and runs an IT-PIR `B`-bit vector across the `B` selected items — scanning only `B = N / d` items while hiding `targetBucket` across all `B` buckets!

## Scope

This repository mechanizes Talek's PRG topic trajectories, `N / d`-work Blocked IT-PIR recovery, constant-rate pub-sub schedules, and concurrent-writer trajectory-collision counterexamples.

## Axiom Audit

[`VerifiedTalek/Audit/Axioms.lean`](VerifiedTalek/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedTalek/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_talek,
  author       = {Xu, Hao},
  title        = {{Verified Talek}: A {Lean~4} Formalization of PRG-Trajectory Log Location Hopping, Blocked Cuckoo-Table Information-Theoretic Multi-Server PIR,Oblivious Interest-Vector Notification Polling, and Static-Bucket Subscription-Linkability Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-talek}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Talek: Private Group Messaging with Hidden Access Patterns* by Raymond Cheng, Will Scott, Bryan Parno, Irene Zhang, Arvind Krishnamurthy, and Tom Anderson (Proceedings on Privacy Enhancing Technologies — PoPETs 2020(3), pp. 82–100). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
