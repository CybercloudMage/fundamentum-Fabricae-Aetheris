# fundamentum-Fabricae-Aetheris

A foundational Azure implementation for deploying and managing Microsoft Foundry infrastructure and services.

## Deployment permissions

The Azure service principal used by GitHub Actions needs permission to create the
configured resources, access the Terraform state backend, and assign the
**Key Vault Crypto Officer** role at the vault scope. Its existing role-assignment
grant must be inherited by newly created vaults, for example from the deployment
subscription. Any conditions on that grant must allow this role and the service
principal itself as the assignee.

Terraform uses the authenticated principal's object ID from
`azurerm_client_config.current` to create the vault-scoped role assignment. The
vault uses Azure RBAC, so legacy access policies are explicitly cleared.
[Microsoft's Key Vault RBAC guide](https://learn.microsoft.com/en-us/azure/key-vault/general/rbac-guide)
describes the Crypto Officer role and role-assignment prerequisites.

The encryption key depends on a read-only readiness check that polls Key Vault
key metadata until the assignment takes effect, for up to 10 minutes. Bash and
Azure CLI must be available and the CLI must be logged in as the same service
principal used by the Terraform provider. The existing GitHub Actions deployment
already provides that login. Non-RBAC errors fail immediately; a timed-out check
fails the apply and is retried on the next apply. No keys are created by the
readiness check.

## Validation

Run these commands without Azure credentials:

```sh
terraform fmt -check -recursive
terraform init -backend=false -input=false
terraform validate
terraform test
python3 -m unittest discover -s tests -p 'test_*.py' -v
```

The Terraform tests apply only local random IDs to verify valid Azure resource
names, then plan with a mocked Azure provider to check the deployment role
assignment. They do not deploy Azure resources. The Python tests exercise RBAC
propagation retries, timeout, and immediate failure for other errors.

A live deployment is still needed to verify the service principal's existing
Azure role-assignment grant and any conditions on it.
