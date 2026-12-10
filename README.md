# terraform-azure-modules

Container App, Key Vault e identidade gerenciada em módulos Terraform pequenos, com `fmt`, `validate`, `terraform test` e `tflint` no CI, tudo sem assinatura Azure.

Projeto de estudo pessoal, com dados sintéticos.

## Problema

Infraestrutura em Terraform costuma ser validada só no `plan`, contra uma assinatura real, com credencial guardada no CI. Isso deixa o pull request sem feedback rápido e espalha segredos. Aqui cada módulo tem testes que rodam com provider simulado (`mock_provider`), o lint conhece as regras do azurerm, e o `plan` real usa OIDC, disparado à mão.

## Arquitetura

```mermaid
flowchart TB
    subgraph env["envs/dev (composição)"]
        rg["data: resource group existente"]
        rnd["random_password (segredo de demonstração)"]
    end
    subgraph mods["modules/"]
        id["identity"]
        logs["log_analytics"]
        kv["key_vault: vault RBAC, segredo, papéis"]
        ca["container_app: ambiente e app"]
    end
    env --> id
    env --> logs
    env --> kv
    env --> ca
    id -->|"principal_id"| kv
    id -->|"id"| ca
    logs -->|"workspace id"| ca
    kv -->|"secret_versionless_id"| ca
    rnd -->|"valor sensível"| kv
```

- Cada módulo em [modules](modules) tem `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf` e, quando há regra a proteger, `tests/`.
- [envs/dev](envs/dev) compõe os módulos com [terraform.tfvars](envs/dev/terraform.tfvars) fictício. O backend `azurerm` usa OIDC e Entra ID, sem chave do storage.
- Mesmos recursos do repositório irmão em Bicep, para comparar as duas ferramentas.

## Como rodar

Requisitos: Terraform 1.9 ou mais novo, tflint e Python 3.12. Nenhum login é necessário.

```bash
terraform fmt -check -recursive
for dir in modules/* envs/dev; do
  terraform -chdir="$dir" init -backend=false
  terraform -chdir="$dir" validate
  [ -d "$dir/tests" ] && terraform -chdir="$dir" test
done
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
python scripts/check_no_real_ids.py
```

Plan real numa assinatura de estudo: copie `envs/dev/backend.hcl.example` para `backend.hcl`, preencha, faça `az login` e rode `terraform init -backend-config=backend.hcl` e `terraform plan` em `envs/dev`. Pelo GitHub, o workflow `plan` usa as variáveis do ambiente `dev`.

## Decisões

- **Módulos pequenos, um por responsabilidade.** Identidade, logs, vault e app mudam por motivos diferentes e são testados separados. A composição fica no ambiente, não dentro de um módulo gigante.
- **`terraform test` com `mock_provider`.** Os testes rodam `plan` sem credencial e conferem decisões do projeto: vault com RBAC e purge protection, app só com identidade atribuída pelo usuário, segredo só por referência ao Key Vault, ingress sem HTTP puro e papéis mínimos. Também conferem que entradas inválidas são recusadas pela validação.
- **Validação nas variáveis.** Nome de vault, de app, prefixo e ambiente falham no `plan`, com mensagem em português, antes de chegar à API do Azure.
- **Quem roda o Terraform recebe `Key Vault Secrets Officer`.** Com RBAC no vault, criar o vault não dá direito de gravar segredos. A atribuição explícita, com `depends_on`, evita a falha clássica do primeiro apply.
- **`depends_on` no módulo do app.** O app espera o módulo do vault inteiro, inclusive a atribuição de leitura da identidade.
- **tflint com o preset completo e o ruleset azurerm.** Pega variável sem tipo ou descrição, provider sem versão e valores inválidos para o Azure que o `validate` não vê.
- **OIDC no backend e no provider.** Nem o state nem o plan dependem de chave de storage ou segredo de cliente.

## Testes e validações

O CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)) roda sem credencial Azure:

- `terraform fmt -check -recursive`, inclusive nos arquivos de teste.
- `init -backend=false` e `validate` em cada módulo e no ambiente.
- `terraform test`: 3 execuções no `key_vault`, 4 no `container_app` e 3 na composição `dev`.
- `tflint --recursive` com o ruleset azurerm.
- Varredura de GUIDs e IPs: só o GUID zero e faixas de documentação passam.
- `gitleaks` em todo o histórico.

## Limitações e próximos passos

- O segredo de demonstração vem de `random_password` e fica no state. Num sistema real o valor seria gravado fora do Terraform, ou com recursos efêmeros, e o state ficaria só com a referência.
- Key Vault com rede pública. Próximo passo: VNet no ambiente de Container Apps e private endpoint no vault.
- Os testes usam provider simulado: conferem configuração e ligação entre módulos, não o comportamento da API do Azure. O `plan` e o `apply` reais não foram executados neste repositório.
- Só o ambiente `dev`. Para mais ambientes, um diretório por ambiente com o mesmo conjunto de módulos e backend separado.

## Licença

[MIT](LICENSE)
