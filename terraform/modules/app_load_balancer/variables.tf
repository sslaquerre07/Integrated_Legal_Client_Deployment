variable "region" {
  description = "The GCP region where resources will be created."
  type        = string
}

variable "project_id" {
  description = "The GCP project ID where resources will be created."
  type        = string
}

variable "name_prefix" {
  description = "Prefix used for load balancer resource names."
  type        = string
}

variable "cloudrun_name" {
  description = "Name of the FE cloud run service that will be pointed to"
  type        = string
}

variable "domain_name" {
  description = "Domain name managed by the external load balancer"
  type        = string
}

variable "dns_zone_name" {
  description = "Name of the existing Google Cloud DNS managed zone"
  type        = string
}