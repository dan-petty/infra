# Design

## Decisions
- A request timeout of 30 seconds, a body of 4 MiB and 200 concurrent requests for each proxy replica are the defaults. A route policy replaces a field.
- The limits of the rate for each client stay as they are.

## Rejected alternatives
- A global rate limit service: it counts the requests of all replicas, but it needs a new service and does not limit concurrent requests.
- Waiting for v1.9: the owner chose to move first.
