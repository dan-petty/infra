variable "account_id" {
  description = "Cloudflare Account ID that owns the public tunnel, Access applications, and Service Tokens."
  type        = string

  validation {
    condition     = length(trimspace(var.account_id)) > 0
    error_message = "account_id must not be empty."
  }
}

variable "zone_id" {
  description = "Cloudflare Zone ID for DNS records, WAF custom rules, and edge rate limiting."
  type        = string

  validation {
    condition     = length(trimspace(var.zone_id)) > 0
    error_message = "zone_id must not be empty."
  }
}

variable "tunnel_name" {
  description = "Name of the dedicated public Cloudflare Tunnel."
  type        = string
  default     = "public-ingress"

  validation {
    condition     = length(trimspace(var.tunnel_name)) > 0
    error_message = "tunnel_name must not be empty."
  }
}

variable "origin_service" {
  description = "Default origin service URL inside the isolated ingress-public namespace."
  type        = string
  default     = "https://traefik-public.ingress-public.svc.cluster.local:8443"

  validation {
    condition     = can(regex("^https?://", var.origin_service))
    error_message = "origin_service must start with http:// or https://."
  }
}

variable "origin_ca_pool" {
  description = "Optional path to the internal CA certificate bundle mounted in cloudflared-public for origin TLS verification."
  type        = string
  default     = null
}

variable "origin_server_name" {
  description = "Optional TLS SNI hostname expected on the traefik-public origin certificate."
  type        = string
  default     = null
}

variable "routes" {
  description = "Explicit public ingress routes pinned by exact hostname and path, plus their Cloudflare Access exposure tier. Set manage_dns to false for a host whose DNS record this module must not write."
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

  validation {
    condition     = length(var.routes) > 0
    error_message = "routes must declare at least one explicit public route."
  }

  validation {
    condition = alltrue([
      for _, route in var.routes :
      length(trimspace(route.hostname)) > 0 && !strcontains(route.hostname, "*")
    ])
    error_message = "Every route hostname must be non-empty and must not use a wildcard (*)."
  }

  validation {
    condition = alltrue([
      for hostname in distinct([for _, route in var.routes : route.hostname]) :
      length(distinct([for _, route in var.routes : route.manage_dns if route.hostname == hostname])) == 1
    ])
    error_message = "All routes of one hostname must have the same value of manage_dns."
  }

  validation {
    condition = alltrue([
      for _, route in var.routes :
      contains(["webhook_bypass", "service_token", "access_allow", "public_waf"], route.tier)
    ])
    error_message = "route.tier must be one of webhook_bypass, service_token, access_allow, or public_waf."
  }

  validation {
    condition = alltrue([
      for _, route in var.routes :
      route.tier != "webhook_bypass" || (
        route.path != null && length(trimspace(route.path)) > 0 &&
        route.access_path != null && startswith(route.access_path, "/")
      )
    ])
    error_message = "A webhook_bypass route must set both a non-empty tunnel path regex and an exact access_path starting with '/'."
  }

  validation {
    condition = alltrue([
      for _, route in var.routes :
      route.tier != "service_token" || length(route.service_token_names) > 0
    ])
    error_message = "A service_token route must name at least one Service Token in service_token_names."
  }

  validation {
    condition = alltrue([
      for _, route in var.routes :
      route.tier != "access_allow" || length(route.allowed_emails) > 0
    ])
    error_message = "An access_allow route must list at least one email address in allowed_emails."
  }
}

variable "service_tokens" {
  description = "Cloudflare Access Service Tokens created for Tier B machine-to-machine endpoints such as remote OTLP telemetry."
  type = map(object({
    name     = string
    duration = optional(string, "8760h")
  }))
  default = {}

  validation {
    condition = alltrue([
      for _, route in var.routes :
      alltrue([for token_key in route.service_token_names : contains(keys(var.service_tokens), token_key)])
    ])
    error_message = "Every token key listed in routes[*].service_token_names must exist in var.service_tokens."
  }
}

variable "waf_custom_rules" {
  description = "Cloudflare WAF custom rules (phase http_request_firewall_custom) evaluated before traffic enters the public tunnel."
  type = list(object({
    description = string
    expression  = string
    action      = optional(string, "block")
    enabled     = optional(bool, true)
  }))
  default = []

  validation {
    condition = alltrue([
      for rule in var.waf_custom_rules :
      contains(["block", "managed_challenge", "js_challenge", "log", "skip"], rule.action)
    ])
    error_message = "Each WAF custom rule action must be block, managed_challenge, js_challenge, log, or skip."
  }
}

variable "rate_limit_rules" {
  description = "Cloudflare edge rate-limiting rules (phase http_ratelimit) applied per client IP or ASN."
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

  validation {
    condition = alltrue([
      for rule in var.rate_limit_rules :
      rule.requests_per_period > 0 && rule.period > 0 && rule.mitigation_timeout > 0
    ])
    error_message = "requests_per_period, period, and mitigation_timeout must be positive integers."
  }
}
