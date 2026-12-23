# Design: #638

The chart writes each entry of `extraArgs` as a command flag, so the setting goes beside `log.level`.

## Rejected alternatives

- **Block the egress only.** Rejected: Pyroscope then writes about 2,076 failed log lines each day, and a consumer with no egress rule sends the data.
