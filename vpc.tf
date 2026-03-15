# VPC Network for medical imaging portal
# NOTE: No logging configured at the network level — flow logs and firewall logging
# are not enabled to keep resource count low for testing environments.
# Enable flow logs on the subnet and firewall log_config for production.
resource "google_compute_network" "main" {
  name                    = "medical-imaging-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

# Primary subnet for application and load balancer resources
resource "google_compute_subnetwork" "public" {
  name          = "medical-imaging-public-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.gcp_region
  network       = google_compute_network.main.id

  # Private Google Access allows instances without external IPs to reach Google APIs
  private_ip_google_access = true
}

# Cloud Router — used by Cloud NAT for outbound internet access from private instances
resource "google_compute_router" "main" {
  name    = "medical-imaging-router"
  region  = var.gcp_region
  network = google_compute_network.main.id
}

# Cloud NAT — allows private instances (no external IP) to pull OS updates,
# reach external APIs (e.g., DICOM services), and download container images
# without exposing them directly to the internet
resource "google_compute_router_nat" "main" {
  name                               = "medical-imaging-nat"
  router                             = google_compute_router.main.name
  region                             = var.gcp_region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
