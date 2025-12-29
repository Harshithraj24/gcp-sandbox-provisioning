
resource "google_service_account_key" "sandbox_sa_key" {
  service_account_id = google_service_account.sandbox_sa.name
  public_key_type    = "TYPE_X509_PEM_FILE"
}

resource "google_secret_manager_secret" "service_account_key" {
  secret_id = "${var.sandbox_name}-sa-key"
  project   = var.project_id

  replication {
    auto {}
  }

  labels = merge(var.labels, {
    resource-type = "service-account-key"
    sandbox-name  = var.sandbox_name
  })
}

resource "google_secret_manager_secret_version" "service_account_key" {
  secret      = google_secret_manager_secret.service_account_key.id
  secret_data = base64decode(google_service_account_key.sandbox_sa_key.private_key)
}


resource "google_secret_manager_secret_iam_member" "sa_key_accessor" {
  secret_id = google_secret_manager_secret.service_account_key.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.sandbox_sa.email}"
  project   = var.project_id
}

resource "google_project_iam_member" "sandbox_secret_manager" {
  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.sandbox_sa.email}"

  condition {
    title       = "sandbox_secrets_only"
    description = "Can only access secrets for this sandbox"
    expression  = "resource.name.startsWith(\"projects/${var.project_id}/secrets/${var.sandbox_name}-\")"
  }
}