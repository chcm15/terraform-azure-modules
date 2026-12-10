variable "name" {
  description = "Nome global do vault (3 a 24 caracteres)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "Nome de Key Vault: 3 a 24 caracteres, letras, números e hífen."
  }
}

variable "location" {
  description = "Região."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group de destino."
  type        = string
}

variable "tenant_id" {
  description = "Tenant do Entra ID que autentica o vault."
  type        = string
}

variable "reader_principal_id" {
  description = "Principal que só lê segredos (a identidade do app)."
  type        = string
}

variable "writer_principal_id" {
  description = "Principal que grava o segredo (quem roda o Terraform)."
  type        = string
}

variable "secret_name" {
  description = "Nome do segredo de demonstração."
  type        = string
}

variable "secret_value" {
  description = "Valor do segredo. Vai para o state: proteja o backend."
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags aplicadas."
  type        = map(string)
  default     = {}
}
