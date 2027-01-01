# signed-images

A cluster that runs only images with proof of where they were built. Each rule names one image and
the one GitHub Actions workflow that may build it. An image from another workflow does not run, even
when it has valid proof, and the same holds for an image from someone else.

```mermaid
flowchart LR
  workflow["Release workflow<br/>builds the image"] -->|"pushes the image<br/>and its proof"| registry["Registry"]
  pod["A new pod"] --> checker["Checker in the cluster"]
  registry -->|"gives the proof"| checker
  checker -->|"the workflow of the rule"| runs["The pod starts"]
  checker -.->|"another workflow,<br/>or no proof"| refused["Refused"]
```

| Part | What it does |
| --- | --- |
| Proof | GitHub's action [actions/attest](https://github.com/actions/attest) signs which workflow, branch and commit built an image, and pushes that next to the image. No key to keep: the signature comes from the identity of the workflow. |
| Checker | [policy-controller](https://docs.sigstore.dev/policy-controller/overview/) of Sigstore, with the values template [`helm/policy-controller`](../../helm/policy-controller/values.yaml). It asks the registry for the proof before a pod starts, and it replaces a tag with the digest that it checked. |
| Rules | This chart: one `ClusterImagePolicy` for each image. |
| Image volumes | The checker reads the images of containers. Kubernetes can also mount an image as a volume, and the checker does not see that one. A `ValidatingAdmissionPolicy` of this chart refuses those volumes. |

## What the test tries

`tests/test-signed-images.sh` starts a throwaway cluster on your machine, with the checker, these rules
and real images. Each refused image is also tried in a namespace that the checker does not cover,
where the cluster admits it. So each refusal comes from the checker.

| Image | Result |
| --- | --- |
| A release of [devops-cli](https://github.com/dan-petty/devops-cli), by digest and by tag | Runs |
| No proof | Refused |
| Real proof from someone else (the runner image of GitHub) | Refused |
| Real proof from another workflow of the same owner | Refused |
| No rule names it | Refused |
| No proof, next to a real release: in a second, init, sidecar or debug container, an image volume or a later change | Refused |
| Built from a release tag that the rule names, and from another one | Runs, and refused |
| Any image, while the checker is down | Refused |

The test needs Docker, `helm` and `jq`, and it reads from `ghcr.io`. It starts none of the images.

## Use it

1. Push proof with each image. In the workflow that builds the image, add `actions/attest` with
   `push-to-registry: true` ([the guide of GitHub](https://docs.github.com/en/actions/how-tos/secure-your-work/use-artifact-attestations/use-artifact-attestations)).
2. Install the chart `policy-controller` from `oci://ghcr.io/sigstore/helm-charts` with the values template
   [`helm/policy-controller`](../../helm/policy-controller/values.yaml). Set `no-match-policy` to `warn` for
   the start.
3. Install this chart at a release tag, with your images:

   ```yaml
   mode: warn
   images:
     - name: my-app
       image: ghcr.io/example/my-app
       repository: example/my-app
       workflow: release.yml
       ref: refs/tags/v*
   ```

4. Add the label `policy.sigstore.dev/include: "true"` to one namespace, and read the warnings for a
   week or two.
5. When only wrong images give a warning, set `mode: enforce` and `no-match-policy: deny`.

`image` can end with `/*` for each image of one folder. `ref` is one branch, or tags with a `*` at the
end.

## Limits

- No pod starts in the covered namespaces while the checker is down, or while it cannot reach the
  registry. The values template runs two checkers. Pods that already run keep running.
- The proof shows which workflow built the image, not that the code is safe. Someone who can change
  that workflow or its branch can still publish a bad image.
- The proof belongs to the digest of the whole release. The digest of one platform has none, so pin
  the digest that the release page or `docker buildx imagetools inspect` shows.
- A person who can change the labels of a namespace can turn the check off for it. Limit that right.
- The checker may read each Secret of the cluster by its name, because a private registry needs the
  pull secret of the pod. The upstream chart has no switch for this.
- The checker covers new pods and changes. It does not look at pods that run from before.
- An image from a vendor needs a rule of its own, or a namespace without the label.
- The test runs on one k3s node, with images on `ghcr.io`.

## Cost

Measured on a test cluster: each of the two checker pods held about 80 MiB of memory at rest. A pod
waits about a quarter of a second more before it starts, without the time of the network.

## Consumers

- None yet.
