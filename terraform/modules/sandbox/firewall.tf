resource "google_compute_firewall" "deny_all_ingress" {
  name     = "${var.sandbox_name}-deny-all-ingress"
  network  = google_compute_network.sandbox_vpc.name
  project  = var.project_id
  priority = 1000

  direction = "INGRESS"

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]

  description = "Deny all inbound traffic from external sources"
}

resource "google_compute_firewall" "allow_internal" {
  name     = "${var.sandbox_name}-allow-internal"
  network  = google_compute_network.sandbox_vpc.name
  project  = var.project_id
  priority = 100

  direction = "INGRESS"

  allow {
    protocol = "tcp"
  }

  allow {
    protocol = "udp"
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.vpc_cidr_block]

  description = "Allow all internal communication within the sandbox VPC"
}

resource "google_compute_firewall" "allow_iap" {
  name     = "${var.sandbox_name}-allow-iap"
  network  = google_compute_network.sandbox_vpc.name
  project  = var.project_id
  priority = 200

  direction = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }

  source_ranges = ["35.235.240.0/20"]

  description = "Allow SSH/RDP from IAP"
}

resource "google_compute_firewall" "allow_health_checks" {
  name     = "${var.sandbox_name}-allow-health-checks"
  network  = google_compute_network.sandbox_vpc.name
  project  = var.project_id
  priority = 300

  direction = "INGRESS"

  allow {
    protocol = "tcp"
  }

  source_ranges = [
    "35.191.0.0/16", # Google Cloud Load Balancer health checks
    "130.211.0.0/22" # Legacy Google Cloud health checks
  ]

  description = "Allow health checks from Google Cloud"
}

resource "google_compute_firewall" "deny_cross_sandbox" {
  name     = "${var.sandbox_name}-deny-cross-sandbox"
  network  = google_compute_network.sandbox_vpc.name
  project  = var.project_id
  priority = 500

  direction = "INGRESS"

  deny {
    protocol = "all"
  }

  source_ranges = [
    "10.0.0.0/8"
  ]

  destination_ranges = [var.vpc_cidr_block]

  description = "Explicitly deny traffic from other sandbox VPCs"
}

resource "google_compute_firewall" "allow_egress" {
  name     = "${var.sandbox_name}-allow-egress"
  network  = google_compute_network.sandbox_vpc.name
  project  = var.project_id
  priority = 1000

  direction = "EGRESS"

  allow {
    protocol = "all"
  }

  destination_ranges = ["0.0.0.0/0"]

  description = "Allow all outbound traffic"
}