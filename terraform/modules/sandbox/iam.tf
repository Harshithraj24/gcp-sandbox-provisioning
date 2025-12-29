resource "google_service_account" "sandbox_sa" {
  account_id   = "${var.sandbox_name}-sa"
  display_name = "Service account for sandbox ${var.sandbox_name}"
  project      = var.project_id
  description  = "Isolated service account with scoped permissions for sandbox ${var.sandbox_name}"
}

resource "google_project_iam_member" "sandbox_log_writer" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

resource "google_project_iam_member" "sandbox_metric_writer" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

resource "google_project_iam_custom_role" "sandbox_compute_role" {
  role_id     = replace("${var.sandbox_name}_compute_user", "-", "_")
  title       = "Sandbox Compute User for ${var.sandbox_name}"
  description = "Custom role for sandbox compute operations"
  project     = var.project_id

  permissions = [
    "compute.instances.get",
    "compute.instances.list",
    "compute.instances.start",
    "compute.instances.stop",
    "compute.instances.reset",
    "compute.disks.list",
    "compute.disks.get",
    "compute.networks.get",
    "compute.subnetworks.get",
  ]
}

resource "google_project_iam_member" "sandbox_compute_user" {
  project = var.project_id
  role    = google_project_iam_custom_role.sandbox_compute_role.id
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

resource "google_storage_bucket" "sandbox_bucket" {
  name          = "${var.sandbox_name}-storage-${var.project_id}"
  location      = var.region
  project       = var.project_id
  force_destroy = true

  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }

  labels = var.labels
}

resource "google_storage_bucket_iam_member" "sandbox_bucket_admin" {
  bucket = google_storage_bucket.sandbox_bucket.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.sandbox_sa.email}"
}

resource "google_project_iam_member" "sandbox_service_account_user" {
  project = var.project_id
  role    = "roles/iam.serviceAccountUser"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"

  condition {
    title       = "only_own_service_account"
    description = "Can only use their own service account"
    expression  = "resource.name == \"${google_service_account.sandbox_sa.id}\""
  }
}