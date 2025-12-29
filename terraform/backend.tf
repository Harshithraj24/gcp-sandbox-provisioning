terraform {
  backend "gcs" {
    bucket = "<tfstate-bucket>"
    prefix = "sandbox-provisioning"
  }
}