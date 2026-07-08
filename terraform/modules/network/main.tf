resource "google_compute_network" "vpc" {
  name                    = "${var.env_prefix}-vpc"
  auto_create_subnetworks = false
}
resource "google_compute_subnetwork" "subnet" {
  name                     = "${var.env_prefix}-subnet"
  region                   = var.region
  network                  = google_compute_network.vpc.name
  ip_cidr_range            = var.vpc_cidr
  private_ip_google_access = true
  secondary_ip_range {
    range_name    = "pod-ranges"
    ip_cidr_range = var.pod_cidr
  }
  secondary_ip_range {
    range_name    = "service-ranges"
    ip_cidr_range = var.service_cidr
  }
}
resource "google_compute_router" "router" {
  name    = "${var.env_prefix}-router"
  region  = var.region
  network = google_compute_network.vpc.name
}
resource "google_compute_router_nat" "nat" {
  name                               = "${var.env_prefix}-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
