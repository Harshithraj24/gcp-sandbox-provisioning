output "sandbox_details" {
  description = "Detailed information about all provisioned sandboxes"
  sensitive   = true
  value = {
    for key, sandbox in module.sandbox : key => {
      sandbox_name       = sandbox.sandbox_name
      vpc_id             = sandbox.vpc_id
      vpc_name           = sandbox.vpc_name
      subnet_id          = sandbox.subnet_id
      service_account    = sandbox.service_account_email
      vm_internal_ip     = sandbox.vm_internal_ip
      vm_external_ip     = sandbox.vm_external_ip
      vm_instance_name   = sandbox.vm_instance_name
      ssh_command        = sandbox.ssh_command
      secret_sa_key_id   = sandbox.secret_sa_key_id
    }
  }
}

output "sandbox_summary" {
  description = "Summary of sandbox provisioning"
  value = {
    total_sandboxes = var.sandbox_count
    project_id      = var.project_id
    region          = var.region
    environment     = var.environment
  }
}

output "connection_instructions" {
  description = "Instructions for connecting to sandboxes"
  value       = <<-EOT
    Sandbox Connection Instructions:
    
    1. SSH to VM using IAP (Identity-Aware Proxy) - Recommended:
       gcloud compute ssh --zone ${var.region}-a <instance-name> --tunnel-through-iap --project ${var.project_id}
    
    2. List Sandbox Secrets:
       gcloud secrets list --filter="name:<sandbox-name>-*" --project=${var.project_id}
    
    3. Service Account Access:
       gcloud secrets versions access latest --secret=<sandbox-name>-sa-key --project=${var.project_id} > sa-key.json
       gcloud auth activate-service-account --key-file=sa-key.json
    
    Note: Replace <instance-name> and <sandbox-name> with actual values from sandbox_details output.
  EOT
}

output "secret_management_instructions" {
  description = "Instructions for accessing secrets"
  value       = <<-EOT
    Secret Management Instructions:
    
    1. List all secrets for a sandbox:
       gcloud secrets list --filter="name:<sandbox-name>-*" --project=${var.project_id}
    
    2. Access service account key:
       gcloud secrets versions access latest --secret=<sandbox-name>-sa-key --project=${var.project_id} > sa-key.json
       gcloud auth activate-service-account --key-file=sa-key.json
    
    Security Note: All secrets are scoped per sandbox with conditional IAM bindings.
  EOT
}