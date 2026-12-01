## REMOVED Requirements

### Requirement: The server serves only on the secret path and logs none
**Reason**: The server gives the path to each caller at `GET /json`, so the path is no control.
**Migration**: Connect to the path `/`. Delete a Secret `browser` that a consumer created.

## ADDED Requirements

### Requirement: The ingress rule is the only access control
Deployment `browser` SHALL start with no value from a Secret and with no `--path`, and the README of the base MUST name the ingress rule as the only control of who connects.

#### Scenario: A local run with the controls of the pod
- **WHEN** a person runs the commands of the rendered Deployment in the pinned image with a read-only root file system as user 1001 and connects a client to `/`
- **THEN** `GET /` answers 200 and the client gets a browser
- **AND** the script of a public page in that browser cannot open a WebSocket to the server on loopback
