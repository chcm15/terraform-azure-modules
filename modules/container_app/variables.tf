variable "environment_name" {
  description = "Nome do ambiente de Container Apps."
  type        = string
}

variable "app_name" {
  description = "Nome do Container App (minúsculas, números e hífen)."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,30}[a-z0-9]$", var.app_name))
    error_message = "Nome de Container App: 2 a 32 caracteres, minúsculas, números e hífen."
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

variable "log_analytics_workspace_id" {
  description = "Workspace que recebe os logs do ambiente."
  type        = string
}

variable "identity_id" {
  description = "ID de recurso da identidade gerenciada do app."
  type        = string
}

variable "secret_versionless_id" {
  description = "ID do segredo no Key Vault, sem versão."
  type        = string
}

variable "image" {
  description = "Imagem do container. Fora do estudo, use digest."
  type        = string
}

variable "target_port" {
  description = "Porta em que o container escuta."
  type        = number
  default     = 80
}

variable "tags" {
  description = "Tags aplicadas."
  type        = map(string)
  default     = {}
}
