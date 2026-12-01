# Proposal: remove the secret path of the browser base

## Why
The base names a secret WebSocket path as a control (#301). The server gives that path to each caller at `GET /json`, so it stops no client that reaches port 3000, and a web page can put it into the page text that a client reads (#309). The owner decided on 2026-12-01 to remove the path.

## What Changes
- `k8s/bases/browser/deployment.yaml`: the server starts with no `--path`, reads no Secret and writes its stdout to the log.
- The README and the comments of the base name the ingress rule as the only access control.

## Capabilities
### Modified Capabilities
- `k8s-browser-base`: the requirement of the secret path gives way to the requirement of the access control.

## Impact
- **BREAKING** for the endpoint: a client connects to `ws://browser.<namespace>.svc.cluster.local:3000/`. No consumer takes the base yet.
- A consumer creates no Secret.
- The change fits one pull request.

## Feasibility
Confirmed on 2026-12-01 with the pinned image: `GET /json` returns the path. From the script of a public page, `fetch` and a WebSocket to loopback fail with the correct path, so the path is not what blocks them. Chromium 158 blocks them. A navigation of a public page to `http://localhost:3000/json` loads.

## Existing Tool Considered
The change adds no tool and no code. `run-server` has no option that turns off `GET /json`. An authenticating proxy covers a login; the owner rejected it: it adds an image, a token for each client and a person step.
