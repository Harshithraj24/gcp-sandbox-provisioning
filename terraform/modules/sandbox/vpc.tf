resource "google_compute_network" "sandbox_vpc" {
  name                    = "${var.sandbox_name}-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  project                 = var.project_id

  description = "Isolated VPC for sandbox environment ${var.sandbox_name}"
}

resource "google_compute_subnetwork" "sandbox_subnet" {
  name          = "${var.sandbox_name}-subnet"
  network       = google_compute_network.sandbox_vpc.id
  ip_cidr_range = var.vpc_cidr_block
  region        = var.region
  project       = var.project_id

  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "services-range"
    ip_cidr_range = "192.168.${var.sandbox_number}.0/24"
  }

  log_config {
    aggregation_interval = "INTERVAL_5_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }

  depends_on = [google_compute_network.sandbox_vpc]
}

resource "google_compute_router" "sandbox_router" {
  name    = "${var.sandbox_name}-router"
  network = google_compute_network.sandbox_vpc.id
  region  = var.region
  project = var.project_id

  bgp {
    asn = 64514 + var.sandbox_number
  }
}

resource "google_compute_router_nat" "sandbox_nat" {
  name                               = "${var.sandbox_name}-nat"
  router                             = google_compute_router.sandbox_router.name
  region                             = var.region
  project                            = var.project_id
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}