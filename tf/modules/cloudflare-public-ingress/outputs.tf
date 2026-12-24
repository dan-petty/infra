output "tunnel_id" {
  description = "ID of the dedicated public Cloudflare Tunnel."
  value       = cloudflare_zero_trust_tunnel_cloudflared.this.id
}

output "tunnel_cname" {
  description = "Cloudflare Tunnel CNAME target (<tunnel_id>.cfargotunnel.com). A host with manage_dns = false needs a proxied CNAME to it."
  value       = "${cloudflare_zero_trust_tunnel_cloudflared.this.id}.cfargotunnel.com"
}

output "dns_record_ids" {
  description = "Map of public hostnames to created proxied CNAME record IDs. A host with manage_dns = false has no entry."
  value       = { for host, rec in cloudflare_dns_record.this : host => rec.id }
}

output "access_application_auds" {
  description = "Map of Access-protected route keys to Application Audience (AUD) tags for origin JWT verification."
  value       = { for key, app in cloudflare_zero_trust_access_application.this : key => app.aud }
}

output "service_token_client_ids" {
  description = "Map of Service Token keys to Cloudflare Access Client IDs."
  value       = { for key, tok in cloudflare_zero_trust_access_service_token.this : key => tok.client_id }
}

output "service_token_client_secrets" {
  description = "Map of Service Token keys to sensitive Cloudflare Access Client Secrets."
  value       = { for key, tok in cloudflare_zero_trust_access_service_token.this : key => tok.client_secret }
  sensitive   = true
}
