# browser

The base `browser` runs one [Playwright](https://github.com/microsoft/playwright) server
(Apache-2.0) in the official image `mcr.microsoft.com/playwright`. A client connects over a
WebSocket and gets its own browser. The base has one ingress rule, an egress rule to public web
pages only.

## Tool comparison

Upstream gives the image and the command `playwright run-server`
([Docker](https://playwright.dev/docs/docker)), and no Helm chart or Kubernetes manifest. This
Kustomize base runs that command. The image holds Node and the browsers, but not the Playwright
package, so an init container installs it from the npm lock `package-lock.json`. The base builds no
image.

## Consumers

- `dan-petty/homelab` (planned).

## Use the base

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: research
resources:
  - https://github.com/dan-petty/infra//k8s/bases/browser?ref=vX.Y.Z
```

## Inputs

| Input | Needed | Content |
| --- | --- | --- |
| Namespace | Yes | Set `namespace:` in the consumer overlay. |
| Client ingress policies | For cross-namespace callers | `browser-perimeter-ingress` admits same-namespace pods with `browser-client: "true"` on TCP 3000. Add an Ingress NetworkPolicy for external client namespaces. |
| Resources / affinity | Optional | Defaults exclude control-plane nodes and allocate 1 Gi request / 4 Gi limit memory (2 CPU limit, 2 Gi ephemeral storage). Patch Deployment `browser`. |

## Connect a client

The endpoint is `ws://browser.<namespace>.svc.cluster.local:3000/`. A client uses
`chromium.connect(<endpoint>)`. From a workstation,
`kubectl -n <namespace> port-forward deploy/browser 13000:3000` gives the same server.

- The client must have the major and minor release of the server. The server refuses another one with
  HTTP 428.
- The server serves 4 clients at once. A fifth client waits until its timeout ends.
- One OOM kill ends each open session.

## Security

- The browser runs with `--no-sandbox`. The pod controls and the NetworkPolicies contain it.
- The server has no login. The ingress rule alone controls who gets a browser. A node process and
  a user with port-forward rights can also connect. Do not add a path as a control: the server
  gives its path to each caller at `GET /json`.
- A web page in the browser cannot connect to the server on loopback, because the Local Network
  Access check of Chromium blocks it. A client must test this after each update of the release.
- A web page can send the browser to the server on loopback and show its answer. A client must
  refuse the text of a page whose final URL is not a public web page.
- A client chooses the pages. Treat the text of each page as untrusted data.

## Updates

The image tag and the npm lock name one release. Renovate moves them in one pull request, and
`tests/test-browser-base.sh` fails when they differ.
