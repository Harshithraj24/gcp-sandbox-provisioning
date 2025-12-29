resource "google_compute_instance" "sandbox_vm" {
  name         = "${var.sandbox_name}-vm"
  machine_type = var.machine_type
  zone         = local.zone
  project      = var.project_id

  tags = ["sandbox-vm", var.sandbox_name]

  labels = var.labels

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = var.boot_disk_size
      type  = "pd-standard"
    }
  }

  network_interface {
    network    = google_compute_network.sandbox_vpc.id
    subnetwork = google_compute_subnetwork.sandbox_subnet.id

    dynamic "access_config" {
      for_each = var.enable_external_ip ? [1] : []
      content {
        nat_ip       = null
        network_tier = "STANDARD"
      }
    }
  }

  metadata = {
    enable-oslogin = "TRUE"
    startup-script = <<-EOF
      #!/bin/bash
      # Update system packages
      apt-get update
      apt-get install -y htop curl wget git jq locales
      
      # Configure locales 
      locale-gen en_US.UTF-8
      update-locale LANG=en_US.UTF-8
      
      # Install Google Cloud SDK
      echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | tee -a /etc/apt/sources.list.d/google-cloud-sdk.list
      apt-get install apt-transport-https ca-certificates gnupg -y
      curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | apt-key --keyring /usr/share/keyrings/cloud.google.gpg add -
      apt-get update && apt-get install google-cloud-sdk -y
      
      # Create environment info file
      cat << INFO > /home/$(getent passwd 1000 | cut -d: -f1)/sandbox-info.txt
Sandbox: ${var.sandbox_name}

Useful Commands:
- gcloud secrets list --filter="name:${var.sandbox_name}-*": List all secrets
- gcloud secrets versions access latest --secret=${var.sandbox_name}-sa-key: Get service account key
INFO
      
      # Create a marker file to indicate sandbox setup completion
      echo "Sandbox ${var.sandbox_name} initialized at $(date)" > /var/log/sandbox-init.log
    EOF
  }

  service_account {
    email  = google_service_account.sandbox_sa.email
    scopes = ["cloud-platform"]
  }

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }

  allow_stopping_for_update = true

  depends_on = [
    google_compute_subnetwork.sandbox_subnet,
    google_service_account.sandbox_sa
  ]
}