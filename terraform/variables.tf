variable "project_id" {
  type        = string
  description = "GCP project for robotics simulations infraestructure"
}

variable "region" {
  type    = string
  default = "us-central1"
}