mock_provider "azurerm" {
  override_during = plan

  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "11111111-1111-1111-1111-111111111111"
      client_id       = "22222222-2222-2222-2222-222222222222"
      object_id       = "33333333-3333-3333-3333-333333333333"
      subscription_id = "44444444-4444-4444-4444-444444444444"
    }
  }

  mock_resource "azurerm_key_vault" {
    defaults = {
      id = "/subscriptions/44444444-4444-4444-4444-444444444444/resourceGroups/rg-testdeploy0/providers/Microsoft.KeyVault/vaults/kvtestdeploy0"
    }
  }

  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id = "/subscriptions/44444444-4444-4444-4444-444444444444/resourceGroups/rg-testdeploy0/providers/Microsoft.OperationalInsights/workspaces/law-testdeploy0"
    }
  }

  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/44444444-4444-4444-4444-444444444444/resourceGroups/rg-testdeploy0/providers/Microsoft.Network/virtualNetworks/vnet-testdeploy0/subnets/inbound-testdeploy0"
    }
  }

  mock_resource "azurerm_cognitive_account" {
    defaults = {
      id = "/subscriptions/44444444-4444-4444-4444-444444444444/resourceGroups/rg-testdeploy0/providers/Microsoft.CognitiveServices/accounts/fs-testdeploy0"
    }
  }
}

variables {
  ARM_TENANT_ID            = "11111111-1111-1111-1111-111111111111"
  ARM_CLIENT_ID            = "22222222-2222-2222-2222-222222222222"
  ARM_SUBSCRIPTION_ID      = "44444444-4444-4444-4444-444444444444"
  ENVIRONMENT              = "dev"
  ROOT_RESOURCE_GROUP_NAME = "testdeploy0"
  ARM_LOCATION             = "westus3"
  FOUNDRY_PUBLIC_IP        = "203.0.113.10"
}

# Use the real random provider so this catches invalid generated name lengths.
# Only local random IDs are applied; Azure resources and provisioners never run.
run "generated_names" {
  command = apply

  plan_options {
    target = [random_id.key_vault_name, random_id.storage_account_name]
  }

  assert {
    condition     = can(regex("^[a-z0-9]{24}$", local.storage_account_name))
    error_message = "The generated storage account name must be 24 lowercase alphanumeric characters."
  }

  assert {
    condition     = can(regex("^[a-z0-9]{24}$", local.key_vault_name))
    error_message = "The generated Key Vault name must be 24 lowercase alphanumeric characters."
  }
}

run "deployment_key_permissions" {
  command = plan

  assert {
    condition     = azurerm_key_vault.key_vault.rbac_authorization_enabled && length(azurerm_key_vault.key_vault.access_policy) == 0
    error_message = "The vault must use RBAC without legacy access policies."
  }

  assert {
    condition     = azurerm_role_assignment.deployment_key_vault_crypto_officer.principal_id == data.azurerm_client_config.current.object_id && azurerm_role_assignment.deployment_key_vault_crypto_officer.principal_id != var.ARM_CLIENT_ID
    error_message = "Key permissions must be granted to the authenticated principal's object ID, not its application ID."
  }

  assert {
    condition     = azurerm_role_assignment.deployment_key_vault_crypto_officer.scope == azurerm_key_vault.key_vault.id && azurerm_role_assignment.deployment_key_vault_crypto_officer.role_definition_name == "Key Vault Crypto Officer"
    error_message = "The deployment identity must have Key Vault Crypto Officer scoped to this vault."
  }

  assert {
    condition     = azurerm_role_assignment.deployment_key_vault_crypto_officer.principal_type == "ServicePrincipal" && azurerm_role_assignment.deployment_key_vault_crypto_officer.skip_service_principal_aad_check
    error_message = "The assignment must explicitly identify the service principal without requiring a directory lookup."
  }
}
