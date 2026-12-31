# The module owns resources of the github provider, so it declares the provider with a lower bound
# only. The root module of the consumer pins the exact version (tf/examples/github).
terraform {
  required_version = ">= 1.13.11"

  required_providers {
    github = {
      source  = "integrations/github"
      version = ">= 6.13.0"
    }
  }
}
