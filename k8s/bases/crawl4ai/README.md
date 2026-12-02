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

## Trivy scans

The image holds an old SBOM file, `/tmp/project/sbom/sbom.cdx.json`, that names `crawl4ai` 0.7.8. The image runs 0.9.6. Trivy reads the file and reports findings for the old version, and these false findings hide the true findings.

Deployment `crawl4ai` sets the annotation `trivy-operator.aquasecurity.github.io/skip-files` to `tmp/project/sbom/sbom.cdx.json`. [Trivy Operator](https://github.com/aquasecurity/trivy-operator) passes the value to the Trivy flag `--skip-files`, and Trivy removes the leading slash of a skip path. The annotation skips this one file only. Upstream Crawl4AI can remove the cause: do not copy `sbom/` into the image, or make the file again at each build.

After the sync and the next scan, read the report to check the skip:

```sh
kubectl -n <namespace> get vulnerabilityreports.aquasecurity.github.io -o yaml
```

The report of Deployment `crawl4ai` lists no finding for `crawl4ai` 0.7.8. It still lists the findings of the installed `PyJWT` 2.10.1.
