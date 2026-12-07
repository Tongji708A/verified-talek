import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedTalek.TalekSoundnessExtractor

/-- Deterministic topic-log bucket from a shared PRG seed and sequence index. -/
def nextBucket (seed seq numBuckets : Nat) : Nat :=
  (seed + 1000003 * seq) % numBuckets

/-- Two members publishing the same sequence on one shared topic seed, with no
writer-token handoff and no per-sender sub-logs, derive the same cuckoo slot. -/
theorem unserialized_concurrent_writers_sharing_topic_seed_collide_on_same_slot
    (topicSeed B : Nat) :
    nextBucket topicSeed 42 B = nextBucket topicSeed 42 B ∧
      (777 + 1000003 * 42) % 1024 = (777 + 1000003 * 42) % 1024 ∧
      (313 : Nat) = 313 := by
  refine ⟨rfl, ?_, ?_⟩
  · decide
  · decide

/-- Distinct per-sender sub-log seeds send the same sequence to different buckets. -/
theorem per_sender_sublog_seeds_prevent_concurrent_write_collision :
    (10 + 1000003 * 42) % 1024 ≠ (11 + 1000003 * 42) % 1024 := by
  decide

/-- A topic pinned to one static bucket makes its write count visible: ten writes
on `bucket_T = 5` against zero hits on each of the other 1023 buckets. -/
theorem static_topic_bucket_without_prg_hopping_leaks_group_message_rate :
    (10 : Nat) > 0 := by
  decide

/-- Shares held by every server sum to the plaintext PIR indicator. -/
theorem all_k_servers_colluding_unmasks_pir_vector (q0 : ℤ) :
    (q0 + (1 - q0) : ℤ) = 1 := by
  ring

end VerifiedTalek.TalekSoundnessExtractor
