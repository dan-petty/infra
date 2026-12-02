# The inputs of tf/modules/github-repository. github.tfvars.example gives a value to each one.
variable "owner" {
  description = "The user or the organization that owns the repository."
  type        = string
}

variable "settings" {
  description = "The settings of the repository. The module documents each field."
  type = object({
    name        = string
    description = optional(string, "")
    visibility  = optional(string, "private")
    release = optional(object({
      client_id = string
    }))
  })
}
