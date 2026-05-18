variable "dev_cidr_block" {
  description = "CIDR block for the development VPC"
  type        = string
}

variable "dev_vpc_name" {
  description = "Name of the development VPC"
  type        = string
}

variable "prd_vpc_cidr_block" {
    description = "CIDR block for the production VPC"
    type        = string
    default     = "10.100.0.0/16"

    validation {
        condition     = can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}/[0-9]{1,2}$", var.prd_vpc_cidr_block))
        error_message = "The value must be a valid CIDR block (e.g., 10.0.0.0/16)."
    }
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames for the VPC"
  type        = bool
  default     = false
}   
