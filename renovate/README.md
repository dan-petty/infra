# Renovate presets (moved)

The shared Renovate presets (`base.json` and `k8s.json`) moved to
[dan-petty/github-workflows](https://github.com/dan-petty/github-workflows/tree/main/renovate)
so `dan-petty/infra` stays a stateless IaC template repository with no circular dependency on
`dan-petty/github-workflows` (#477).

`renovate/base.json` and `renovate/k8s.json` remain here as forwarding shims while remaining
consumer repositories switch their `extends` entries to:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": [
    "github>dan-petty/github-workflows//renovate/base",
    "github>dan-petty/github-workflows//renovate/k8s"
  ]
}
```
