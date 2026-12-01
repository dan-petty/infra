# Proposal: add the Playwright browser server base

## Why
The owner decided on 2026-12-01 to replace Crawl4AI with a Playwright browser server and a client in devops-cli (#301). dan-petty/devops-cli#5356 designs the server for devops-cli. dan-petty/devops-cli#7816 then moved the third-party research workloads to bases of infra and removed the image scan workflow that the design extends. So the server belongs in a base of infra.

## What Changes
- `k8s/bases/browser/`: a Deployment, a Service, two NetworkPolicies, the npm lock of the server and a README.
- `k8s/tests/browser/`: the test overlay, which `.github/workflows/ci.yml` adds to `kustomize-roots`.
- `tests/test-browser-base.sh`: the check that the image tag and the npm lock name one release. The job `K8s templates` runs it.
- `.github/renovate.json`: the group `playwright`.

## Capabilities
### New Capabilities
- `k8s-browser-base`: the shared base of the Playwright browser server.

## Impact
- No consumer changes until it takes the base. A consumer creates Secret `browser` with key `ws-path`.
- The base differs from the design of dan-petty/devops-cli#5356 in four points, which design.md gives: the home of the manifests, the client label, the readiness probe and the log of the server.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01 with the pinned image `v1.65.0-noble` in rootless Podman, with a read-only root file system, user 1001, no capability and `no-new-privileges`:
- `npm ci --ignore-scripts` of the lock installs `playwright` 1.65.0 and `playwright-core` 1.65.0.
- `run-server --path` answers `GET /` with 200 and the text `Running`.
- A client of `playwright` 1.65.1 renders a page that needs JavaScript. A wrong path gets HTTP 400. A fifth client waits until its timeout.
- The server prints `Listening on ws://0.0.0.0:3000/<path>` to stdout. With stdout discarded, the log is empty after navigation, and an `EADDRINUSE` error still reaches stderr.
- `id pwuser` in the image gives uid 1001 and gid 1001.

Not confirmed: the pod in a cluster, its peak memory with 4 clients, and the Renovate group on a real update.

## Existing Tool Considered
Playwright `run-server` in the official image covers the need (Apache-2.0, https://playwright.dev/docs/docker). dan-petty/devops-cli#5356 gives the rejected servers. The change builds no server and no image. The only code is the check of the two pins, about 80 lines of shell: no tool compares an image tag with an npm lock. The change deletes no code.
