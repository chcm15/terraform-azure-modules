data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

# Nome global do vault: prefixo, ambiente e sufixo estável do resource group.
locals {
  base_name  = "${var.name_prefix}-${var.environment}"
  location   = data.azurerm_resource_group.this.location
  vault_name = substr("kv${var.name_prefix}${var.environment}${substr(sha1(data.azurerm_resource_group.this.id), 0, 8)}", 0, 24)

  tags = merge(var.tags, {
    ambiente      = var.environment
    gerenciadoPor = "terraform"
  })
}

# Valor descartável de demonstração. Fica no state, por isso o backend é privado.
resource "random_password" "demo_secret" {
  length  = 32
  special = false
}

module "identity" {
  source = "../../modules/identity"

  name                = "id-${local.base_name}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.this.name
  tags                = local.tags
}

module "logs" {
  source = "../../modules/log_analytics"

  name                = "log-${local.base_name}"
  location            = local.location
  resource_group_name = data.azurerm_resource_group.this.name
  tags                = local.tags
}

module "key_vault" {
  source = "../../modules/key_vault"

  name                = local.vault_name
  location            = local.location
  resource_group_name = data.azurerm_resource_group.this.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  reader_principal_id = module.identity.principal_id
  writer_principal_id = data.azurerm_client_config.current.object_id
  secret_name         = "demo-greeting"
  secret_value        = random_password.demo_secret.result
  tags                = local.tags
}

module "container_app" {
  source = "../../modules/container_app"

  environment_name           = "cae-${local.base_name}"
  app_name                   = "ca-${local.base_name}"
  location                   = local.location
  resource_group_name        = data.azurerm_resource_group.this.name
  log_analytics_workspace_id = module.logs.id
  identity_id                = module.identity.id
  secret_versionless_id      = module.key_vault.secret_versionless_id
  image                      = var.container_image
  target_port                = var.target_port
  tags                       = local.tags

  # Espera o módulo do vault inteiro, inclusive a atribuição de leitura.
  depends_on = [module.key_vault]
}
