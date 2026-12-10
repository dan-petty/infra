# The module owns resources of the cloudflare provider, so it declares the provider with a lower
# bound only. The root module of the consumer pins the exact version (tf/examples/cloudflare).
terraform {
  required_version = ">= 1.13.11"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.30.0"
    }
  }
}
