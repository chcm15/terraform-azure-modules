variable "resource_group_name" {
  description = "Resource group já existente onde tudo é criado."
  type        = string
}

variable "name_prefix" {
  description = "Prefixo curto dos nomes (3 a 10 minúsculas ou números)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,10}$", var.name_prefix))
    error_message = "Use de 3 a 10 letras minúsculas ou números."
  }
}

variable "environment" {
  description = "Ambiente lógico."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "hml", "prd"], var.environment)
    error_message = "Ambiente deve ser dev, hml ou prd."
  }
}

variable "container_image" {
  description = "Imagem do container."
  type        = string
}

variable "target_port" {
  description = "Porta em que o container escuta."
  type        = number
  default     = 80
}

variable "tags" {
  description = "Tags extras."
  type        = map(string)
  default     = {}
}
