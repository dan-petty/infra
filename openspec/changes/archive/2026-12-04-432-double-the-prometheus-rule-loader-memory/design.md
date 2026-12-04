# Design

## Decisions

- **Double the limit.** The owner rule of 2026-12-04 asks for the double of the allocation after an OOM kill. 256Mi is 2.4 times the peak of 106 MiB.
- **Raise the request in proportion.** A request of 32Mi was 4 times below the limit, so the container ran far under its limit. 64Mi keeps the ratio. The added request is 32Mi, and the nodes have room.
- **Tune down later.** Unused memory goes down only after a quiet period with no OOM kill, in a separate pull request.

## Rejected alternatives

- **Set the limit to a value near the peak, such as 160Mi.** The peak came from one kill on an old pod, so it may not be the real peak. The owner rule asks for a doubling.
- **Keep the request at 32Mi.** The pod stays Burstable far below its limit, and the node can place it with less memory than the sidecar needs.
