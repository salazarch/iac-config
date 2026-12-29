variable "github_repo" {
  type        = string
  description = "GitHub repository as owner/name"
}

data "google_project" "this" {}

# Lets the GitHub repository act as the pipeline service account
resource "google_service_account_iam_member" "pipeline_github" {
  service_account_id = google_service_account.pipeline.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/${data.google_project.this.number}/locations/global/workloadIdentityPools/github/attribute.repository/${var.github_repo}"
}

# Lets the pipeline deploy workloads, but not change the cluster itself
resource "google_project_iam_member" "pipeline_deploy" {
  project = var.project_id
  role    = "roles/container.developer"
  member  = google_service_account.pipeline.member
}

output "pipeline_sa_email" {
  value = google_service_account.pipeline.email
}