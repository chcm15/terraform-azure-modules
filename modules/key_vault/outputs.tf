output "id" {
  description = "ID de recurso do vault."
  value       = azurerm_key_vault.this.id
}

output "name" {
  description = "Nome do vault."
  value       = azurerm_key_vault.this.name
}

output "secret_versionless_id" {
  description = "ID do segredo sem versão: o app sempre lê a versão atual."
  value       = azurerm_key_vault_secret.this.versionless_id
}
