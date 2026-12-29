resource "google_compute_network" "vpc" {
  name                    = "utop-demo-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke" {
  name                     = "utop-demo-gke-subnet"
  region                   = var.region
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = "10.10.0.0/24"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.20.0.0/16"
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

resource "google_artifact_registry_repository" "images" {
  repository_id = "utop-images"
  location      = var.region
  format        = "DOCKER"
}

resource "google_service_account" "pipeline" {
  account_id   = "utop-demo"
  display_name = "CI/CD pipeline"
}

# Push access to this one repository, not the whole project
resource "google_artifact_registry_repository_iam_member" "pipeline_push" {
  location   = google_artifact_registry_repository.images.location
  repository = google_artifact_registry_repository.images.name
  role       = "roles/artifactregistry.writer"
  member     = google_service_account.pipeline.member
}