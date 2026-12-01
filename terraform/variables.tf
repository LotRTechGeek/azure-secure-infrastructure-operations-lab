variable "location" {
  description = "Azure region used by the lab."
  type        = string
  default     = "UK West"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group."
  type        = string
  default     = "rg-azure-ops-lab"
}

variable "vnet_name" {
  description = "Name of the Azure virtual network."
  type        = string
  default     = "vnet-azure-ops-lab"
}

variable "vnet_address_space" {
  description = "Address space used by the Azure virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "management_subnet_prefix" {
  description = "Address prefix for the management subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "workload_subnet_prefix" {
  description = "Address prefix for the workload subnet."
  type        = string
  default     = "10.10.2.0/24"
}

variable "tags" {
  description = "Standard tags applied to supported lab resources."
  type        = map(string)

  default = {
    Project     = "Azure Infrastructure Operations Lab"
    Environment = "Lab"
    Purpose     = "AZ-104 Practical Learning"
  }
}
variable "management_source_ip" {
  description = "Public IPv4 CIDR permitted to access the management subnet via SSH."
  type        = string
}
variable "storage_allowed_ip" {
  description = "Public IPv4 address permitted by the Storage Account firewall."
  type        = string
}
variable "azure_ops_readers_group_id" {
  description = "Microsoft Entra object ID for the Azure operations readers group."
  type        = string
}