# Plano com provider simulado: nada é criado e nenhuma credencial é usada.
mock_provider "azurerm" {}

variables {
  environment_name           = "cae-estudo-dev"
  app_name                   = "ca-estudo-dev"
  location                   = "brazilsouth"
  resource_group_name        = "rg-estudo-dev"
  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-estudo-dev/providers/Microsoft.OperationalInsights/workspaces/log-estudo-dev"
  identity_id                = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-estudo-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-estudo-dev"
  secret_versionless_id      = "https://kvestudodev01.vault.azure.net/secrets/demo-greeting"
  image                      = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

run "so_identidade_atribuida_pelo_usuario" {
  command = plan

  assert {
    condition     = azurerm_container_app.this.identity[0].type == "UserAssigned"
    error_message = "O app deve usar só identidade atribuída pelo usuário."
  }
}

run "segredos_vem_do_key_vault" {
  command = plan

  assert {
    condition     = alltrue([for s in azurerm_container_app.this.secret : s.key_vault_secret_id != null && s.identity == var.identity_id])
    error_message = "Todo segredo do app deve ser referência ao Key Vault lida pela identidade."
  }
}

run "ingress_sem_http_puro" {
  command = plan

  assert {
    condition     = azurerm_container_app.this.ingress[0].allow_insecure_connections == false
    error_message = "O ingress não pode aceitar HTTP sem TLS."
  }
}

run "nome_invalido_e_recusado" {
  command = plan

  variables {
    app_name = "Nome_Invalido"
  }

  expect_failures = [var.app_name]
}
