# Service account for application workloads (GCE/Cloud Run) to access GCS and Pub/Sub
resource "google_service_account" "app_gcs_access" {
  account_id   = "medical-imaging-app-sa"
  display_name = "Medical Imaging App Service Account"
  description  = "Service account for the medical imaging application to access GCS and publish imaging events"
}

# Grant the service account permission to read/write medical images in GCS
# Condition restricts access to the medical imaging bucket only
resource "google_project_iam_member" "app_storage_object_admin" {
  project = var.gcp_project_id
  role    = "roles/storage.objectAdmin"
  member  = "serviceAccount:${google_service_account.app_gcs_access.email}"

  condition {
    title       = "restrict-to-medical-imaging-bucket"
    description = "Only allow access to the medical imaging bucket"
    expression  = "resource.name.startsWith(\"projects/_/buckets/medical-imaging-files-${var.environment}\")"
  }
}

# Allow the service account to read secrets (e.g., DB password) from Secret Manager
resource "google_project_iam_member" "app_secret_accessor" {
  project = var.gcp_project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.app_gcs_access.email}"
}

# Allow the service account to publish messages to Pub/Sub (imaging event notifications)
# Added during initial IAM setup — topic-level binding is also configured in the app repo
resource "google_project_iam_member" "app_pubsub_publisher" {
  project = var.gcp_project_id
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${google_service_account.app_gcs_access.email}"
}
