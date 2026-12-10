output "id" {
  description = "ID de recurso da identidade."
  value       = azurerm_user_assigned_identity.this.id
}

output "principal_id" {
  description = "Object id do service principal da identidade."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "client_id" {
  description = "Client id da identidade."
  value       = azurerm_user_assigned_identity.this.client_id
}
