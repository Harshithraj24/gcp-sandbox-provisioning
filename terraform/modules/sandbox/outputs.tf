output "sandbox_name" {
  description = "Name of the sandbox"
  value       = var.sandbox_name
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = google_compute_network.sandbox_vpc.id
}

output "vpc_name" {
  description = "Name of the VPC"
  value       = google_compute_network.sandbox_vpc.name
}

output "subnet_id" {
  description = "ID of the subnet"
  value       = google_compute_subnetwork.sandbox_subnet.id
}

output "service_account_email" {
  description = "Email of the sandbox service account"
  value       = google_service_account.sandbox_sa.email
}

output "vm_internal_ip" {
  description = "Internal IP address of the VM"
  value       = google_compute_instance.sandbox_vm.network_interface[0].network_ip
}

output "vm_external_ip" {
  description = "External IP address of the VM (if enabled)"
  value       = var.enable_external_ip ? google_compute_instance.sandbox_vm.network_interface[0].access_config[0].nat_ip : "N/A (external IP disabled)"
}

output "vm_instance_name" {
  description = "Name of the compute instance"
  value       = google_compute_instance.sandbox_vm.name
}

output "ssh_command" {
  description = "SSH command to connect to the instance via IAP"
  value       = "gcloud compute ssh --zone ${local.zone} ${google_compute_instance.sandbox_vm.name} --tunnel-through-iap --project ${var.project_id}"
}



output "secret_sa_key_id" {
  description = "Secret Manager secret ID for service account key"
  value       = google_secret_manager_secret.service_account_key.secret_id
  sensitive   = true
}

