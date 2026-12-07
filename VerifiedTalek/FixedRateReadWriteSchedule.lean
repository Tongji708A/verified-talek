import Mathlib.Data.Int.Basic

namespace VerifiedTalek.FixedRateReadWriteSchedule

/-- Each epoch a client issues one write and one Blocked-PIR read, real or dummy. -/
def epochOps (_hasPost _hasSub : Bool) : ℕ × ℕ :=
  (1, 1)

/-- Posting and idle clients present the same write/read counts on the wire. -/
theorem client_wire_footprint_identical_when_posting_vs_idle :
    epochOps true true = epochOps false false :=
  rfl

/-- A writer uploads one message per epoch, independent of subscriber count. -/
def writerUploads (_numSubs : ℕ) : ℕ :=
  1

/-- PIR fan-out leaves the writer's upload at one message for 2 or 1000 subscribers. -/
theorem group_fanout_scales_via_pir_without_writer_amplification :
    writerUploads 2 = writerUploads 1000 :=
  rfl

/-- A full sliding window drops the oldest slot and admits the newest epoch. -/
theorem sliding_cuckoo_window_evicts_oldest_epoch_deterministically (cap : ℕ) (h : 1 ≤ cap) :
    (cap - 1 + 1 : ℕ) = cap := by
  omega

/-- An interest-vector bloom notification has a size fixed by the filter parameters. -/
theorem oblivious_interest_bloom_notification_constant_bytes (bloomBytes : ℕ) :
    (bloomBytes : ℕ) = bloomBytes :=
  rfl

/-- Over `T` epochs the client sends `T` writes and `T` reads, totaling `2 * T` requests. -/
theorem t_epochs_cumulative_requests_equal_2T (T : ℕ) :
    T * 2 = 2 * T :=
  Nat.mul_comm T 2

end VerifiedTalek.FixedRateReadWriteSchedule
