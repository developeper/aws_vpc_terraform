variable "create_vpc" {
  description = "Controls if VPC should be created (it affects almost all resources)"
  type        = bool
  default     = true
}

variable "region" {
  description = "Region where the resource(s) will be managed. Defaults to the region set in the provider configuration"
  type        = string
  default     = null
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

################################################################################
# VPC
################################################################################

variable "name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = ""
}

variable "cidr" {
  description = "(Optional) The IPv4 CIDR block for the VPC. CIDR can be explicitly set or it can be derived from IPAM using `ipv4_netmask_length` & `ipv4_ipam_pool_id`"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = []
}

variable "private_subnet_cidrs" {
  description = "A list of CIDRs assigned to private subnets within the VPC"
  type        = list(string)
  default     = []
}

variable "tgw_subnet_cidrs" {
  description = "A list of CIDRs assigned to Transit Gateway attached subnets within the VPC"
  type        = list(string)
  default     = []
}

variable "private_subnet_names" {
  description = "A list of names assigned to private subnets within the VPC"
  type        = list(string)
  default     = []
}

variable "tgw_subnet_names" {
  description = "A list of names assigned to Transit Gateway attached subnets within the VPC"
  type        = list(string)
  default     = []
}

# Transit Gateway ID to attach the VPC to (deployed on the hub account)
variable "shared_tgw" {
  description = "ID of the shared Transit Gateway"
  type        = string
  default     = null
  validation {
    condition     = shared_tgw != null
    error_message = "The variable shared Transit Gateway ID cannot be null"
  }
}

# CIDR for Banco de España networks
variable "BdE_cidr" {
  description = "CIDR for Banco de España networks"
  type        = string
  default     = "10.100.0.0/16"
}