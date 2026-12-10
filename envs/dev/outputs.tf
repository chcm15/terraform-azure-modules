output "container_app_fqdn" {
  description = "Endereço público do app."
  value       = module.container_app.fqdn
}

output "key_vault_name" {
  description = "Nome do Key Vault."
  value       = module.key_vault.name
}

output "identity_client_id" {
  description = "Client id da identidade do app."
  value       = module.identity.client_id
}
