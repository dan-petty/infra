# public-service

Reusable DMZ namespace component for future publicly reachable services (devops-cli ADR 0064):

- `ResourceQuota` capping pods, CPU, memory, and blocking `NodePort`/`LoadBalancer` Services.
- `LimitRange` setting safe default and maximum container requests/limits.
- Single-type kube-router NetworkPolicies allowing ingress only from the Gateway `public` in `ingress-public` (TCP 8080) and `monitoring` (TCP 9090), and egress only to CoreDNS.

Pair with `pod-security.kubernetes.io/enforce: restricted`, label `public-ingress-target: "true"` on the workload pods, and `k8s/components/gvisor-runtimeclass` when processing untrusted user input.
