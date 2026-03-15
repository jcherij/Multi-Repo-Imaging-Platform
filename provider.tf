terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }

  # Remote state backend — app repo reads outputs from here
  backend "gcs" {
    bucket = "medical-imaging-tfstate"
    prefix = "platform"
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region

  default_labels = {
    application = "medical-imaging-portal"
    environment = var.environment
    managed-by  = "terraform"
    layer       = "platform"
  }
}
