# Composição inteira com provider simulado: confere a ligação entre módulos
# e as validações de entrada, sem credencial e sem criar nada.
mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "00000000-0000-0000-0000-000000000000"
      object_id       = "00000000-0000-0000-0000-000000000000"
      client_id       = "00000000-0000-0000-0000-000000000000"
      subscription_id = "00000000-0000-0000-0000-000000000000"
    }
  }

  mock_data "azurerm_resource_group" {
    defaults = {
      location = "brazilsouth"
      id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-estudo-dev"
    }
  }
}

run "plano_da_composicao" {
  command = plan

  assert {
    condition     = length(output.key_vault_name) <= 24 && startswith(output.key_vault_name, "kvestudodev")
    error_message = "Nome do vault fora do limite ou do padrão."
  }

  assert {
    condition     = random_password.demo_secret.length == 32 && random_password.demo_secret.special == false
    error_message = "Segredo de demonstração com formato inesperado."
  }
}

run "prefixo_invalido_e_recusado" {
  command = plan

  variables {
    name_prefix = "Prefixo-Grande-Demais"
  }

  expect_failures = [var.name_prefix]
}

run "ambiente_invalido_e_recusado" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [var.environment]
}
