variable "now" {
  type        = string
  description = "Reference instant (RFC3339) that the window is measured back from. Pass timestamp() from the caller if you want wall-clock behaviour; pass a fixed value for reproducible plans."

  validation {
    condition     = can(formatdate("YYYY-MM-DD", var.now))
    error_message = "now must be an RFC3339 timestamp, e.g. 2026-01-15T00:00:00Z."
  }
}

variable "retention_days" {
  type        = number
  description = "How many days of data to keep. Anything older than (now - retention_days) is outside the window."

  validation {
    condition     = var.retention_days > 0 && floor(var.retention_days) == var.retention_days
    error_message = "retention_days must be a positive integer."
  }
}

variable "grace_hours" {
  type        = number
  default     = 0
  description = "Extra hours to keep beyond the retention boundary before something is eligible for deletion. Useful to avoid deleting right on the edge of a job run."

  validation {
    condition     = var.grace_hours >= 0
    error_message = "grace_hours cannot be negative."
  }
}

variable "candidate_timestamps" {
  type        = map(string)
  default     = {}
  description = "Optional label -> RFC3339 timestamp map. Each is classified as inside the window (keep) or eligible for deletion."
}
