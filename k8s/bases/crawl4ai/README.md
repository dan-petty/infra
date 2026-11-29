# crawl4ai

The base `crawl4ai` deploys [Crawl4AI](https://github.com/unclecode/crawl4ai) (Apache-2.0) to render web pages in Chromium and extract text (`POST /md`), with SSRF-hardened single-type NetworkPolicies and bearer-token authentication.

## Tool comparison

Upstream ships no Helm chart and no Kubernetes manifest, only a Dockerfile and a compose file. This Kustomize base follows the compose file: a read-only root file system, seven `emptyDir` mounts including 1 Gi of `/dev/shm`, user 999, and `CRAWL4AI_API_TOKEN`.

## Consumers

- `dan-petty/homelab` (namespace `research`).

## Use the base

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: research
resources:
  - https://github.com/dan-petty/infra//k8s/bases/crawl4ai?ref=vX.Y.Z
```

## Inputs

| Input | Needed | Content |
| --- | --- | --- |
| Namespace | Yes | Set `namespace:` in the consumer overlay. |
| Secret `crawl4ai`, key `CRAWL4AI_API_TOKEN` | Yes | Bearer token. Without it, Crawl4AI binds loopback only. |
| Client ingress policies | For cross-namespace callers | `crawl4ai-perimeter-ingress` admits same-namespace pods with `crawl4ai-client: "true"` on TCP 11235. Add an Ingress NetworkPolicy for external client namespaces. |
| Node affinity / resources / image | Optional | Defaults exclude control-plane nodes and allocate 1 Gi request / 4 Gi limit memory (2 CPU limit, 2 Gi ephemeral storage). Patch Deployment `crawl4ai` or override `images:` in the consumer overlay. |
