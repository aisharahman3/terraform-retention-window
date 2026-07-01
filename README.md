# retention-window

Computes a data-retention window and classifies timestamped items as *keep* or
*eligible for deletion*. No providers, no resources — just `timeadd`/`formatdate`
arithmetic over the inputs, so it evaluates offline and produces reproducible
plans for a fixed reference time.

Typical use: feed it the ages of snapshots, log partitions, or backup objects and
let it decide which are past the retention boundary, then wire the result into
whatever actually deletes them.

## Reference time

The module never calls `timestamp()` internally. You pass `now` explicitly:

- pass `timestamp()` from the root module for real wall-clock behaviour, or
- pass a fixed RFC3339 value for deterministic tests and plans.

The deletion cutoff is `now - retention_days - grace_hours`. Items strictly older
than the cutoff are eligible for deletion; everything at or after it is kept. The
grace period keeps items a little longer than the strict boundary so a cleanup job
doesn't race the retention edge.

## Compatibility

Comparisons are performed on canonical UTC keys via `formatdate`, so the module
works on Terraform 1.3+ without depending on `timecmp` (added in 1.5).

## Usage

```hcl
module "logs" {
  source         = "../retention-window"
  now            = "2026-01-15T00:00:00Z"
  retention_days = 30
  grace_hours    = 12

  candidate_timestamps = {
    "partition-2025-11" = "2025-11-30T00:00:00Z"
    "partition-2025-12" = "2025-12-20T00:00:00Z"
    "partition-2026-01" = "2026-01-14T00:00:00Z"
  }
}

# module.logs.delete_cutoff         => "2025-12-15T12:00:00Z"
# module.logs.eligible_for_deletion => ["partition-2025-11"]
# module.logs.within_window         => ["partition-2025-12", "partition-2026-01"]
```

## Inputs

| Name                   | Type          | Default | Description                                    |
|------------------------|---------------|---------|------------------------------------------------|
| `now`                  | `string`      | (req.)  | Reference RFC3339 instant.                      |
| `retention_days`       | `number`      | (req.)  | Days of data to keep (positive integer).       |
| `grace_hours`          | `number`      | `0`     | Extra hours kept beyond the boundary.          |
| `candidate_timestamps` | `map(string)` | `{}`    | label -> RFC3339 timestamp to classify.        |

## Outputs

| Name                    | Description                                          |
|-------------------------|------------------------------------------------------|
| `window_start`          | Start of the retention window (excludes grace).      |
| `delete_cutoff`         | Cutoff including grace.                               |
| `retention_hours`       | Retention period in hours.                            |
| `eligible_for_deletion` | Sorted labels safe to delete.                         |
| `within_window`         | Sorted labels to keep.                                |

## Example

[`examples/basic`](examples/basic) validates on its own.

## License

BSD-3-Clause — see [LICENSE](LICENSE).

## Maintainer

Petra Nowak
