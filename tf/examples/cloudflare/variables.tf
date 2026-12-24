variable "account_id" {
  description = "Cloudflare Account ID for the example public ingress plane."
  type        = string
}

variable "zone_id" {
  description = "Cloudflare Zone ID for example.com."
  type        = string
}

variable "tunnel_name" {
  description = "Name of the public Cloudflare Tunnel."
  type        = string
  default     = "public-ingress"
}

variable "origin_service" {
  description = "Origin service URL inside ingress-public."
  type        = string
  default     = "https://traefik-public.ingress-public.svc.cluster.local:8443"
}

variable "routes" {
  description = "Public ingress routes for the example."
  type = map(object({
    hostname            = string
    path                = optional(string)
    service             = optional(string)
    tier                = string
    manage_dns          = optional(bool, true)
    access_app_name     = optional(string)
    access_path         = optional(string)
    service_token_names = optional(list(string), [])
    allowed_emails      = optional(list(string), [])
    session_duration    = optional(string, "24h")
  }))
}

variable "service_tokens" {
  description = "Cloudflare Access Service Tokens for remote telemetry."
  type = map(object({
    name     = string
    duration = optional(string, "8760h")
  }))
  default = {}
}

variable "waf_custom_rules" {
  description = "Cloudflare WAF custom rules."
  type = list(object({
    description = string
    expression  = string
    action      = optional(string, "block")
    enabled     = optional(bool, true)
  }))
  default = []
}

variable "rate_limit_rules" {
  description = "Cloudflare edge rate-limiting rules."
  type = list(object({
    description         = string
    expression          = string
    requests_per_period = number
    period              = number
    mitigation_timeout  = number
    characteristics     = optional(list(string), ["cf.colo.id", "ip.src"])
    action              = optional(string, "block")
    enabled             = optional(bool, true)
  }))
  default = []
}
