# Ambiente e Container App. O segredo é referenciado no Key Vault;
# o valor nunca passa pela configuração do app.
resource "azurerm_container_app_environment" "this" {
  name                       = var.environment_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = var.tags
}

resource "azurerm_container_app" "this" {
  name                         = var.app_name
  container_app_environment_id = azurerm_container_app_environment.this.id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"
  tags                         = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [var.identity_id]
  }

  secret {
    name                = "demo-greeting"
    identity            = var.identity_id
    key_vault_secret_id = var.secret_versionless_id
  }

  ingress {
    external_enabled           = true
    target_port                = var.target_port
    allow_insecure_connections = false

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  template {
    min_replicas = 0
    max_replicas = 2

    container {
      name   = "app"
      image  = var.image
      cpu    = 0.25
      memory = "0.5Gi"

      env {
        name        = "GREETING"
        secret_name = "demo-greeting"
      }

      liveness_probe {
        transport = "HTTP"
        port      = var.target_port
        path      = "/"
      }
    }
  }
}
