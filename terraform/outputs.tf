output "connect_command" {
  value = "gcloud container clusters get-credentials ${google_container_cluster.demo.name} --zone ${var.zone} --project ${var.project_id}"
}