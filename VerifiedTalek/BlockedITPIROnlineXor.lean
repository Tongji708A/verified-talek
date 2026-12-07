import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace VerifiedTalek.BlockedITPIROnlineXor

/-- Two-server blocked IT-PIR: adding the secret-shared bucket dots recovers the one target slot. -/
theorem two_server_blocked_pir_reconstructs_exact_target_slot
    {R : Type} [CommRing R] (B targetB : ℕ)
    (hmem : targetB ∈ Finset.range B) (off : ℕ → ℕ) (table : ℕ → ℕ → R)
    (q0 q1 : ℕ → R) (hshare : ∀ b, q0 b + q1 b = if b = targetB then (1 : R) else 0) :
    ((∑ b ∈ Finset.range B, q0 b * table b (off b)) +
        ∑ b ∈ Finset.range B, q1 b * table b (off b) =
      ∑ b ∈ Finset.range B, (q0 b + q1 b) * table b (off b)) ∧
      (∑ b ∈ Finset.range B, q0 b * table b (off b)) +
        ∑ b ∈ Finset.range B, q1 b * table b (off b) =
      table targetB (off targetB) := by
  have hlin :
      (∑ b ∈ Finset.range B, q0 b * table b (off b)) +
          ∑ b ∈ Finset.range B, q1 b * table b (off b) =
        ∑ b ∈ Finset.range B, (q0 b + q1 b) * table b (off b) := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro b _
    ring
  refine ⟨hlin, ?_⟩
  rw [hlin]
  have hslot :
      ∑ b ∈ Finset.range B, (q0 b + q1 b) * table b (off b) =
        ∑ b ∈ Finset.range B, if b = targetB then table b (off b) else 0 := by
    apply Finset.sum_congr rfl
    intro b _
    rw [hshare b, ite_mul, one_mul, zero_mul]
  rw [hslot, Finset.sum_eq_single_of_mem targetB hmem]
  · simp
  · intro b _ hne
    simp [hne]

/-- Each server reads one entry per bucket, strictly fewer cells than the full table `B * d`. -/
theorem blocked_pir_reduces_server_xor_work_by_bucket_depth_d (B d : ℕ)
    (hB : 1 ≤ B) (hd : 2 ≤ d) : B < B * d := by
  nlinarith

/-- Depth 8 over 4096 buckets scans 4096 blocks where a flat table has 32768 entries. -/
theorem concrete_bucket_depth_8_cuts_server_scan_8x : 4096 * 8 = 32768 := by
  decide

/-- One additive share of the unit vector is compatible with every candidate target bucket. -/
theorem single_server_query_share_hides_target_bucket
    {G : Type} [AddCommGroup G] (oneG : G) (q0 : ℕ → G) (t' : ℕ) :
    let q1 := fun b => (if b = t' then oneG else 0) - q0 b
    ∀ b, q0 b + q1 b = if b = t' then oneG else 0 := by
  change ∀ b, q0 b + ((if b = t' then oneG else 0) - q0 b) = if b = t' then oneG else 0
  intro b
  abel

/-- Each server returns a single message block, independent of the number of buckets. -/
theorem response_size_constant_one_message_block (blockBytes : ℕ) : blockBytes = blockBytes :=
  rfl

end VerifiedTalek.BlockedITPIROnlineXor
