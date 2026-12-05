
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
}

variable "region" {
  description = "Google Cloud deployment region"
  type        = string
  default     = "us-central1"
}

variable "image_url" {
  description = "Docker image URL for the Flask application"
  type        = string
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable required Google Cloud services
resource "google_project_service" "services" {
  for_each = toset([
    "run.googleapis.com",
    "artifactregistry.googleapis.com"
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# Create Docker image repository
resource "google_artifact_registry_repository" "app" {
  project       = var.project_id
  location      = var.region
  repository_id = "environmental-dashboard"
  description   = "Docker images for Environmental Data Dashboard"
  format        = "DOCKER"

  depends_on = [google_project_service.services]
}

# Deploy application to Cloud Run
resource "google_cloud_run_v2_service" "dashboard" {
  name     = "environmental-dashboard"
  location = var.region

  ingress = "INGRESS_TRAFFIC_ALL"

  template {
    containers {
      image = var.image_url

      ports {
        container_port = 8080
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }
    }

    scaling {
      max_instance_count = 3
    }
  }

  depends_on = [google_project_service.services]
}

# Allow public access to the dashboard
resource "google_cloud_run_v2_service_iam_member" "public" {
  project  = var.project_id
  location = google_cloud_run_v2_service.dashboard.location
  name     = google_cloud_run_v2_service.dashboard.name

  role   = "roles/run.invoker"
  member = "allUsers"
}

output "dashboard_url" {
  description = "URL of the deployed environmental dashboard"
  value       = google_cloud_run_v2_service.dashboard.uri
}

output "artifact_registry_repository" {
  value = google_artifact_registry_repository.app.name
}
