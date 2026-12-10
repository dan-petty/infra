output "tunnel_id" {
  description = "Dedicated public Cloudflare Tunnel ID."
  value       = module.cloudflare_public_ingress.tunnel_id
}

output "access_application_auds" {
  description = "Application Audience (AUD) tags for origin JWT verification."
  value       = module.cloudflare_public_ingress.access_application_auds
}

output "service_token_client_ids" {
  description = "Cloudflare Access Service Token Client IDs."
  value       = module.cloudflare_public_ingress.service_token_client_ids
}
