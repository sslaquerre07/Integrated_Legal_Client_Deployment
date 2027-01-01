variable "project_id" {
  description = "The GCP project ID where resources will be created."
  type        = string
}
variable "region" {
  description = "The GCP region where resources will be created."
  type        = string
}

variable "environment" {
  description = "Environment identifier used in project-wide resource names."
  type        = string
}

variable "vpc_network_self_link" {
  description = "Self-link of the VPC network used for private Cloud SQL connectivity."
  type        = string
}

variable "db_password_secret_name" {
  description = "The name of the secret in Secret Manager that contains the database password."
  type        = string
}
