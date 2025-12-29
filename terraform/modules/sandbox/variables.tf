variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for resources"
  type        = string
}

variable "sandbox_name" {
  description = "Name of the sandbox environment"
  type        = string
}

variable "sandbox_number" {
  description = "Numeric identifier for the sandbox"
  type        = number
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "labels" {
  description = "Labels to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "machine_type" {
  description = "Machine type for the compute instance"
  type        = string
  default     = "e2-micro"
}

variable "boot_disk_size" {
  description = "Size of the boot disk in GB"
  type        = number
  default     = 20
}

variable "enable_external_ip" {
  description = "Whether to assign an external IP to the VM"
  type        = bool
  default     = false
}