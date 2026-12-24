# Tasks

## 1. Pass the mount annotations

Kind: behavior.

- [x] 1.1 Add the failing cases for the runtime entry of containerd and for the template
  - Verification: `$ tests/test-ansible-collection.sh`
- [x] 1.2 Add `pod_annotations` to the template, and use one rule for the restart and the last check
  - Verification: `$ tests/test-ansible-collection.sh`

## 2. Documents

Kind: documents.

- [x] 2.1 Describe the annotations that a pod with a shared volume needs
  - Verification: `$ grep -n "Share a volume between containers" ansible/roles/gvisor/README.md`

## Workflow follow-up

- Pending an agent after the release: run the role on one agent node of the consumer, then start a pod of
  the class `gvisor` with the annotations and one Argo step of the class. The watcher must get the event
  of the other container, and the step must end with the phase Succeeded in 10 s or less after `main`
  ends. When a check fails, stop before the next node and comment the evidence on #653.
