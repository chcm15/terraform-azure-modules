# Identidade gerenciada atribuída pelo usuário. Existe antes do app,
# então a permissão no Key Vault é criada antes da primeira revisão.
resource "azurerm_user_assigned_identity" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}
