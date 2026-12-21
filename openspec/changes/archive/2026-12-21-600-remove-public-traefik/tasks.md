# Tasks

## 1. Behavior

- [x] 1.1 Write the failing checks of the removal
  - Verification: `$ bash tests/test-agentgateway-bases.sh`
- [x] 1.2 Remove the public Traefik pieces
  - Verification: `$ bash tests/test-agentgateway-bases.sh`

## 2. Documents

- [x] 2.1 Fix the READMEs and the CI lists
  - Verification: `$ grep -rli traefik k8s/bases/otel-ingest k8s/bases/cloudflared-public k8s/bases/agentgateway-public k8s/components/public-service k8s/components/public-admission-policies`
