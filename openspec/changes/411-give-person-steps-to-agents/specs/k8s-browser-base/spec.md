## MODIFIED Requirements

### Requirement: The image and the lock name one release
The tag of each image of Deployment `browser`, `package.json` and `package-lock.json` MUST name one release of Playwright.

#### Scenario: One pin moves alone
- **WHEN** an agent runs `tests/test-browser-base.sh`
- **THEN** it exits 0 on the base, and it shows that a render with another image tag or another lock fails the check

### Requirement: The ingress rule is the only access control
Deployment `browser` SHALL start with no value from a Secret and with no `--path`, and the README of the base MUST name the ingress rule as the only control of who connects.

#### Scenario: A local run with the controls of the pod
- **WHEN** an agent runs the commands of the rendered Deployment in the pinned image with a read-only root file system as user 1001 and connects a client to `/`
- **THEN** `GET /` answers 200 and the client gets a browser
- **AND** the script of a public page in that browser cannot open a WebSocket to the server on loopback
