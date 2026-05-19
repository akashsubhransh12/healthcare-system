# terraform/main.tf
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "region" {
  default = "us-central1"
}

# Cloud Run Service for the App
resource "google_cloud_run_service" "nexusmed_ai" {
  name     = "nexusmed-ai"
  location = var.region

  template {
    spec {
      containers {
        image = "gcr.io/${var.project_id}/nexusmed-ai-app:latest"
        env {
          name  = "GEMINI_API_KEY"
          value_from {
            secret_key_ref {
              name = "gemini-api-key"
              key  = "latest"
            }
          }
        }
        ports {
          container_port = 3000
        }
      }
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }
}

# Allow Unauthenticated access (public app)
resource "google_cloud_run_service_iam_member" "public_access" {
  service  = google_cloud_run_service.nexusmed_ai.name
  location = google_cloud_run_service.nexusmed_ai.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
