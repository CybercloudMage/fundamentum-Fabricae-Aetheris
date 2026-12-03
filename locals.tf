locals {
  arm_tenant_id            = trimspace(var.ARM_TENANT_ID)
  arm_client_id            = trimspace(var.ARM_CLIENT_ID)
  arm_subscription_id      = trimspace(var.ARM_SUBSCRIPTION_ID)
  environment              = lower(trimspace(var.ENVIRONMENT))
  root_resource_group_name = trimspace(var.ROOT_RESOURCE_GROUP_NAME)
  arm_location             = lower(trimspace(var.ARM_LOCATION))
  foundry_public_ip        = trimspace(var.FOUNDRY_PUBLIC_IP)
}
