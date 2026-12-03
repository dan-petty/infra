variable "repositories_file" {
  description = "The file of the entries, relative to this folder. A test gives a fixture."
  type        = string
  default     = "repositories.yaml"
}

variable "import_existing" {
  description = "Whether the import blocks run. Keep the default true. The offline test sets false: OpenTofu 1.13.11 crashes on an import block under mock_provider (\"Importing is not supported in testing context\")."
  type        = bool
  default     = true
}
