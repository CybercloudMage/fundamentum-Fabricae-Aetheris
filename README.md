# 🔮 fundamentum-Fabricae-Aetheris

*Lay the first stone of the Aether Forge.*

This CybercloudMage invocation uses Terraform to provision a Microsoft Foundry account and its first project on Azure. It raises the network, monitoring, and supporting services in the same deployment. GitHub Actions runs the deployment using OpenID Connect (OIDC).

## ⚒️ What the forge provisions

| Area | Resources |
| --- | --- |
| Foundry | An `AIServices` account with project management enabled and an initial project. Both use system-assigned managed identities. |
| Networking | An Azure virtual network with inbound and outbound subnets. Foundry denies access by default and allows the inbound subnet and one supplied public IPv4 address. The subnet enables the `Microsoft.CognitiveServices` service endpoint. |
| Supporting services | An Azure AI Search service intended for Foundry IQ, with the supplied IPv4 address configured as an allowed IP, plus an Azure Cosmos DB account and an Azure Storage account. |
| Key management | An RBAC-enabled Azure Key Vault and an RSA key provisioned alongside Foundry. |
| Monitoring | A Log Analytics workspace, workspace-based Application Insights, and Key Vault audit logs routed to Log Analytics. |

The Terraform configuration covers infrastructure provisioning through creation of the first Foundry project. Model deployments, agents, and Foundry project connections are outside its current scope.

## 📜 Invoke the dev deployment

The [dev workflow](.github/workflows/deploy-dev.yml) runs on demand from the GitHub **Actions** tab. It calls the [reusable deployment workflow](.github/workflows/workflow-deploy.yml), which signs in to Azure, initializes the remote backend, validates the configuration, saves a Terraform plan, and applies that plan. The repository currently provides a manual entry point for `dev`.

### Configure GitHub and Azure

1. Configure an Azure app registration with a federated credential for this repository’s `dev` GitHub environment. Grant its service principal the deployment permissions below.
2. Make these secrets available to the deployment job.

   | Purpose | GitHub secrets |
   | --- | --- |
   | Deployment subscription and identity | `ARM_SUBSCRIPTION_ID`, `ARM_TENANT_ID`, `ARM_CLIENT_ID` |
   | Existing Azure Storage backend | `TF_BACKEND_SUBSCRIPTION_ID`, `TF_BACKEND_RESOURCE_GROUP_NAME`, `TF_BACKEND_STORAGE_ACCOUNT_NAME` |

3. Prepare the backend storage account and blob container before running the workflow. The workflow uses the same federated identity for deployment and backend access, and the backend subscription is configured independently. The container name is the lowercase GitHub repository owner (`cybercloudmage` for this repository). State is stored at `<repository>/<root_resource_group_name>-<environment>.tfstate`. Reuse the same root name when updating a stack so Terraform opens the same state.

### Run the workflow

In **Actions → Deploy Infrastructure to Dev Environment → Run workflow**, provide these inputs.

| Input | Value |
| --- | --- |
| `root_resource_group_name` | Base name used across the stack. Terraform adds `rg-` to the resource group name. Use a base name that gives the Foundry subdomain, Cosmos DB account, and Search service globally unique names. |
| `arm_location` | Azure region code from the allowlist in [`variables.tf`](variables.tf). |
| `foundry_public_ip` | Public IPv4 address to allow in the Foundry and Azure AI Search network rules. |

### Deployment permissions and Key Vault readiness

The deployment service principal needs permission to create the configured Azure resources, read and write Terraform state in the backend container, and assign **Key Vault Crypto Officer** to itself at the scope of the new vault. The permission to create role assignments must be inherited by newly created vaults, for example from the deployment subscription. Any conditions on that grant must allow both the role and the service principal as assignee. See [Microsoft’s Key Vault RBAC guide](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-guide).

Terraform uses the authenticated principal’s object ID from `azurerm_client_config.current` for the vault-scoped assignment. The vault uses Azure RBAC and explicitly clears legacy access policies. Before creating the RSA key, Terraform runs the [readiness script](scripts/wait-for-key-vault-rbac.sh), which polls Key Vault key metadata for up to 10 minutes while the assignment propagates. The script requires Bash and Azure CLI authenticated as the same service principal used by Terraform. The deployment workflow provides that login. Other errors fail immediately. If readiness times out, the next apply retries the check.

## 🧪 Validate the configuration

Use Terraform `>= 1.17.0, < 1.18.0` and Python 3. Run these commands from the repository root without Azure credentials.

```sh
terraform fmt -check -diff -recursive
terraform init -backend=false -input=false
terraform validate -no-color
terraform test -no-color
python3 -m unittest discover -s tests -p 'test_*.py' -v
```

The [validation workflow](.github/workflows/validate-terraform.yml) runs these checks on relevant pull requests and pushes to `main`. The [Terraform tests](tests/deployment.tftest.hcl) create only local random IDs and use a mocked Azure provider to check generated names and the vault-scoped role assignment. The [Python tests](tests/test_key_vault_rbac.py) exercise RBAC polling, including retries, timeout, and immediate failure for other errors. Verifying the service principal’s inherited Azure grant and any conditions on it requires a live deployment.

## 📄 License

[Apache License 2.0](LICENSE).
