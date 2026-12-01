# k8s-browser-base Specification

## Purpose

The shared Kubernetes Kustomize base of the Playwright browser server, which gives each client its own browser over a WebSocket.

## Requirements

### Requirement: The browser base has no environment value and passes the checks
The base `k8s/bases/browser/` SHALL omit `metadata.namespace`, SHALL pin its image by tag and digest under `images:`, and SHALL declare one ingress and one egress NetworkPolicy. The ingress policy SHALL admit only pods with the label `browser-client: "true"` on TCP 3000, and the egress policy SHALL allow DNS and public TCP 80 and 443 only.

#### Scenario: The test overlay passes the Kubernetes validation
- **WHEN** the job `K8s run` validates `k8s/tests/browser` with `kubeconform -strict`, `kube-linter` and `trivy config`
- **THEN** each check exits 0

### Requirement: The server serves only on the secret path and logs none
Deployment `browser` MUST stop with a message that names key `ws-path` of Secret `browser` when the value is empty, and MUST NOT write the path to its log.

#### Scenario: A local run with the controls of the pod
- **WHEN** a person runs the commands of the rendered Deployment in the pinned image with a read-only root file system as user 1001, connects a client, and reads the container log
- **THEN** `GET /` answers 200, a wrong path is refused, the client with the path gets a browser, and the log holds no path
- **AND** with no value the container exits with the message that names the key

### Requirement: The image and the lock name one release
The tag of each image of Deployment `browser`, `package.json` and `package-lock.json` MUST name one release of Playwright.

#### Scenario: One pin moves alone
- **WHEN** a person runs `mise exec -- tests/test-browser-base.sh`
- **THEN** it exits 0 on the base, and it shows that a render with another image tag or another lock fails the check
