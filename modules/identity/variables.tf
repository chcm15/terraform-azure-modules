variable "name" {
  description = "Nome da identidade."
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

variable "tags" {
  description = "Tags aplicadas."
  type        = map(string)
  default     = {}
}
