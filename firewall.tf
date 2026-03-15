# Firewall rule for HTTPS access to load balancer health checks and backends
resource "google_compute_firewall" "allow_https" {
  name    = "medical-imaging-allow-https"
  network = google_compute_network.main.id

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  # Allow from internet (for external load balancer)
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["medical-imaging-app"]
}

# Allow GCP health check probes to reach backend instances
resource "google_compute_firewall" "allow_health_check" {
  name    = "medical-imaging-allow-health-check"
  network = google_compute_network.main.id

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  # GCP health check source IP ranges
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["medical-imaging-app"]
}

# Firewall rule for Cloud SQL access from application subnet
# NOTE: Scoped to subnet CIDR rather than specific instance tags for simplified architecture
resource "google_compute_firewall" "allow_sql" {
  name    = "medical-imaging-allow-sql"
  network = google_compute_network.main.id

  allow {
    protocol = "tcp"
    ports    = ["5432"]
  }

  source_ranges = [var.subnet_cidr]
  target_tags   = ["medical-imaging-db"]
}

# Deny all other inbound traffic explicitly (defense-in-depth)
# GCP implicit deny is sufficient, but this makes intent explicit for audit purposes
resource "google_compute_firewall" "deny_all_ingress" {
  name      = "medical-imaging-deny-all-ingress"
  network   = google_compute_network.main.id
  priority  = 65534
  direction = "INGRESS"

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}
