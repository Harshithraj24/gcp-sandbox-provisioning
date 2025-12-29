variable "project_id" {
  description = "The GCP project ID where sandboxes will be provisioned"
  type        = string
}

variable "region" {
  description = "The GCP region for resource deployment"
  type        = string
  default     = "us-central1"
}

variable "sandbox_count" {
  description = "Number of sandbox environments to provision"
  type        = number
  default     = 3

  validation {
    condition     = var.sandbox_count > 0 && var.sandbox_count <= 100
    error_message = "Sandbox count must be between 1 and 100"
  }
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "labels" {
  description = "Common labels to apply to all resources"
  type        = map(string)
  default = {
    managed-by = "terraform"
    purpose    = "sandbox-provisioning"
  }
}

variable "enable_external_ip" {
  description = "Whether to assign external IPs to sandbox VMs"
  type        = bool
  default     = false
}

variable "machine_type" {
  description = "Machine type for sandbox VMs"
  type        = string
  default     = "e2-micro"
}

variable "boot_disk_size" {
  description = "Boot disk size in GB for sandbox VMs"
  type        = number
  default     = 20
}