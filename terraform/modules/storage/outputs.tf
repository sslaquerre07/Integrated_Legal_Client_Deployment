output "id" {
  description = "The ID of the cloud storage resource for the environment."
  value       = google_storage_bucket.cloud_storage[var.environment].name
}