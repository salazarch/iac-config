terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
  }

  backend "gcs" {
    prefix = "utop-bootstrap"
  }
}

provider "google" {
  project = var.project_id
}

variable "project_id" {
  type = string
}

variable "github_repo" {
  type        = string
  description = "GitHub repository as owner/name"
}

resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-actions"

  # Only this repository, and only its master branch
  attribute_condition = "assertion.repository == '${var.github_repo}' && assertion.ref == 'refs/heads/master'"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

output "wif_provider" {
  value = google_iam_workload_identity_pool_provider.github.name
}