# Proposal: #653

## Why

Under the runtime `runsc`, a container gets no file event (inotify) of another container of its pod
(#653). The `wait` container of Argo Workflows 4.1 waits for such an event, so each Argo step of the
RuntimeClass `gvisor` stays open until its deadline and fails.

## What Changes

- The containerd template of the role `gvisor` gives the pod annotations `dev.gvisor.spec.mount.*` to
  `runsc`. A pod uses them to keep a volume as one shared mount in the sandbox.
- The role restarts the node service, and accepts the runtime, by one rule. The rule now also compares
  the pod annotations that containerd lists.

## Capabilities

Creates `ansible-gvisor-role`.

## Impact

The next run of the role changes the template, so it restarts the node service one time on each node.
A pod without the annotations runs as before. The change fits one pull request.

## Feasibility

A local containerd v2.3.8-k3s1 with runsc 20261109.0 ran one pod with two containers and one
`emptyDir` path. One container watched the folder and the other container wrote a file.

| Template | Pod annotations | Event of the other container |
| --- | --- | --- |
| before | set | no |
| this change | not set | no |
| this change | set | yes |

The probe had no cgroups, no kubelet and no Argo step, so the live check below stays necessary.
containerd compares each annotation key with `path.Match` (`GetPassthroughAnnotations`), and
`crictl info` shows the list as `PodAnnotations`, or `null` when the key is not set.

## Existing Tool Considered

containerd (`pod_annotations`) and gVisor (the mount annotations) cover the need. No tool is built. The
change deletes the second copy of the rule that reads the runtime entry of `runsc`.
