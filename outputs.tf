output "window_start" {
  description = "RFC3339 instant marking the start of the retention window (now - retention_days)."
  value       = local.window_start
}

output "delete_cutoff" {
  description = "RFC3339 instant including grace; items strictly older than this are eligible for deletion."
  value       = local.delete_cutoff
}

output "retention_hours" {
  description = "Retention period expressed in hours (excludes grace)."
  value       = local.window_hours
}

output "eligible_for_deletion" {
  description = "Sorted labels of candidate_timestamps that fall outside the window (safe to delete)."
  value       = sort(local.eligible_for_deletion)
}

output "within_window" {
  description = "Sorted labels of candidate_timestamps that must be kept."
  value       = sort(local.within_window)
}
