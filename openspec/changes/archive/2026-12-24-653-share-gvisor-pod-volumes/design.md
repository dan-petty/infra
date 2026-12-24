# Design

## Decisions

- **Pass `dev.gvisor.spec.mount.*` only.** The gVisor documents use `dev.gvisor.*`. That pattern also
  passes `dev.gvisor.flag.*`, which names flags of `runsc`, and no workload needs it.
- **One rule for the runtime entry, in `vars/main.yml`.** The restart decision and the last check had two
  copies of the comparison. With a copy that does not know the annotations, a run that stopped between the
  template and the restart would pass on its second run and leave the old config live.
- **The pod sets the annotations, not the role.** The annotation names the volume of the pod, so only the
  owner of the pod knows it.

## Rejected alternatives

- **An annotation on the RuntimeClass or a default of `runsc`:** gVisor has no flag that shares each
  `emptyDir`. The annotation of the pod is its only input.
- **A change of Argo Workflows that polls the file as well as watches it:** it repairs one program, and
  the fault stays for each other program that uses inotify between containers. It is the way to go if the
  live check fails.
- **Fewer inotify instances, so that Argo polls:** Argo polls only when inotify has no free instance.
  `runsc` has its own inotify and no such limit, so a lower limit of the node has no effect in the sandbox.
