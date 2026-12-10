# Plano com provider simulado: nada é criado e nenhuma credencial é usada.
mock_provider "azurerm" {}

variables {
  name                = "kvestudodev01"
  location            = "brazilsouth"
  resource_group_name = "rg-estudo-dev"
  tenant_id           = "00000000-0000-0000-0000-000000000000"
  reader_principal_id = "00000000-0000-0000-0000-000000000000"
  writer_principal_id = "00000000-0000-0000-0000-000000000000"
  secret_name         = "demo-greeting"
  secret_value        = "valor-ficticio-de-teste"
}

run "vault_usa_rbac_e_purge_protection" {
  command = plan

  assert {
    condition     = azurerm_key_vault.this.rbac_authorization_enabled == true
    error_message = "O vault precisa usar RBAC, não access policies."
  }

  assert {
    condition     = azurerm_key_vault.this.purge_protection_enabled == true
    error_message = "Purge protection precisa estar ligada."
  }
}

run "app_so_le_segredos" {
  command = plan

  assert {
    condition     = azurerm_role_assignment.reader.role_definition_name == "Key Vault Secrets User"
    error_message = "A identidade do app deve receber só leitura de segredos."
  }

  assert {
    condition     = azurerm_role_assignment.writer.role_definition_name == "Key Vault Secrets Officer"
    error_message = "Quem grava o segredo precisa de Secrets Officer, nada mais amplo."
  }
}

run "nome_invalido_e_recusado" {
  command = plan

  variables {
    name = "kv_com_sublinhado"
  }

  expect_failures = [var.name]
}
