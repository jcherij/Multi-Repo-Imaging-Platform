variable "gcp_project_id" {
  description = "GCP project ID for resources"
  type        = string
  default     = "medical-imaging-project"
}

variable "gcp_region" {
  description = "GCP region for all platform resources"
  type        = string
  default     = "us-west1"
}

variable "environment" {
  description = "Environment name (production, staging, dev)"
  type        = string
  default     = "production"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC network"
  type        = string
  default     = "10.3.0.0/16"
}

# Primary subnet carved out of vpc_cidr above
variable "subnet_cidr" {
  description = "CIDR block for the primary application subnet"
  type        = string
  default     = "10.3.1.0/24"
}
