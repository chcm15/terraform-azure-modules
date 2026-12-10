variable "name" {
  description = "Nome do workspace."
  type        = string
}

variable "location" {
  description = "Região."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group de destino."
  type        = string
}

variable "retention_in_days" {
  description = "Dias de retenção (30 a 730)."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "A retenção precisa ficar entre 30 e 730 dias."
  }
}

variable "tags" {
  description = "Tags aplicadas."
  type        = map(string)
  default     = {}
}
