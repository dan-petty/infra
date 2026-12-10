# Example root for tf/modules/cloudflare-public-ingress.
# CI runs tofu init -backend=false, tofu validate, tflint, and trivy config against this folder.
# The cloudflare provider reads CLOUDFLARE_API_TOKEN from the environment of the consumer.
provider "cloudflare" {}

module "cloudflare_public_ingress" {
  source = "../../modules/cloudflare-public-ingress"

  account_id       = var.account_id
  zone_id          = var.zone_id
  tunnel_name      = var.tunnel_name
  origin_service   = var.origin_service
  routes           = var.routes
  service_tokens   = var.service_tokens
  waf_custom_rules = var.waf_custom_rules
  rate_limit_rules = var.rate_limit_rules
}
