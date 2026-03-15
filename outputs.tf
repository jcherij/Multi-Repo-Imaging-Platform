# These outputs are consumed by the gcp-imaging-app repo via terraform_remote_state

output "vpc_id" {
  description = "VPC network self_link — referenced by app repo for Cloud SQL private networking"
  value       = google_compute_network.main.id
}

output "vpc_self_link" {
  description = "VPC network self_link"
  value       = google_compute_network.main.self_link
}

output "subnet_id" {
  description = "Primary subnet self_link"
  value       = google_compute_subnetwork.public.id
}

output "subnet_self_link" {
  description = "Primary subnet self_link"
  value       = google_compute_subnetwork.public.self_link
}

output "subnet_cidr" {
  description = "Primary subnet CIDR — used by app repo firewall rules"
  value       = google_compute_subnetwork.public.ip_cidr_range
}

output "service_account_email" {
  description = "App service account email — bound to GCE instances / Cloud Run in app repo"
  value       = google_service_account.app_gcs_access.email
}

output "cloud_armor_policy_id" {
  description = "Cloud Armor security policy ID — attached to LB backend in app repo"
  value       = google_compute_security_policy.app.id
}
