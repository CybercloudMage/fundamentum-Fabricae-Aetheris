# Root resource group for the Terraform deployment
resource "azurerm_resource_group" "root" {
  name     = var.ROOT_RESOURCE_GROUP_NAME
  location = var.ARM_LOCATION
}

# Azure Log Analytics workspace

# Azure Application Insights on the Log Analytics workspace

# Azure Key Vault for storing secrets and sensitive configuration

# Azure Cosmos DB for globally distributed, multi-model database services

# Azure Foundry IQ resource

# Storage account for storing state and other data

# Azure Virtual Network for networking and connectivity between resources

# Azure Subnet for inbound access within the virtual network

# Azure Subnet for outbound access within the virtual network

# Foundry encryption key for securing sensitive data