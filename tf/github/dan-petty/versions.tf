# The root of the public repositories of the owner account (ADR 0041 of dan-petty/devops-cli). It
# pins OpenTofu and the provider to exact versions, as the root of a consumer does (the module
# declares a lower bound only). The state is in the namespace tofu-state of the cluster. An agent
# plans with `devops tf plan` and applies with `devops tf converge` and a kubeconfig that reaches the
# cluster (README.md of this folder).
# CI runs `tofu init -backend=false`, so a check needs no cluster.
terraform {
  required_version = "1.13.11"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }

  backend "kubernetes" {
    namespace     = "tofu-state"
    secret_suffix = "github-dan-petty"
  }
}
