# retention-window
#
# Given a reference instant and a retention period, work out the cutoff below
# which data is eligible for deletion, and (optionally) classify a set of
# timestamped items as keep vs. delete.
#
# Everything is computed from inputs with timeadd/formatdate, so there is no
# dependency on timestamp() inside the module and plans are reproducible for a
# fixed `now`. We stay on the >= 1.3 baseline by NOT using timecmp (1.5+):
# each timestamp is normalized to a UTC "YYYYMMDDhhmmss" integer via formatdate,
# and those integers compare chronologically with plain numeric operators.

locals {
  # Convert the retention period (+ grace) into an hour offset that timeadd
  # understands. timeadd has no day unit, so days are folded into hours.
  window_hours = var.retention_days * 24
  total_hours  = local.window_hours + var.grace_hours

  # The boundary of the retention window: keep everything at or after this.
  window_start = timeadd(var.now, "-${local.window_hours}h")

  # The deletion cutoff includes the grace period: only items strictly older
  # than this are eligible for deletion.
  delete_cutoff = timeadd(var.now, "-${local.total_hours}h")

  # Canonical sortable form: a UTC "YYYYMMDDhhmmss" integer. formatdate always
  # normalizes to UTC, so these compare chronologically as numbers regardless of
  # the offset the caller supplied. e.g. 2026-01-15T00:00:00Z -> 20260115000000.
  sort_fmt   = "YYYYMMDDhhmmss"
  cutoff_key = tonumber(formatdate(local.sort_fmt, local.delete_cutoff))

  candidate_keys = {
    for k, ts in var.candidate_timestamps : k => tonumber(formatdate(local.sort_fmt, ts))
  }

  # An item is eligible for deletion when its key is strictly less than the
  # cutoff key (i.e. it is older than now - retention - grace).
  eligible_for_deletion = [
    for k, kk in local.candidate_keys : k if kk < local.cutoff_key
  ]

  within_window = [
    for k, kk in local.candidate_keys : k if kk >= local.cutoff_key
  ]
}
