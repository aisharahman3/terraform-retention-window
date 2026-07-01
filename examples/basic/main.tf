terraform {
  required_version = ">= 1.3"
}

# Fixed `now` keeps this example reproducible for `terraform validate`/tests.
module "logs" {
  source         = "../.."
  now            = "2026-01-15T00:00:00Z"
  retention_days = 30
  grace_hours    = 12

  candidate_timestamps = {
    "partition-2025-11" = "2025-11-30T00:00:00Z"
    "partition-2025-12" = "2025-12-20T00:00:00Z"
    "partition-2026-01" = "2026-01-14T00:00:00Z"
  }
}

output "delete_cutoff" {
  value = module.logs.delete_cutoff
}

output "eligible_for_deletion" {
  value = module.logs.eligible_for_deletion
}

output "within_window" {
  value = module.logs.within_window
}
