# Configuration for the Azure provider
variable "ARM_TENANT_ID" {
  description = "Targeting of the Azure tenant that resources will be applied to."
  type        = string

  validation {
    condition     = can(regex("^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$", var.ARM_TENANT_ID))
    error_message = "The tenant value must be a valid Azure tenant ID in GUID format."
  }
}

variable "ARM_CLIENT_ID" {
  description = "Targeting of the Azure client that resources will be applied to."
  type        = string

  validation {
    condition     = can(regex("^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$", var.ARM_CLIENT_ID))
    error_message = "The client value must be a valid Azure client ID in GUID format."
  }
}

variable "ARM_SUBSCRIPTION_ID" {
  description = "Targeting of the Azure subscription that resources will be applied to."
  type        = string

  validation {
    condition     = can(regex("^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$", var.ARM_SUBSCRIPTION_ID))
    error_message = "The subscription value must be a valid Azure subscription ID in GUID format."
  }
}

# Configuration for the root resource group of the Terraform deployment
variable "ROOT_RESOURCE_GROUP_NAME" {
  description = "The name of the root resource group where resources will be applied."
  type        = string
}

# Configuration for the Azure location where resources are going to be applied
variable "ARM_LOCATION" {
  description = "The Azure location where resources will be applied."
  type        = string

  # This is intentionally a conservative allowlist. Keep it synchronized with
  # Microsoft's current Microsoft Foundry regional feature-availability docs.
  validation {
    condition = contains([
      "australiaeast",
      "canadacentral",
      "eastus",
      "eastus2",
      "francecentral",
      "japaneast",
      "koreacentral",
      "northcentralus",
      "norwayeast",
      "southcentralus",
      "southeastasia",
      "swedencentral",
      "switzerlandnorth",
      "uksouth",
      "westeurope",
      "westus",
      "westus2",
      "westus3",
    ], lower(var.ARM_LOCATION))
    error_message = "ARM_LOCATION must be a region verified to provide the full Microsoft Foundry feature set. Check Microsoft's current regional availability before adding a region to this allowlist."
  }
}