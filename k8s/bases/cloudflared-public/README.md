# cloudflared-public

Dedicated public Cloudflare Tunnel connector base (devops-cli ADR 0064).

Unlike `k8s/bases/cloudflared`, this base denies TCP 6443 egress, excludes all RFC 1918, CGNAT, and link-local/metadata ranges from public egress, schedules off control-plane nodes, and allows no in-cluster egress except CoreDNS. The base `agentgateway-public` adds the egress to the pods of the Gateway `public`.

## Consumers

- `dan-petty/homelab` (`ingress-public`, `dan-petty/homelab#1225`) at a release tag.
