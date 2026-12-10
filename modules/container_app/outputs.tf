output "fqdn" {
  description = "Endereço público do app."
  value       = azurerm_container_app.this.ingress[0].fqdn
}
