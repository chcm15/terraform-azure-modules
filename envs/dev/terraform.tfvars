# Valores fictícios para estudo. Nenhum ID real.
resource_group_name = "rg-estudo-dev"
name_prefix         = "estudo"
environment         = "dev"
container_image     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
target_port         = 80

tags = {
  projeto    = "terraform-azure-modules"
  finalidade = "estudo"
}
