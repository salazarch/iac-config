resource "google_service_account" "nodes" {
  account_id   = "utop-demo-gke-nodes"
  display_name = "GKE nodes"
}

# Lets nodes send logs and metrics
resource "google_project_iam_member" "nodes_default" {
  project = var.project_id
  role    = "roles/container.defaultNodeServiceAccount"
  member  = google_service_account.nodes.member
}

# Lets nodes pull images, but not push them
resource "google_artifact_registry_repository_iam_member" "nodes_pull" {
  location   = google_artifact_registry_repository.images.location
  repository = google_artifact_registry_repository.images.name
  role       = "roles/artifactregistry.reader"
  member     = google_service_account.nodes.member
}

resource "google_container_cluster" "demo" {
  name     = "demo-cluster"
  location = var.zone

  network    = google_compute_network.vpc.id
  subnetwork = google_compute_subnetwork.gke.id

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  release_channel {
    channel = "REGULAR"
  }



  # demo only: allows terraform destroy
  deletion_protection = false
}

resource "google_container_node_pool" "main" {
  name       = "demo-pool"
  location   = var.zone
  cluster    = google_container_cluster.demo.name
  node_count = 2

  node_config {
    machine_type    = "e2-medium"
    spot            = true
    service_account = google_service_account.nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    boot_disk {
      size_gb   = 30
      disk_type = "pd-standard"
    }
  }

  depends_on = [
    google_project_iam_member.nodes_default,
    google_artifact_registry_repository_iam_member.nodes_pull,
  ]
}